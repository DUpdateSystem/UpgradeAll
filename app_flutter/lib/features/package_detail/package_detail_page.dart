import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../config/config_widgets.dart';
import '../../data/proposed_getter_api.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import 'tracking_options.dart';

/// Full-screen package detail (compact / medium windows).
class PackageDetailPage extends StatelessWidget {
  const PackageDetailPage({super.key, required this.app});

  final AppSummary app;

  static Future<void> open(BuildContext context, AppSummary app) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => PackageDetailPage(app: app)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: AppKeys.appDetailRoute,
      appBar: AppBar(title: Text(app.name)),
      body: PackageDetailView(app: app),
    );
  }
}

/// Package detail body, reused by the list–detail pane on wide windows.
class PackageDetailView extends StatefulWidget {
  const PackageDetailView({
    super.key,
    required this.app,
    this.showHeader = true,
    this.onBack,
  });

  final VoidCallback? onBack;

  final AppSummary app;
  final bool showHeader;

  @override
  State<PackageDetailView> createState() => _PackageDetailViewState();
}

class _PackageDetailViewState extends State<PackageDetailView> {
  bool _checkingUpdate = false;
  bool _submittingDownload = false;
  String? _status;
  String? _error;
  Future<PackageInsight>? _insight;
  String? _localPin;
  bool _pinOverridden = false;
  AppSummary? _refreshedApp;
  RuntimeUpdateSummary? _checkedUpdate;
  RuntimeIssuedAction? _pendingAction;

  AppSummary get _currentApp => _refreshedApp ?? widget.app;

  String? get _pin => _pinOverridden ? _localPin : _currentApp.pinVersion;

  PackageInsightSource? get _insightSource {
    final getter = AppServices.of(context).getter;
    return getter is PackageInsightSource
        ? getter as PackageInsightSource
        : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _insight ??= _insightSource?.loadPackageInsight(widget.app.id);
  }

