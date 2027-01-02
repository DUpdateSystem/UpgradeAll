import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../sources/permission_grant_sheet.dart';
import '../sources/permissions_management_page.dart';
import '../config/config_widgets.dart';
import '../../data/proposed_getter_api.dart';
import '../../data/data_host_client.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/source_remediation.dart';
import '../../getter_adapter.dart';
import '../../shared/remediation_card.dart';
import '../../web/web_update_checks.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/page_layout.dart';
import '../../shared/app_diagnostic_tile.dart';
import '../../shared/permission_required.dart';
import '../../shared/self_install_guard.dart';
import '../../shared/self_install_policy.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../dependencies/package_dependencies_section.dart';
import 'tracking_options.dart';

/// Full-screen package detail (compact / medium windows).
class PackageDetailPage extends StatelessWidget {
  const PackageDetailPage({
    super.key,
    required this.app,
    this.selectedRepository,
  });

  final AppSummary app;
  final String? selectedRepository;

  static Future<void> open(
    BuildContext context,
    AppSummary app, {
    String? selectedRepository,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) =>
            PackageDetailPage(app: app, selectedRepository: selectedRepository),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: AppKeys.appDetailRoute,
      appBar: PageAppBar(title: Text(app.name)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: PackageDetailView(
            app: app,
            showName: false,
            selectedRepository: selectedRepository,
          ),
        ),
      ),
    );
  }
}

/// Package detail body, reused by the list–detail pane on wide windows.
class PackageDetailView extends StatefulWidget {
  const PackageDetailView({
    super.key,
    required this.app,
    this.showName = true,
    this.selectedRepository,
    this.onBack,
  });

  final VoidCallback? onBack;

  final AppSummary app;

  /// Only Discover makes an explicit choice. Other checks resolve the current world.
  final String? selectedRepository;

  /// Whether the header repeats the app name. False when the surrounding page
  /// already shows it as its title.
  final bool showName;

  @override
  State<PackageDetailView> createState() => _PackageDetailViewState();
}

class _PackageDetailViewState extends State<PackageDetailView> {
  bool _checkingUpdate = false;
  bool _submittingDownload = false;
  String? _status;
  String? _error;
  SourceRemediation? _remediation;
  String? _rawError;
  String? _webLatestVersion;
  Future<PackageInsight>? _insight;
  String? _localPin;
  bool _pinOverridden = false;
  AppSummary? _refreshedApp;
  RuntimeUpdateSummary? _checkedUpdate;
  RuntimeIssuedAction? _pendingAction;
  List<RuntimeReleaseCandidate> _checkedReleases =
      const <RuntimeReleaseCandidate>[];

  bool _authorizing = false;

