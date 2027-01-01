import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/proposed_getter_api.dart';
import '../../data/source_permission_grants.dart';
import '../../app/app_shell.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/data_host_client.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/source_remediation.dart';
import '../../getter_adapter.dart';
import '../../shared/remediation_card.dart';
import '../../web/web_update_checks.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/launch_logo.dart';
import '../../shared/package_display.dart';
import '../../shared/package_platform.dart';
import '../../shared/page_layout.dart';
import '../../shared/permission_required.dart';
import '../../shared/abi_mismatch.dart';
import '../../shared/self_install_policy.dart';
import '../../shared/ui_labels.dart';
import '../../shared/update_eligibility.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../onboarding/fresh_install_setup_page.dart';
import '../discover/discover_page.dart';
import '../onboarding/migration_page.dart';
import '../dependencies/unused_dependencies_section.dart';
import '../package_detail/package_detail_page.dart';
import '../sources/permission_grant_sheet.dart';
import 'update_selection.dart';
import '../../linux/getter_daemon_ui.dart';

part 'update_row.dart';

/// Fresh-install setup scans the Android installed-app inventory through the
/// host bridge; Web, Linux and CLI adapters report it as unsupported.
bool _freshInstallSetupAvailable(BuildContext context) =>
    !kIsWeb && AppServices.of(context).hostBridge != null;

/// Legacy Room import exists only on the Android app, which has the host bridge.
bool _legacyImportAvailable(BuildContext context) =>
    AppServices.of(context).hostBridge != null;

