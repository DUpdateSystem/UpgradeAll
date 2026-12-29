import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../sources/permission_grant_sheet.dart';
import '../sources/permissions_management_page.dart';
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
  String? _status;
  String? _error;
  Future<PackageInsight>? _insight;
  String? _localPin;
  bool _pinOverridden = false;
  AppSummary? _refreshedApp;
  List<String> _missingFromCheckError = const <String>[];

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
    final services = AppServices.of(context);
    services.grants.ensureCatalog(services.getter).catchError((_) {});
  }

  @override
  void didUpdateWidget(PackageDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id) {
      _status = null;
      _error = null;
      _pinOverridden = false;
      _refreshedApp = null;
      _missingFromCheckError = const <String>[];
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
      // Keep last known AppSummary if reload fails.
    }
  }

  Future<void> _checkForUpdate() async {
    if (_checkingUpdate) return;
    final l10n = AppLocalizations.of(context);
    final services = AppServices.of(context);
    final getter = services.getter;
    setState(() {
      _checkingUpdate = true;
      _status = l10n.checking;
      _error = null;
    });
    try {
      final result = await getter.checkPackageForUpdate(
        widget.app.id,
        installedVersion: widget.app.installedVersion,
        pinVersion: _pin,
      );
      final action = result.action;
      if (action == null) {
        if (!mounted) return;
        setState(() => _status = l10n.noUpdateTask(result.update.status));
        return;
      }
      final task = await getter.submitRuntimeAction(action.actionId);
      await services.tasks.refresh();
      if (!mounted) return;
      setState(() => _status = l10n.submittedTask(task.taskId));
      ShellScope.goTo(context, ShellDestination.tasks);
    } catch (error) {
      if (!mounted) return;
      final raw = error.toString();
      final missingIds = parsePermissionRequiredIds(raw);
      setState(() {
        _status = null;
        if (missingIds != null && missingIds.isNotEmpty) {
          _missingFromCheckError = missingIds;
          final sep = l10n.localeName.startsWith('zh') ? '、' : ', ';
          final names = missingIds
              .map((id) => permissionDisplayName(id, l10n))
              .join(sep);
          _error = l10n.detailPermissionCheckError(names);
        } else {
          _error = raw;
        }
      });
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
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

  /// Tapping the permission banner: if internet access for app scripts is
  /// still missing, ask with the ADR-0015 confirmation sheet and grant it;
  /// otherwise open the permissions page.
  List<PendingGrant> _pendingGrantsFor(
    SourcePermissionGrantStore grants,
    AppSummary app,
  ) => grants.pendingGrantsForPackage(
    packageId: app.id,
    packageName: app.name,
    hasFreeNetworkWarning: app.hasFreeNetworkWarning,
    diagnosticMessages: app.diagnostics.map((d) => d.message),
    extraRequiredIds: _missingFromCheckError,
  );

  Future<void> _authorizeNetwork() async {
    final services = AppServices.of(context);
    final grants = services.grants;
    final l10n = AppLocalizations.of(context);
    try {
      await grants.ensureCatalog(services.getter);
      if (grants.hasRpc) await grants.refresh();
    } catch (_) {}
    if (!mounted) return;
    final app = _currentApp;
    final pending = _pendingGrantsFor(grants, app);
    if (pending.isEmpty) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => const PermissionsManagementPage(),
        ),
      );
      if (!mounted) return;
      setState(() {
        _error = null;
        _missingFromCheckError = const <String>[];
      });
      await _reloadSnapshotAndApp();
      return;
    }
    final ok = await confirmPermissionGrants(context, pending);
    if (!ok || !mounted) return;
    try {
      await grants.apply(pending);
      if (!mounted) return;
      setState(() {
        _error = null;
        _missingFromCheckError = const <String>[];
      });
      await _reloadSnapshotAndApp();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.permissionBannerGranted)),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = _currentApp;
    final getter = AppServices.of(context).getter;
    final grants = AppServices.of(context).grants;
    final pinWriter = getter is TrackedPackagePolicyWriter
        ? getter as TrackedPackagePolicyWriter
        : null;
    final available = app.updateStatus == 'available' && _pin == null;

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
                  FilledButton.icon(
                    key: AppKeys.checkPackageUpdate(app.id),
                    onPressed: _checkingUpdate ? null : _checkForUpdate,
                    icon: narrow
                        ? null
                        : Icon(available ? Icons.download : Icons.refresh),
                    label: Text(
                      _checkingUpdate
                          ? l10n.checking
                          : available
                          ? l10n.update
                          : l10n.checkUpdate,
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
                        value: displayVersion(app.latestVersion, l10n),
                        highlight: available,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: grants,
              builder: (context, _) {
                final pending = _pendingGrantsFor(grants, app);
                if (!app.hasFreeNetworkWarning && pending.isEmpty) {
                  return const SizedBox.shrink();
                }
                return _PermissionBanner(
                  app: app,
                  pending: pending,
                  onAuthorize: _authorizeNetwork,
                );
              },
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
              onChanged: () => ShellScope.read(context).reloadSnapshot(),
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

/// Tappable permission banner on the package detail page.
class _PermissionBanner extends StatelessWidget {
  const _PermissionBanner({
    required this.app,
    required this.pending,
    required this.onAuthorize,
  });

  final AppSummary app;
  final List<PendingGrant> pending;
  final Future<void> Function() onAuthorize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final granted = pending.isEmpty;
    final singleNetworkOnly =
        pending.length == 1 &&
        pending.single.permissionId == SourcePermissionIds.network;
    final title = granted
        ? l10n.permissionBannerGranted
        : singleNetworkOnly
        ? l10n.networkAccessRequired
        : l10n.permissionsRequiredCount(pending.length);
    final subtitle = granted
        ? l10n.permissionBannerManage
        : singleNetworkOnly
        ? '${l10n.permissionAllowNetworkBody} ${l10n.permissionBannerTapHint}'
        : '${pending.map((p) => permissionDisplayName(p.permissionId, l10n)).join(' · ')} · ${l10n.permissionBannerTapHint}';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        color: scheme.tertiaryContainer,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: AppKeys.detailPermissionBanner,
          leading: narrowWindow(context)
              ? null
              : Icon(
                  granted ? Icons.verified_user_outlined : Icons.public,
                  color: scheme.onTertiaryContainer,
                ),
          title: Text(title),
          subtitle: Text(subtitle),
          textColor: scheme.onTertiaryContainer,
          trailing: Icon(
            Icons.chevron_right,
            color: scheme.onTertiaryContainer,
          ),
          onTap: onAuthorize,
        ),
      ),
    );
  }
}