  @override
  void didUpdateWidget(PackageDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id) {
      _status = null;
      _error = null;
      _pinOverridden = false;
      _refreshedApp = null;
      _checkedUpdate = null;
      _pendingAction = null;
      _insight = _insightSource?.loadPackageInsight(widget.app.id);
    }
  }

  Future<void> _reloadSnapshotAndApp() async {
    final shell = ShellScope.maybeRead(context);
    shell?.reloadSnapshot();
    try {
      final snapshot = shell != null
          ? await shell.snapshot
          : await AppServices.of(context).getter.loadSnapshot();
      if (!mounted) return;
      for (final candidate in snapshot.apps) {
        if (candidate.id == widget.app.id) {
          setState(() => _refreshedApp = candidate);
          break;
        }
      }
    } catch (_) {
      // Keep displaying the last known package summary if snapshot reload fails.
    }
  }

  /// True when the version getter selected is the version installed now, so
  /// there is nothing new to download even if getter issued an action.
  bool _isSelectedVersionInstalled(RuntimeUpdateCheckResult result) {
    if (result.update.status == 'up_to_date') return true;
    final selected = result.update.selectedVersion?.trim();
    if (selected == null || selected.isEmpty) return false;
    final installed =
        (_currentApp.installedVersion ?? result.update.installedVersion)
            ?.trim();
    return installed != null && installed == selected;
  }

  String _checkResultStatus(
    AppLocalizations l10n,
    RuntimeUpdateCheckResult result,
  ) {
    final version = result.update.selectedVersion;
    if (result.action != null) {
      if (version != null && version.isNotEmpty) {
        return l10n.updateCheckReadyToDownload(version);
      }
      return l10n.updateCheckDownloadReady;
    }
    return switch (result.update.status) {
      'up_to_date' => l10n.updateCheckUpToDate,
      'no_candidates' => l10n.updateCheckNoCandidates,
      _ => l10n.noUpdateTask(result.update.status),
    };
  }

  Future<void> _checkForUpdate() async {
    if (_checkingUpdate || _submittingDownload) return;
    final l10n = AppLocalizations.of(context);
    final services = AppServices.of(context);
    final getter = services.getter;
    // Refresh first so the check uses the version that is installed now,
    // for example right after an install finished on the Tasks page.
    await _reloadSnapshotAndApp();
    if (!mounted) return;
    final current = _currentApp;
    setState(() {
      _checkingUpdate = true;
      _status = l10n.checking;
      _error = null;
    });
    try {
      final result = await getter.checkPackageForUpdate(
        current.id,
        installedVersion: current.installedVersion,
        pinVersion: _pin,
      );
      if (!mounted) return;
      await _reloadSnapshotAndApp();
      if (!mounted) return;
      final alreadyInstalled = _isSelectedVersionInstalled(result);
      setState(() {
        _checkedUpdate = result.update;
        _pendingAction = alreadyInstalled ? null : result.action;
        _status = alreadyInstalled
            ? l10n.updateCheckUpToDate
            : _checkResultStatus(l10n, result);
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _status = null;
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Future<void> _downloadPendingAction() async {
    final action = _pendingAction;
    if (action == null || _submittingDownload || _checkingUpdate) return;
    final l10n = AppLocalizations.of(context);
    final services = AppServices.of(context);
    final getter = services.getter;
    setState(() {
      _submittingDownload = true;
      _error = null;
    });
    try {
      final task = await getter.submitRuntimeAction(action.actionId);
      await services.tasks.refresh();
      if (!mounted) return;
      setState(() {
        _pendingAction = null;
        _status = l10n.submittedTask(task.taskId);
      });
      ShellScope.goTo(context, ShellDestination.tasks);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) setState(() => _submittingDownload = false);
    }
  }

  Future<void> _togglePin(TrackedPackagePolicyWriter writer) async {
    final l10n = AppLocalizations.of(context);
    String? next;
    if (_pin == null) {
      final controller = TextEditingController(
        text: widget.app.installedVersion ?? '',
      );
      next = await showDialog<String>(
        context: context,
        builder: (context) => windowDialog(
          context,
          icon: const Icon(Icons.push_pin_outlined),
          title: Text(l10n.pinDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(l10n.pinDialogBody),
              const SizedBox(height: 16),
              TextField(controller: controller, autofocus: true),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: Text(l10n.pinVersion),
            ),
          ],
        ),
      );
      if (next == null || next.isEmpty) return;
    }
    await writer.setPinVersion(widget.app.id, next);
    if (!mounted) return;
    setState(() {
      _pinOverridden = true;
      _localPin = next;
    });
    ShellScope.read(context).reloadSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = _currentApp;
    final getter = AppServices.of(context).getter;
    final pinWriter = getter is TrackedPackagePolicyWriter
        ? getter as TrackedPackagePolicyWriter
        : null;
    final latestVersion = _checkedUpdate?.selectedVersion ?? app.latestVersion;
    final available =
        (_checkedUpdate?.status == 'update_available' ||
            app.updateStatus == 'available') &&
        _pin == null;

    final narrow = narrowWindow(context);
    final tasksStore = AppServices.of(context).tasks;
    return ListenableBuilder(
      listenable: tasksStore,
      builder: (context, _) {
        final task = tasksStore.taskForPackage(app.id);
        final activeTask = task != null && !isTaskFinished(task.status)
            ? task
            : null;
        final normalized = normalizeTaskProgress(activeTask?.progress);
        final visualPhase = activeTask != null
            ? resolveTaskVisualPhase(activeTask)
            : (_checkingUpdate ? TaskVisualPhase.preparing : null);
        final speed = activeTask != null
            ? tasksStore.speedForTask(activeTask.taskId)
            : null;
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
          children: <Widget>[
            if (widget.onBack != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: BackButton(
                  key: AppKeys.appDetailRoute,
                  onPressed: widget.onBack,
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (!narrow) ...[
                    PlayStoreAvatarProgress(
                      size: 64,
                      phase: visualPhase,
                      progress: normalized?.fraction,
                      child: PackageAvatar(name: app.name, size: 64),
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (widget.showHeader)
                          Text(app.name, style: theme.textTheme.headlineSmall),
                        SelectableText(
                          app.id,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            StatusBadge(
                              label: displayUpdateStatus(
                                app.updateStatus,
                                l10n,
                              ),
                              tone: available
                                  ? StatusTone.primary
                                  : StatusTone.neutral,
                            ),
                            if (app.repositoryId != null)
                              StatusBadge(
                                icon: Icons.layers_outlined,
                                label: app.repositoryId!,
                              ),
                            if (_pin != null)
                              StatusBadge(
                                icon: Icons.push_pin_outlined,
                                label: l10n.pinnedTo(_pin!),
                                tone: StatusTone.tertiary,
                              ),
                            if (app.hasFreeNetworkWarning)
                              StatusBadge(
                                icon: Icons.public,
                                label: l10n.filterNetwork,
                                tone: StatusTone.tertiary,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (_pendingAction != null)
                    FilledButton.icon(
                      key: AppKeys.downloadPackageUpdate(app.id),
                      onPressed: _submittingDownload || _checkingUpdate
                          ? null
                          : _downloadPendingAction,
                      icon: narrow ? null : const Icon(Icons.download),
                      label: Text(l10n.downloadAction),
                    ),
                  if (_pendingAction != null)
                    OutlinedButton.icon(
                      key: AppKeys.checkPackageUpdate(app.id),
                      onPressed: _checkingUpdate || _submittingDownload
                          ? null
                          : _checkForUpdate,
                      icon: narrow ? null : const Icon(Icons.refresh),
                      label: Text(
                        _checkingUpdate ? l10n.checking : l10n.checkUpdate,
                      ),
                    )
                  else
                    FilledButton.icon(
                      key: AppKeys.checkPackageUpdate(app.id),
                      onPressed: _checkingUpdate ? null : _checkForUpdate,
                      icon: narrow ? null : const Icon(Icons.refresh),
                      label: Text(
                        _checkingUpdate ? l10n.checking : l10n.checkUpdate,
                      ),
                    ),
                  Tooltip(
                    message: pinWriter == null
                        ? l10n.apiMissingBody('tracked.set_policy')
                        : '',
                    child: OutlinedButton.icon(
                      onPressed: pinWriter == null
                          ? null
                          : () => _togglePin(pinWriter),
                      icon: narrow
                          ? null
                          : Icon(
                              _pin == null
                                  ? Icons.push_pin_outlined
                                  : Icons.push_pin,
                            ),
                      label: Text(
                        _pin == null ? l10n.pinVersion : l10n.unpinVersion,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(key: AppKeys.updateCheckStatus, _status!),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  key: AppKeys.updateCheckError,
                  _error!,
                  style: TextStyle(color: scheme.error),
                ),
              ),
            if (activeTask != null && visualPhase != null)
              _ActiveTaskCard(
                task: activeTask,
                visualPhase: visualPhase,
                normalized: normalized,
                speed: speed,
              ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: <Widget>[
                      _VersionCell(
                        label: l10n.installedLabel,
                        value: displayVersion(app.installedVersion, l10n),
                      ),
                      Icon(Icons.arrow_forward, color: scheme.outline),
                      _VersionCell(
                        label: l10n.latestLabel,
                        value: displayVersion(latestVersion, l10n),
                        highlight: available || _pendingAction != null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (app.hasFreeNetworkWarning)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Card(
                  color: scheme.tertiaryContainer,
                  child: ListTile(
                    leading: narrow
                        ? null
                        : Icon(Icons.public, color: scheme.onTertiaryContainer),
                    title: Text(l10n.networkAccessRequired),
                    subtitle: Text(l10n.networkAccessRequiredBody),
                    textColor: scheme.onTertiaryContainer,
                  ),
                ),
              ),
            if (app.diagnostics.isNotEmpty) ...<Widget>[
              SectionHeader(l10n.detailDiagnostics),
              for (final diagnostic in app.diagnostics)
                ListTile(
                  leading: Icon(Icons.warning_amber, color: scheme.error),
                  title: Text(diagnostic.message),
                  subtitle: Text(diagnostic.code),
                ),
            ],
            TrackingOptionsSection(
              key: ValueKey<String>('tracking.${app.id}'),
              packageId: app.id,
              client: configRpcClientFor(getter),
              installedVersion: app.installedVersion,
              onChanged: () {
                _reloadSnapshotAndApp();
              },
            ),
            _InsightSections(insight: _insight, app: app),
            SectionHeader(l10n.packageIdLabel),
            ListTile(
              leading: const Icon(Icons.tag),
              title: Text(l10n.packageIdLabel),
              subtitle: Text(app.id),
            ),
            if (app.repositoryId != null)
              ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: Text(l10n.repositoryLabel),
                subtitle: Text(
                  '${app.repositoryId} · ${repositoryDisplayName(app.repositoryId!, l10n)}',
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ActiveTaskCard extends StatelessWidget {
  const _ActiveTaskCard({
    required this.task,
    required this.visualPhase,
    required this.normalized,
    required this.speed,
  });

  final RuntimeTaskSnapshot task;
  final TaskVisualPhase visualPhase;
  final NormalizedTaskProgress? normalized;
  final DownloadSpeedSample? speed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = normalized?.percent;
    final isIndeterminate = isTaskVisualPhaseIndeterminate(visualPhase);
    final isPaused = visualPhase == TaskVisualPhase.paused;
    final metrics = visualPhase == TaskVisualPhase.downloading
        ? formatTransferMetrics(
            normalized: normalized,
            l10n: l10n,
            bytesPerSecond: speed?.bytesPerSecond,
            eta: speed?.eta,
          )
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        color: scheme.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      taskVisualPhaseLabel(visualPhase, l10n),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  if (percent != null)
                    Text(
                      l10n.percent(percent),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  if (task.capabilities.cancel)
                    IconButton(
                      tooltip: l10n.cancel,
                      icon: const Icon(Icons.close, size: 20),
                      visualDensity: VisualDensity.compact,
                      onPressed: () async {
                        final services = AppServices.of(context);
                        await services.getter.cancelRuntimeTask(task.taskId);
                        await services.tasks.refresh();
                      },
                    ),
                ],
              ),
              if (metrics != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  metrics,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              ExpressiveLinearProgress(
                value: isIndeterminate ? null : normalized?.fraction,
                animate:
                    !isPaused &&
                    visualPhase != TaskVisualPhase.queued &&
                    visualPhase != TaskVisualPhase.waitingUser,
                color: isPaused ? scheme.outline : scheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VersionCell extends StatelessWidget {
  const _VersionCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Semantics(
        label: '$label $value',
        excludeSemantics: true,
        child: Column(
          children: <Widget>[
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: highlight ? theme.colorScheme.primary : null,
                fontWeight: highlight ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InsightSections extends StatelessWidget {
  const _InsightSections({required this.insight, required this.app});

  final Future<PackageInsight>? insight;
  final AppSummary app;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (insight == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader(l10n.detailChangelog),
          const ApiMissingTile(api: 'package.insight → releases[].changelog'),
          SectionHeader(l10n.detailVersions),
          const ApiMissingTile(api: 'package.insight → releases[]'),
          SectionHeader(l10n.detailSources),
          const ApiMissingTile(
            api: 'package.insight → sources[] (overlay chain)',
          ),
          SectionHeader(l10n.detailSecurity),
          const ApiMissingTile(api: 'package.advisories (OSV)'),
        ],
      );
    }
    return FutureBuilder<PackageInsight>(
      future: insight,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return ListTile(
            leading: const Icon(Icons.error_outline),
            title: Text(l10n.errorTitle),
            subtitle: Text('${snapshot.error}'),
          );
        }
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final latest = data.releases.isEmpty ? null : data.releases.first;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (data.summary != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Text(data.summary!, style: theme.textTheme.bodyLarge),
              ),
            if (latest?.changelog != null) ...<Widget>[
              SectionHeader(l10n.detailChangelog),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          latest!.version,
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(latest.changelog!),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            SectionHeader(l10n.detailSecurity),
            if (data.advisories.isEmpty)
              ListTile(
                leading: Icon(Icons.shield_outlined, color: scheme.primary),
                title: Text(l10n.noAdvisories),
              )
            else
              for (final advisory in data.advisories)
                ListTile(
                  leading: Icon(Icons.gpp_maybe, color: scheme.error),
                  title: Text('${advisory.id} · ${advisory.severity}'),
                  subtitle: Text(
                    advisory.fixedIn == null
                        ? advisory.summary
                        : '${advisory.summary}\n→ ${advisory.fixedIn}',
                  ),
                ),
            SectionHeader(l10n.detailVersions),
            for (final release in data.releases)
              ListTile(
                dense: true,
                leading: Icon(
                  release.version == app.installedVersion
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: release.version == app.installedVersion
                      ? scheme.primary
                      : scheme.outline,
                ),
                title: Text(release.version),
                subtitle: Text(
                  <String>[
                    if (release.publishedAt != null)
                      MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(release.publishedAt!),
                    ...release.artifactNames,
                  ].join(' · '),
                ),
                trailing: release.channel == 'stable'
                    ? null
                    : StatusBadge(
                        label: release.channel,
                        tone: StatusTone.tertiary,
                      ),
              ),
            SectionHeader(l10n.detailSources),
            for (final source in data.sources)
              ListTile(
                leading: Icon(
                  source.active
                      ? Icons.radio_button_checked
                      : Icons.layers_outlined,
                  color: source.active ? scheme.primary : scheme.outline,
                ),
                title: Text('${source.repositoryId} · ${source.providerId}'),
                subtitle: source.detail == null ? null : Text(source.detail!),
              ),
          ],
        );
      },
    );
  }
}