/// Home destination: what needs updating right now, with multi-select and
/// "Update all".
class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  Future<void> _pullToRefresh(ShellController shell) async {
    shell.reloadSnapshot();
    try {
      await shell.snapshot;
    } catch (_) {
      // The page shows the load error itself.
    }
  }

  final UpdateSelectionController _selection = UpdateSelectionController();
  bool _webChecking = false;
  SourceRemediation? _remediation;

  Future<void> _checkAllOnWeb(List<AppSummary> apps) async {
    if (_webChecking) return;
    if (apps.isEmpty) {
      ShellScope.read(context).reloadSnapshot();
      return;
    }
    setState(() => _webChecking = true);
    try {
      final summary = await runWebUpdateChecks(
        context,
        List<AppSummary>.of(apps),
      );
      if (!mounted) return;
      ShellScope.read(context).reloadSnapshot();
      SourceRemediation? foundRem;
      for (final err in summary.errors.values) {
        foundRem ??= extractSourceRemediation(err);
      }
      for (final res in summary.results.values) {
        foundRem ??= res.remediation;
      }
      if (foundRem != null) {
        setState(() => _remediation = foundRem);
      }
      if (summary.errors.isNotEmpty) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.updateChecksFailed(
                summary.errors.length,
                apps.length,
                _checkErrorText(l10n, '${summary.errors.values.first}'),
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _webChecking = false);
    }
  }

  static String _checkErrorText(AppLocalizations l10n, String raw) =>
      isPermissionRequiredText(raw)
      ? humanizePermissionRequiredText(raw, l10n)
      : userFacingDetail(l10n, raw);

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  GetterAdapter get _getter => AppServices.of(context).getter;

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
    if (mounted) setState(() => _remediation = null);
  }

  Future<void> _openFreshInstallSetup() async {
    final getter = _getter;
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => FreshInstallSetupPage(getter: getter),
      ),
    );
    if (!mounted) return;
    ShellScope.read(context).reloadSnapshot();
  }

  void _openMigration() {
    final services = AppServices.of(context);
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => MigrationPage(
          getter: services.getter,
          legacyMigrationPlatform: services.legacyMigrationPlatform,
        ),
      ),
    );
  }

  Future<void> _authorizeAndUpdate(
    List<AppSummary> apps,
    UpdateEligibilityIndex eligibility,
  ) async {
    final grants = AppServices.of(context).grants;
    final lines = eligibility.pendingGrantsFor(apps);
    final ok = await confirmPermissionGrants(context, lines);
    if (!ok || !mounted) return;
    try {
      await grants.apply(lines);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    _selection.beginManualUpdate(<String>[for (final app in apps) app.id]);
    await _startUpdates(apps);
  }

  /// Explicitly authorize the permissions that block attention packages.
  ///
  /// Shows the same ADR-0015 confirmation sheet as Sources; nothing is
  /// granted unless the user confirms. Updates refresh after granting.
  Future<void> _authorizeMissing(List<PendingGrant> lines) async {
    await authorizeMissingPermissions(context, lines);
  }

  Future<void> _startUpdates(List<AppSummary> apps) async {
    final getter = _getter;
    final tasks = AppServices.of(context).tasks;
    for (final app in apps) {
      unawaited(_runOne(getter, tasks, app));
    }
  }

  Future<void> _runOne(
    GetterAdapter getter,
    RuntimeTasksStore tasks,
    AppSummary app,
  ) async {
    try {
      if (await packageSelfActionBlocked(getter, app.id)) return;
      final result = await getter.checkPackageForUpdate(
        app.id,
        installedVersion: app.installedVersion,
        pinVersion: app.pinVersion,
      );
      if (result.remediation != null && mounted) {
        setState(() => _remediation = result.remediation);
      }
      final action = result.action;
      if (action == null) {
        _selection.setLocalPhase(
          app.id,
          LocalUpdatePhase.error,
          error: result.diagnostics.isEmpty
              ? result.update.status
              : result.diagnostics.first.message,
        );
        return;
      }
      await getter.submitRuntimeAction(action.actionId);
      _selection.setLocalPhase(app.id, LocalUpdatePhase.queued);
      await tasks.refresh();
    } catch (error) {
      final rem = extractSourceRemediation(error);
      if (rem != null && mounted) {
        setState(() => _remediation = rem);
      }
      _selection.setLocalPhase(app.id, LocalUpdatePhase.error, error: '$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = ShellScope.of(context);
    final tasksStore = AppServices.of(context).tasks;
    final grants = AppServices.of(context).grants;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        _selection,
        tasksStore,
        grants,
      ]),
      builder: (context, _) {
        final cached = shell.cachedSnapshot;
        return FutureBuilder<(GetterSnapshot, SegmentContext)>(
          initialData: cached != null ? (cached, const SegmentContext()) : null,
          future: () async {
            await grants.ensureCatalog(_getter);
            final snapshot = await shell.snapshot;
            final segments = await shell.segmentContext;
            return (snapshot, segments);
          }(),
          builder: (context, snap) {
            final staleError = snap.hasError ? snap.error : null;
            final data = snap.data?.$1 ?? (staleError != null ? cached : null);
            final segments = snap.data?.$2 ?? const SegmentContext();
            final eligibility = UpdateEligibilityIndex(
              segments.facts,
              grants: grants,
              sources: <String, SourcePermissionProfile>{
                for (final profile in grants.profiles) profile.id: profile,
              },
            );
            final apps = data?.apps ?? const <AppSummary>[];

            final available = <AppSummary>[];
            final permissionGroup = <AppSummary>[];
            final pinned = <AppSummary>[];
            final attention = <AppSummary>[];
            final notChecked = <AppSummary>[];
            final notInstalled = <AppSummary>[];
            final unknown = <AppSummary>[];
            final upToDate = <AppSummary>[];
            for (final app in apps) {
              final e = eligibility.of(app);
              if (e.isPinned) {
                pinned.add(app);
              } else if (e.updatable && e.needsPermissions) {
                permissionGroup.add(app);
              } else if (e.updatable) {
                available.add(app);
              } else if (appProblemDiagnostics(app).isNotEmpty) {
                attention.add(app);
              } else if (isAppNotCheckedYet(app)) {
                notChecked.add(app);
              } else if (app.updateStatus == 'no_candidates') {
                attention.add(app);
              } else if (app.updateStatus == 'not_installed') {
                notInstalled.add(app);
              } else if (app.updateStatus == 'unknown') {
                unknown.add(app);
              } else {
                upToDate.add(app);
              }
            }

            final selecting = _selection.isSelecting;
            final updateAllCount = available.length;
            final manualCount = _selection.manual.length;
            final menu = usesNavigationMenu(context);
            final manual = _selection.mode == SelectionMode.manual;
            void updateSelected() {
              final chosen = [
                for (final app in [...available, ...permissionGroup])
                  if (_selection.manual.contains(app.id)) app,
              ];
              _selection.beginManualUpdate([for (final a in chosen) a.id]);
              _startUpdates(chosen);
            }

            void selectAll() => _selection.selectAllManual([
              for (final a in [...available, ...permissionGroup]) a.id,
            ]);

            final actions = shellAppBarActions(
              context,
              leading: [
                if (!kIsWeb)
                  IconButton(
                    key: AppKeys.selectPackages,
                    tooltip: l10n.selectPackages,
                    icon: const Icon(Icons.checklist),
                    onPressed: () => _selection.enterManual(),
                  ),
                IconButton(
                  key: AppKeys.refreshUpdates,
                  tooltip: l10n.checkForUpdates,
                  icon: kIsWeb && _webChecking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : RefreshLogoIcon(
                          busy: snap.connectionState != ConnectionState.done,
                          registerLaunchTarget: false,
                        ),
                  onPressed: kIsWeb
                      ? (_webChecking ? null : () => _checkAllOnWeb(apps))
                      : shell.reloadSnapshot,
                ),
              ],
            );
            final startupProblems = startupProblemDiagnostics(
              data?.diagnostics ?? const <GetterDiagnostic>[],
            );
            // Keep the empty state while a rebuild refreshes existing data.
            final showEmpty =
                (snap.connectionState == ConnectionState.done ||
                    snap.hasData) &&
                apps.isEmpty &&
                !(snap.hasError && data == null) &&
                !(data?.setup.needsPackageSetup ?? false);
            return InitialLoadReporter(
              done:
                  snap.connectionState == ConnectionState.done || snap.hasError,
              child: Scaffold(
                key: AppKeys.homeRoute,
                body: SafeSystemInsets(
                  // Pull down to reload the tracked apps from getter (for
                  // example after a backup restore).
                  child: RefreshIndicator(
                    onRefresh: () => _pullToRefresh(shell),
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: <Widget>[
                        if (menu)
                          SliverAppBar(
                            key: selecting ? AppKeys.selectionBar : null,
                            leading: selecting
                                ? IconButton(
                                    key: AppKeys.cancelSelection,
                                    tooltip: l10n.cancelSelection,
                                    icon: const Icon(Icons.close),
                                    onPressed: _selection.exit,
                                  )
                                : null,
                            actions: selecting
                                ? <Widget>[
                                    if (manual)
                                      IconButton(
                                        tooltip: l10n.selectAll,
                                        onPressed: selectAll,
                                        icon: const Icon(Icons.select_all),
                                      ),
                                  ]
                                : actions,
                          )
                        else if (selecting)
                          SliverPageAppBar(
                            key: AppKeys.selectionBar,
                            leading: IconButton(
                              key: AppKeys.cancelSelection,
                              tooltip: l10n.cancelSelection,
                              icon: const Icon(Icons.close),
                              onPressed: _selection.exit,
                            ),
                            title: _selection.mode == SelectionMode.updateAll
                                ? l10n.updateAll
                                : l10n.selectedCount(manualCount),
                            actions: <Widget>[
                              if (manual)
                                TextButton(
                                  onPressed: selectAll,
                                  child: Text(l10n.selectAll),
                                ),
                              const SizedBox(width: 4),
                            ],
                          )
                        else
                          SliverPageAppBar(
                            title: l10n.navUpdates,
                            actions: actions,
                          ),
                        if (menu && manual)
                          SliverToBoxAdapter(
                            child: FilledButton(
                              key: AppKeys.updateSelected,
                              onPressed: manualCount == 0
                                  ? null
                                  : updateSelected,
                              child: Text(l10n.updateSelected(manualCount)),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: ReadableWidth(
                            child: _SummaryCard(
                              updateCount: data?.updateCount ?? 0,
                              attentionCount: attention.length,
                              notInstalledCount: notInstalled.length,
                              unknownCount: unknown.length,
                              unknownDevicesWithoutApps: segments.devices
                                  .where(
                                    (d) =>
                                        segments.unknownStatusDevices.contains(
                                          d.id,
                                        ) &&
                                        !apps.any(
                                          (a) => segments.deviceIdOf(a) == d.id,
                                        ),
                                  )
                                  .length,
                              trackedCount: data == null ? null : apps.length,
                              hasUncheckedApps: notChecked.isNotEmpty,
                              status: snap.hasError
                                  ? l10n.getterUnavailable
                                  : data?.status ?? l10n.loading,
                              deviceLines: _deviceStatusLines(
                                l10n,
                                apps,
                                segments,
                              ),
                              loading:
                                  snap.connectionState != ConnectionState.done,
                              showUpdateAll:
                                  !kIsWeb &&
                                  _selection.mode != SelectionMode.updateAll &&
                                  updateAllCount > 0,
                              onUpdateAll: () {
                                _selection.beginUpdateAll(<String>[
                                  for (final a in available) a.id,
                                ]);
                                _startUpdates(available);
                              },
                            ),
                          ),
                        ),
                        if (showEmpty)
                          SliverToBoxAdapter(
                            child: ReadableWidth(
                              child: Padding(
                                key: AppKeys.updatesEmpty,
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  8,
                                ),
                                child: Column(
                                  children: <Widget>[
                                    Text(
                                      l10n.libraryEmpty,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      kIsWeb
                                          ? l10n.discoverEmptyBody
                                          : _legacyImportAvailable(context)
                                          ? l10n.importLegacyBody
                                          : l10n.discoverBrowseBody,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 8,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        FilledButton.icon(
                                          // Wide layouts keep the keyed action in the rail.
                                          key:
                                              windowSizeClassOf(
                                                context,
                                              ).usesNavigationBar
                                              ? AppKeys.openAddPackage
                                              : null,
                                          onPressed: () =>
                                              AppShell.openAddPackage(context),
                                          icon: const Icon(Icons.add),
                                          label: Text(l10n.addPackage),
                                        ),
                                        if (kIsWeb)
                                          TextButton.icon(
                                            key: AppKeys.updatesEmptyImport,
                                            onPressed: () =>
                                                openDiscoverPage(context),
                                            icon: const Icon(
                                              Icons.explore_outlined,
                                            ),
                                            label: Text(l10n.discoverTitle),
                                          )
                                        else if (!kIsWeb &&
                                            !_legacyImportAvailable(context))
                                          TextButton.icon(
                                            key: AppKeys.updatesEmptyImport,
                                            onPressed: () =>
                                                openDiscoverPage(context),
                                            icon: const Icon(
                                              Icons.travel_explore,
                                            ),
                                            label: Text(l10n.discoverBrowse),
                                          )
                                        else if (!kIsWeb)
                                          TextButton.icon(
                                            key: AppKeys.updatesEmptyImport,
                                            onPressed: _openMigration,
                                            icon: const Icon(Icons.move_down),
                                            label: Text(l10n.importLegacy),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: ReadableWidth(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                for (final banner in <Widget>[
                                  if (staleError != null &&
                                      data == null &&
                                      isGetterDaemonNotRunning(staleError))
                                    const GetterDaemonNotRunningView()
                                  else if (staleError != null && data == null)
                                    NoticeCard(
                                      key: const ValueKey<String>(
                                        'startup-error-banner',
                                      ),
                                      icon: abiMismatchOf(staleError) == null
                                          ? Icons.cloud_off_outlined
                                          : Icons.memory_outlined,
                                      title: abiMismatchOf(staleError) == null
                                          ? l10n.getterUnavailable
                                          : l10n.abiMismatchTitle,
                                      body:
                                          abiMismatchOf(
                                            staleError,
                                          )?.localizedMessage(l10n) ??
                                          userFacingDetail(l10n, '$staleError'),
                                      onTap: shell.reloadSnapshot,
                                      tone: StatusTone.tertiary,
                                    ),
                                  if (staleError != null && data != null)
                                    NoticeCard(
                                      key: const ValueKey<String>(
                                        'web-stale-banner',
                                      ),
                                      icon: Icons.cloud_off_outlined,
                                      title: l10n.webStaleDataTitle,
                                      body: l10n.webStaleDataBody(
                                        userFacingDetail(l10n, '$staleError'),
                                      ),
                                      onTap: shell.reloadSnapshot,
                                      tone: StatusTone.tertiary,
                                    ),
                                  if ((data?.setup.needsPackageSetup ??
                                          false) &&
                                      _freshInstallSetupAvailable(context))
                                    NoticeCard(
                                      key: AppKeys.openFreshInstallSetup,
                                      icon: Icons.auto_awesome,
                                      title: l10n.setUpInstalledApps,
                                      body: l10n.setUpInstalledAppsBody,
                                      onTap: _openFreshInstallSetup,
                                      tone: StatusTone.tertiary,
                                    ),
                                  if (_remediation != null)
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                              child: SourceRemediationCard(
                                remediation: _remediation!,
                                onSaveSecret: _saveRemediationSecret,
                                onRetry: kIsWeb
                                    ? () => _checkAllOnWeb(apps)
                                    : () async {
                                        setState(() => _remediation = null);
                                        shell.reloadSnapshot();
                                      },
                              ),
                            ),
                          ),
                        if (startupProblems.isNotEmpty)
                                    NoticeCard(
                                      icon: Icons.info_outline,
                                      title: l10n.startupDiagnostics,
                                      body: startupProblems
                                          .map(
                                            (d) =>
                                                startupDiagnosticText(l10n, d),
                                          )
                                          .join('\n'),
                                    ),
                                ])
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: banner,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: ReadableWidth(
                            child: Column(
                              key: AppKeys.updatesList,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                ..._section(
                                  l10n.sectionAvailable,
                                  available,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                ),
                                UnusedDependenciesSection(
                                  onChanged: () =>
                                      ShellScope.read(context).reloadSnapshot(),
                                ),
                                ..._section(
                                  l10n.needsPermissions,
                                  permissionGroup,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                  subtitle: l10n.needsPermissionsBody,
                                  trailing: TextButton(
                                    key: AppKeys.authorizeAndUpdate,
                                    onPressed: () => _authorizeAndUpdate(
                                      permissionGroup,
                                      eligibility,
                                    ),
                                    child: Text(l10n.authorizeAndUpdate),
                                  ),
                                ),
                                ..._section(
                                  l10n.sectionAttention,
                                  attention,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                  trailing: _attentionAuthorizeAction(
                                    attention,
                                  ),
                                  onAuthorize: _authorizeMissing,
                                ),
                                ..._section(
                                  l10n.diagNotCheckedYet,
                                  notChecked,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                ),
                                ..._section(
                                  l10n.statusNotInstalled,
                                  notInstalled,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                ),
                                ..._section(
                                  l10n.updateStatusUnknown,
                                  unknown,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                ),
                                ..._section(
                                  l10n.sectionPinned,
                                  pinned,
                                  segments,
                                  eligibility,
                                  tasksStore,
                                ),
                                if (upToDate.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 20),
                                    child: GroupedCard(
                                      children: <Widget>[
                                        ExpansionTile(
                                          shape: const Border(),
                                          collapsedShape: const Border(),
                                          title: Text(
                                            l10n.showUpToDate(upToDate.length),
                                          ),
                                          children: _rows(
                                            upToDate,
                                            segments,
                                            eligibility,
                                            tasksStore,
                                            grouped: false,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                SizedBox(
                                  key: AppKeys.listBottomSpacer,
                                  height: manual && !menu
                                      ? 88
                                      : listBottomPaddingForFab(context),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                floatingActionButton: manual && !menu
                    ? FloatingActionButton.extended(
                        key: AppKeys.updateSelected,
                        onPressed: manualCount == 0 ? null : updateSelected,
                        icon: const Icon(Icons.download),
                        label: Text(l10n.updateSelected(manualCount)),
                      )
                    : showEmpty ||
                          (snap.connectionState != ConnectionState.done &&
                              !snap.hasData)
                    ? null
                    : shellFab(context),
              ),
            );
          },
        );
      },
    );
  }

  /// One status line per connected getter endpoint (local first), used by the
  /// overview card when remote devices exist.
  List<_DeviceLine> _deviceStatusLines(
    AppLocalizations l10n,
    List<AppSummary> apps,
    SegmentContext segments,
  ) {
    if (!segments.hasRemoteHosts) return const <_DeviceLine>[];
    final ordered = <DeviceSummary>[
      ...segments.devices.where((d) => d.local),
      ...segments.devices.where((d) => !d.local),
    ];
    final lines = <_DeviceLine>[];
    for (final device in ordered) {
      final count = apps
          .where(
            (a) =>
                segments.deviceIdOf(a) == device.id &&
                a.updateStatus == 'available' &&
                a.pinVersion == null,
          )
          .length;
      final missing = apps
          .where(
            (a) =>
                segments.deviceIdOf(a) == device.id &&
                a.updateStatus == 'not_installed',
          )
          .length;
      final unknown = apps
          .where(
            (a) =>
                segments.deviceIdOf(a) == device.id &&
                a.updateStatus == 'unknown',
          )
          .length;
      final deviceApps = apps
          .where((a) => segments.deviceIdOf(a) == device.id)
          .length;
      final statusUnknown =
          unknown > 0 ||
          (deviceApps == 0 &&
              segments.unknownStatusDevices.contains(device.id));
      final name = device.displayName.isEmpty
          ? l10n.localDevice
          : device.displayName;
      lines.add(
        _DeviceLine(
          local: device.local,
          text: <String>[
            name,
            count == 0 && statusUnknown
                ? (unknown > 0
                      ? l10n.summaryUnknown(unknown)
                      : l10n.updateStatusUnknown)
                : count == 0 && missing > 0
                ? l10n.summaryNotInstalled(missing)
                : l10n.updatesAvailable(count),
          ].join(' · '),
        ),
      );
    }
    return lines;
  }

  /// Union of missing permissions across attention packages, as grant lines.
  static List<PendingGrant> attentionGrants(List<AppSummary> attention) {
    final lines = <PendingGrant>[];
    final seen = <String>{};
    for (final app in attention) {
      final ids = permissionRequiredIdsOfApp(app);
      if (ids == null) continue;
      for (final line in pendingGrantsForPermissionIds(
        ids,
        sectionId: app.id,
        sectionTitle: app.name,
      )) {
        if (seen.add(line.permissionId)) lines.add(line);
      }
    }
    return lines;
  }

  Widget? _attentionAuthorizeAction(List<AppSummary> attention) {
    final lines = attentionGrants(attention);
    if (lines.isEmpty) return null;
    return TextButton(
      key: AppKeys.authorizeAttention,
      onPressed: () => _authorizeMissing(lines),
      child: Text(AppLocalizations.of(context).authorizeAttention),
    );
  }

  List<Widget> _section(
    String title,
    List<AppSummary> apps,
    SegmentContext segments,
    UpdateEligibilityIndex eligibility,
    RuntimeTasksStore tasksStore, {
    String? subtitle,
    Widget? trailing,
    Future<void> Function(List<PendingGrant> lines)? onAuthorize,
  }) {
    if (apps.isEmpty) return const <Widget>[];
    return <Widget>[
      SectionHeader(title, subtitle: subtitle, trailing: trailing),
      ..._rows(
        apps,
        segments,
        eligibility,
        tasksStore,
        onAuthorize: onAuthorize,
      ),
    ];
  }

  /// Rows of one section, segmented by device (local first, then remotes)
  /// with dashed device-name dividers when remote endpoints exist. Each
  /// device's rows form one card unless [grouped] is false.
  List<Widget> _rows(
    List<AppSummary> apps,
    SegmentContext segments,
    UpdateEligibilityIndex eligibility,
    RuntimeTasksStore tasksStore, {
    Future<void> Function(List<PendingGrant> lines)? onAuthorize,
    bool grouped = true,
  }) {
    final deviceSegments = groupByDevice(apps, segments);
    final widgets = <Widget>[];
    for (final segment in deviceSegments) {
      if (segments.hasRemoteHosts) {
        widgets.add(DeviceDivider(device: segment.device));
      }
      final rows = <Widget>[
        for (final app in segment.items)
          UpdateRow(
            app: app,
            eligibility: eligibility.of(app),
            selection: _selection,
            task: tasksStore.taskForPackage(app.id),
            speed: tasksStore.speedForPackage(app.id),
            platforms: segments.platformsOf(app),
            onAuthorize: onAuthorize,
          ),
      ];
      if (grouped) {
        widgets.add(GroupedCard(dividerIndent: 72, children: rows));
      } else {
        widgets.addAll(rows);
      }
    }
    return widgets;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.updateCount,
    this.attentionCount = 0,
    this.trackedCount,
    this.hasUncheckedApps = false,
    required this.status,
    required this.loading,
    this.notInstalledCount = 0,
    this.unknownCount = 0,
    this.unknownDevicesWithoutApps = 0,
    required this.showUpdateAll,
    required this.onUpdateAll,
    this.deviceLines = const <_DeviceLine>[],
  });

  /// Per-device status lines; when non-empty they replace [status] and the
  /// title gets a "· N devices" suffix.

  final int updateCount;

  /// Packages listed under "Needs attention".
  final int attentionCount;

  /// Number of tracked apps, or null while the snapshot is loading.
  final int? trackedCount;
  final bool hasUncheckedApps;
  final String status;
  final bool loading;
  final int notInstalledCount;
  final int unknownCount;
  final int unknownDevicesWithoutApps;
  final bool showUpdateAll;
  final VoidCallback onUpdateAll;
  final List<_DeviceLine> deviceLines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final narrow = narrowWindow(context);
    final hasUpdates = updateCount > 0;
    // With nothing tracked there is nothing that could be up to date.
    final nothingTracked = trackedCount == 0 && !loading;
    final unchecked = !nothingTracked && updateCount == 0 && hasUncheckedApps;
    final summaryTitle = nothingTracked
        ? l10n.summaryNoTrackedApps
        : unchecked
        ? l10n.diagNotCheckedYet
        : updateCount == 0 && unknownCount > 0
        ? l10n.summaryUnknown(unknownCount)
        : updateCount == 0 && unknownDevicesWithoutApps > 0
        ? l10n.updateStatusUnknown
        : updateCount == 0 && notInstalledCount > 0
        ? l10n.summaryNotInstalled(notInstalledCount)
        : l10n.updatesAvailable(updateCount);
    // No updates, but some packages could not be checked or need a grant:
    // never claim everything is up to date.
    final needsIntervention = !hasUpdates && !loading && attentionCount > 0;
    final onContainer = hasUpdates
        ? scheme.onPrimaryContainer
        : needsIntervention
        ? scheme.onTertiaryContainer
        : scheme.onSurfaceVariant;
    return Padding(
      padding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        key: AppKeys.updateSummary,
        color: hasUpdates
            ? scheme.primaryContainer
            : needsIntervention
            ? scheme.tertiaryContainer
            : scheme.surfaceContainer,
        child: Padding(
          padding: EdgeInsets.all(narrow ? 8 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (!narrow) ...[
                    Icon(
                      hasUpdates
                          ? Icons.system_update
                          : needsIntervention
                          ? Icons.report_problem_outlined
                          : nothingTracked || unchecked
                          ? Icons.info_outline
                          : unknownCount > 0 || unknownDevicesWithoutApps > 0
                          ? Icons.help_outline
                          : Icons.verified_outlined,
                      size: 32,
                      color: onContainer,
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Text(
                      needsIntervention
                          ? l10n.summaryNeedsIntervention
                          : deviceLines.isEmpty
                          ? summaryTitle
                          : '$summaryTitle · '
                                '${l10n.deviceCount(deviceLines.length)}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: hasUpdates ? scheme.onPrimaryContainer : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                key: AppKeys.getterStatus,
                children: <Widget>[
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: SizedBox.square(
                        dimension: 12,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  Flexible(
                    child: needsIntervention && deviceLines.isEmpty
                        ? Text(
                            l10n.summaryNeedsAttentionBody(attentionCount),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: onContainer,
                            ),
                          )
                        : deviceLines.isEmpty
                        ? Text(
                            getterLifecycleStatusText(l10n, status),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: onContainer,
                            ),
                          )
                        : Column(
                            key: AppKeys.summaryDeviceLines,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              for (var i = 0; i < deviceLines.length; i++)
                                Padding(
                                  padding: EdgeInsets.only(top: i == 0 ? 0 : 4),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        deviceLines[i].local
                                            ? Icons.smartphone
                                            : Icons.desktop_windows_outlined,
                                        size: 16,
                                        color: onContainer,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          deviceLines[i].text,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(color: onContainer),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
              if (showUpdateAll) ...<Widget>[
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(
                    key: AppKeys.updateAll,
                    onPressed: onUpdateAll,
                    icon: narrow ? null : const Icon(Icons.download),
                    label: Text(l10n.updateAll),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceLine {
  const _DeviceLine({required this.local, required this.text});

  final bool local;
  final String text;
}