  /// Permissions getter asked for during the last check, on top of the ones
  /// in the snapshot's diagnostics.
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
    if (_permissionsRefreshedFor != widget.app.id) {
      _permissionsRefreshedFor = widget.app.id;
      _refreshPermissions(services);
    }
  }

  /// Package id whose permissions were re-read when this detail opened.
  String? _permissionsRefreshedFor;

  /// Re-reads `permissions.list` when the detail opens.
  ///
  /// The grant store loads `permissions.list` once (often right after sign-in,
  /// before any app source is synced). On the Web UI that first answer can
  /// predate the repository sync, so it does not list `allow_free_network`
  /// with its `script:<package>:<file>` subjects yet, and the initial card
  /// would only show the source permissions until Authorize re-read the list.
  Future<void> _refreshPermissions(AppServices services) async {
    try {
      // Wait for the first load so an identical in-flight read is not reused.
      await services.grants.ensureCatalog(services.getter);
      if (services.grants.hasRpc) await services.grants.refresh();
    } catch (_) {
      // Keep showing the permissions already known.
    }
  }

  @override
  void didUpdateWidget(PackageDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id) {
      _status = null;
      _error = null;
      _remediation = null;
      _rawError = null;
      _webLatestVersion = null;
      _pinOverridden = false;
      _refreshedApp = null;
      _checkedUpdate = null;
      _pendingAction = null;
      _checkedReleases = const <RuntimeReleaseCandidate>[];
      _missingFromCheckError = const <String>[];
      _insight = _insightSource?.loadPackageInsight(widget.app.id);
      _permissionsRefreshedFor = widget.app.id;
      _refreshPermissions(AppServices.of(context));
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
    final status = switch (result.update.status) {
      'up_to_date' => l10n.updateCheckUpToDate,
      'no_candidates' => l10n.updateCheckNoCandidates,
      _ => l10n.noUpdateTask(result.update.status),
    };
    // Lua may have recovered from a failed provider call; show what it reported.
    return <String>[
      status,
      for (final d in result.diagnostics) '${d.code}: ${d.message}',
    ].join('\n');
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
      _remediation = null;
      _rawError = null;
    });
    if (kIsWeb) {
      try {
        final summary = await runWebUpdateChecks(
          context,
          <AppSummary>[widget.app],
          pinVersion: _pin,
          usePinOverride: true,
        );
        if (!mounted) return;
        final error = summary.errors[widget.app.id];
        final result = summary.results[widget.app.id];
        final latest = result?.update.selectedVersion;
        setState(() {
          if (error != null) {
            _setCheckError(l10n, error);
          } else if (result != null) {
            _missingFromCheckError = const <String>[];
            _remediation = result.remediation;
            if (latest != null && latest.isNotEmpty) {
              _webLatestVersion = latest;
              _status = l10n.unknownStatusWithLatestLine(latest);
            } else {
              _status = l10n.noUpdateTask(result.update.status);
            }
          }
        });
        if (result != null && error == null) {
          ShellScope.read(context).reloadSnapshot();
        }
      } finally {
        if (mounted) setState(() => _checkingUpdate = false);
      }
      return;
    }
    try {
      final result = await getter.checkPackageForUpdate(
        current.id,
        repositoryId: widget.selectedRepository,
        installedVersion: current.installedVersion,
        pinVersion: _pin,
      );
      if (!mounted) return;
      await _reloadSnapshotAndApp();
      if (!mounted) return;
      final alreadyInstalled = _isSelectedVersionInstalled(result);
      setState(() {
        _checkedUpdate = result.update;
        _checkedReleases = result.package.updates;
        _pendingAction = alreadyInstalled ? null : result.action;
        _status = alreadyInstalled
            ? l10n.updateCheckUpToDate
            : _checkResultStatus(l10n, result);
        _error = null;
        _remediation = result.remediation;
        _rawError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _setCheckError(l10n, error));
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  void _setCheckError(AppLocalizations l10n, Object error) {
    final raw = error.toString();
    final missingIds = parsePermissionRequiredIds(raw);
    final remediation = extractSourceRemediation(error);
    _status = null;
    _remediation = remediation;
    if (missingIds != null && missingIds.isNotEmpty) {
      // The permission card explains this error and offers the fix.
      _missingFromCheckError = missingIds;
      _error = null;
      _rawError = null;
    } else {
      _error = remediation != null ? null : userFacingDetail(l10n, raw);
      _rawError = remediation != null ? null : raw.trim();
    }
  }

  Future<void> _saveRemediationSecret(
    String providerId,
    String key,
    String value,
  ) async {
    final services = AppServices.of(context);
    final rpc = providerSetupRpcClientFor(services.getter);
    if (rpc != null) {
      await rpc.putSecret(providerId, key, value);
    } else {
      await const MethodChannelDataHostClient().putSecret(key, value);
    }
  }

  Future<void> _downloadPendingAction() async {
    final action = _pendingAction;
    if (action == null || _submittingDownload || _checkingUpdate) return;
    if (await packageSelfActionBlocked(
      AppServices.of(context).getter,
      widget.app.id,
    )) {
      return;
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    final services = AppServices.of(context);
    final getter = services.getter;
    setState(() {
      _submittingDownload = true;
      _error = null;
      _rawError = null;
    });
    try {
      await getter.submitRuntimeAction(action.actionId);
      await services.tasks.refresh();
      if (!mounted) return;
      setState(() {
        _pendingAction = null;
        _status = l10n.submittedTask;
      });
      ShellScope.goTo(context, ShellDestination.tasks);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = userFacingDetail(l10n, '$error');
        _rawError = '$error'.trim();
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
        useSafeArea: false,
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

  /// Everything this app still needs, merged from the grant store, the
  /// snapshot diagnostics and the last check.
  List<PendingGrant> _pendingGrantsFor(
    SourcePermissionGrantStore grants,
    AppSummary app,
  ) {
    final pending = grants.pendingGrantsForPackage(
      packageId: app.id,
      packageName: app.name,
      hasFreeNetworkWarning: app.hasFreeNetworkWarning,
      diagnosticMessages: app.diagnostics.map((d) => d.message),
      extraRequiredIds: _missingFromCheckError,
    );
    if (pending.isNotEmpty) return pending;
    // getter still reports a missing permission the store considers granted
    // (for example it was revoked elsewhere): getter is right.
    return pendingGrantsForPermissionIds(
      <String>[...?permissionRequiredIdsOfApp(app), ..._missingFromCheckError],
      sectionId: app.id,
      sectionTitle: app.name,
    );
  }

  /// Single entry point of the permission card: one ADR-0015 confirmation for
  /// everything the app needs, then a reload that clears stale errors.
  Future<void> _authorize() async {
    if (_authorizing) return;
    final services = AppServices.of(context);
    final grants = services.grants;
    final l10n = AppLocalizations.of(context);
    setState(() => _authorizing = true);
    try {
      try {
        await grants.ensureCatalog(services.getter);
        if (grants.hasRpc) await grants.refresh();
      } catch (_) {
        // Fall back to what is already known; apply() reports real failures.
      }
      if (!mounted) return;
      final pending = _pendingGrantsFor(grants, _currentApp);
      if (pending.isEmpty) {
        await Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const PermissionsManagementPage(),
          ),
        );
      } else {
        final ok = await confirmPermissionGrants(context, pending);
        if (!ok || !mounted) return;
        await grants.apply(pending);
      }
      if (!mounted) return;
      setState(() {
        _error = null;
        _rawError = null;
        _missingFromCheckError = const <String>[];
      });
      await _reloadSnapshotAndApp();
      if (!mounted) return;
      setState(
        () => _insight = _insightSource?.loadPackageInsight(widget.app.id),
      );
      if (pending.isNotEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.permissionsGranted)));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(userFacingDetail(l10n, '$error'))));
    } finally {
      if (mounted) setState(() => _authorizing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final app = _currentApp;
    final getter = AppServices.of(context).getter;
    // Missing permissions have their own card.
    final problems = <GetterDiagnostic>[
      for (final d in appProblemDiagnostics(app))
        if (!isPermissionRequiredDiagnostic(d)) d,
    ];
    final grants = AppServices.of(context).grants;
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
        // Keep the end of the page scrollable above the system navigation
        // bar even if an ancestor consumed the MediaQuery bottom padding.
        final bottomInset =
            View.of(context).viewPadding.bottom /
            View.of(context).devicePixelRatio;
        return ListView(
          padding: EdgeInsets.fromLTRB(0, 8, 0, 32 + bottomInset),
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
                        if (widget.showName) ...<Widget>[
                          Text(app.name, style: theme.textTheme.headlineSmall),
                          const SizedBox(height: 8),
                        ],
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
                                label: repositoryDisplayName(
                                  app.repositoryId!,
                                  l10n,
                                ),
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
                        const SizedBox(height: 8),
                        SelectableText(
                          app.id,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (_pendingAction != null)
                    SelfInstallActionGuard(
                      packageId: app.id,
                      getter: AppServices.maybeOf(context)?.getter,
                      builder: (context, selfDisabled, tooltip) =>
                          selfInstallTooltip(
                            disabled: selfDisabled,
                            tooltip: tooltip,
                            child: FilledButton.icon(
                              key: AppKeys.downloadPackageUpdate(app.id),
                              onPressed:
                                  _submittingDownload ||
                                      _checkingUpdate ||
                                      selfDisabled
                                  ? null
                                  : _downloadPendingAction,
                              icon: narrow
                                  ? null
                                  : const Icon(Icons.download),
                              label: Text(l10n.downloadAction),
                            ),
                          ),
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
                  if (pinWriter != null)
                    OutlinedButton.icon(
                      onPressed: () => _togglePin(pinWriter),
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
                ],
              ),
            ),
            if (_checkedReleases.any((r) => r.artifacts.isNotEmpty))
              _buildReleaseFiles(context),
            if (_status != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(key: AppKeys.updateCheckStatus, _status!),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: _UpdateCheckErrorBanner(
                  message: humanizePermissionRequiredText(_error!, l10n),
                  rawDetails: _rawError,
                ),
              ),
            if (_remediation != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SourceRemediationCard(
                  remediation: _remediation!,
                  onSaveSecret: _saveRemediationSecret,
                  onRetry: _checkForUpdate,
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
                        value:
                            app.updateStatus == 'not_installed' &&
                                app.installedVersion == null
                            ? l10n.statusNotInstalled
                            : displayVersion(app.installedVersion, l10n),
                      ),
                      Icon(Icons.arrow_forward, color: scheme.outline),
                      _VersionCell(
                        label: l10n.latestLabel,
                        value: displayVersion(
                          kIsWeb
                              ? (_webLatestVersion ?? latestVersion)
                              : latestVersion,
                          l10n,
                        ),
                        highlight: available || _pendingAction != null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: grants,
              builder: (context, _) => _PermissionPrompt(
                app: app,
                pending: _pendingGrantsFor(grants, app),
                busy: _authorizing,
                onAuthorize: _authorize,
              ),
            ),
            if (problems.isNotEmpty) ...<Widget>[
              SectionHeader(l10n.detailDiagnostics),
              GroupedCard(
                children: <Widget>[
                  for (final diagnostic in problems)
                    AppDiagnosticTile(diagnostic: diagnostic),
                ],
              ),
            ],
            for (final diagnostic in app.diagnostics.where(
              isNotCheckedDiagnostic,
            ))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GroupedCard(
                  children: <Widget>[AppDiagnosticTile(diagnostic: diagnostic)],
                ),
              ),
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
          ],
        );
      },
    );
  }
  /// Lists every artifact getter reported for the checked releases. Artifacts
  /// getter/luaclass flagged `manual_only` are shown as manual-only; tapping
  /// any artifact asks getter to use exactly that artifact.
  Widget _buildReleaseFiles(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selectedVersion = _checkedUpdate?.selectedVersion;
    final selectedArtifact = _checkedUpdate?.selectedArtifactName;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ExpansionTile(
        key: const ValueKey<String>('release-files'),
        tilePadding: EdgeInsets.zero,
        title: Text(l10n.releaseFilesTitle),
        children: <Widget>[
          for (final release in _checkedReleases)
            if (release.artifacts.isNotEmpty) ...<Widget>[
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    release.version,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
              ),
              for (final artifact in release.artifacts)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    release.version == selectedVersion &&
                            artifact.name == selectedArtifact
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  title: Text(artifact.fileName),
                  subtitle: artifact.manualOnly
                      ? Text(l10n.releaseFileManualOnly)
                      : null,
                  trailing:
                      release.version == selectedVersion &&
                          artifact.name == selectedArtifact
                      ? Text(l10n.releaseFileSelected)
                      : null,
                  enabled: !_checkingUpdate && !_submittingDownload,
                  onTap: () => _selectReleaseArtifact(release, artifact),
                ),
            ],
        ],
      ),
    );
  }

  Future<void> _selectReleaseArtifact(
    RuntimeReleaseCandidate release,
    RuntimeReleaseArtifact artifact,
  ) async {
    final l10n = AppLocalizations.of(context);
    final getter = AppServices.of(context).getter;
    final current = _currentApp;
    setState(() {
      _checkingUpdate = true;
      _error = null;
    });
    try {
      final result = await getter.checkPackageForUpdate(
        current.id,
        repositoryId: widget.selectedRepository,
        installedVersion: current.installedVersion,
        pinVersion: _pin,
        version: release.version,
        artifactName: artifact.name,
      );
      if (!mounted) return;
      setState(() {
        _checkedUpdate = result.update;
        _checkedReleases = result.package.updates;
        _pendingAction = result.action;
        _status = _checkResultStatus(l10n, result);
        _error = null;
        _rawError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _setCheckError(l10n, error));
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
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
                      // This card has no install action, so do not ask the
                      // user to "Confirm install" here.
                      visualPhase == TaskVisualPhase.waitingUser
                          ? l10n.readyToInstall
                          : taskVisualPhaseLabel(visualPhase, l10n),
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
    if (insight == null) return const SizedBox.shrink();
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
          return Padding(
            padding: const EdgeInsets.only(top: 12),
            child: GroupedCard(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(l10n.errorTitle),
                  subtitle: Text(userFacingDetail(l10n, '${snapshot.error}')),
                ),
              ],
            ),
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
            GroupedCard(
              children: <Widget>[
                if (data.advisories.isEmpty)
                  ListTile(
                    leading: Icon(Icons.shield_outlined, color: scheme.primary),
                    title: Text(l10n.noAdvisories),
                  )
                else
                  for (final advisory in data.advisories)
                    ListTile(
                      leading: Icon(Icons.gpp_maybe, color: scheme.error),
                      title: Text(
                        advisorySeverityLabel(l10n, advisory.severity),
                      ),
                      subtitle: Text(
                        advisory.fixedIn == null
                            ? advisory.summary
                            : '${advisory.summary}\n→ ${advisory.fixedIn}',
                      ),
                    ),
              ],
            ),
            PackageDependenciesSection(
              app: app,
              onWorldChanged: () {
                try {
                  ShellScope.read(context).reloadSnapshot();
                } catch (_) {}
              },
            ),
            if (data.releases.isNotEmpty) ...<Widget>[
              SectionHeader(l10n.detailVersions),
              GroupedCard(
                children: <Widget>[
                  for (final release in data.releases)
                    _ReleaseTile(
                      release: release,
                      installed: release.version == app.installedVersion,
                    ),
                ],
              ),
            ],
            if (data.sources.isNotEmpty) ...<Widget>[
              SectionHeader(l10n.detailSources),
              GroupedCard(
                children: <Widget>[
                  for (final source in data.sources)
                    ListTile(
                      leading: Icon(
                        source.active
                            ? Icons.radio_button_checked
                            : Icons.layers_outlined,
                        color: source.active ? scheme.primary : scheme.outline,
                      ),
                      title: Text(
                        repositoryDisplayName(source.repositoryId, l10n),
                      ),
                      subtitle: source.detail == null
                          ? null
                          : Text(source.detail!),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ReleaseTile extends StatelessWidget {
  const _ReleaseTile({required this.release, required this.installed});

  final PackageRelease release;
  final bool installed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final details = <String>[
      if (release.publishedAt != null)
        MaterialLocalizations.of(
          context,
        ).formatMediumDate(release.publishedAt!),
      ...release.artifactNames,
    ].join(' · ');
    return ListTile(
      leading: Icon(
        installed ? Icons.check_circle : Icons.circle_outlined,
        color: installed ? scheme.primary : scheme.outline,
      ),
      title: Text(release.version),
      subtitle: details.isEmpty ? null : Text(details),
      trailing: installed
          ? StatusBadge(label: l10n.installedLabel, tone: StatusTone.primary)
          : release.channel == 'stable'
          ? null
          : StatusBadge(
              label: releaseChannelLabel(l10n, release.channel),
              tone: StatusTone.tertiary,
            ),
    );
  }
}

/// The only permission surface on the detail page.
///
/// While something is missing it is a card with one Authorize button; once
/// everything is allowed it becomes a quiet row that opens permission
/// management.
class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({
    required this.app,
    required this.pending,
    required this.busy,
    required this.onAuthorize,
  });

  final AppSummary app;
  final List<PendingGrant> pending;
  final bool busy;
  final VoidCallback onAuthorize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Non-null (possibly empty, when the ids could not be read) while getter
    // refuses to check the app.
    final blockedBy = permissionRequiredIdsOfApp(app);
    if (pending.isEmpty && blockedBy == null) {
      if (!app.hasFreeNetworkWarning) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: GroupedCard(
          children: <Widget>[
            ListTile(
              key: AppKeys.detailPermissionBanner,
              leading: narrowWindow(context)
                  ? null
                  : const Icon(Icons.verified_user_outlined),
              title: Text(l10n.permissionBannerGranted),
              subtitle: Text(l10n.permissionBannerManage),
              trailing: const Icon(Icons.chevron_right),
              onTap: onAuthorize,
            ),
          ],
        ),
      );
    }

    final ids = <String>[for (final grant in pending) grant.permissionId];
    final onlyNetwork =
        ids.length == 1 && ids.single == SourcePermissionIds.network;
    final title = ids.length > 1
        ? l10n.permissionsRequiredCount(ids.length)
        : onlyNetwork && blockedBy == null
        ? l10n.networkAccessRequired
        : permissionRequiredSummary(ids, l10n);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: NoticeCard(
        key: AppKeys.detailPermissionBanner,
        tone: StatusTone.tertiary,
        icon: Icons.shield_outlined,
        title: title,
        onTap: busy ? null : onAuthorize,
        body: <String>[
          if (ids.length > 1)
            for (final id in ids) '• ${permissionDisplayName(id, l10n)}',
          onlyNetwork && blockedBy == null
              ? l10n.permissionAllowNetworkBody
              : l10n.permissionRequiredDetailBody,
        ].join('\n'),
        action: FilledButton.icon(
          key: AppKeys.detailAuthorizePermission,
          onPressed: busy ? null : onAuthorize,
          icon: const Icon(Icons.shield_outlined),
          label: Text(l10n.authorizePermission),
        ),
      ),
    );
  }
}

class _UpdateCheckErrorBanner extends StatelessWidget {
  const _UpdateCheckErrorBanner({required this.message, this.rawDetails});

  final String message;
  final String? rawDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final details = rawDetails?.trim() ?? '';
    final hasDetails = details.isNotEmpty && details != message.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          key: AppKeys.updateCheckError,
          message,
          style: TextStyle(color: scheme.error),
        ),
        if (hasDetails)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: const EdgeInsets.only(bottom: 8),
            shape: const Border(),
            collapsedShape: const Border(),
            dense: true,
            title: Text(l10n.diagnosticDetails),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SelectableText(details),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: details)),
                  icon: const Icon(Icons.copy, size: 18),
                  label: Text(l10n.diagnosticCopyDetails),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
