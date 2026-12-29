import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/proposed_getter_api.dart';
import '../../data/source_permission_grants.dart';
import '../../app/app_shell.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../web/web_update_checks.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/package_platform.dart';
import '../../shared/update_eligibility.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../onboarding/fresh_install_setup_page.dart';
import '../discover/discover_page.dart';
import '../onboarding/migration_page.dart';
import '../package_detail/package_detail_page.dart';

import '../sources/permission_grant_sheet.dart';
import 'update_selection.dart';

part 'update_row.dart';

/// Home destination: what needs updating right now, with multi-select and
/// "Update all".
class UpdatesPage extends StatefulWidget {
  const UpdatesPage({super.key});

  @override
  State<UpdatesPage> createState() => _UpdatesPageState();
}

class _UpdatesPageState extends State<UpdatesPage> {
  final UpdateSelectionController _selection = UpdateSelectionController();
  bool _webChecking = false;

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
      if (summary.errors.isNotEmpty) {
        final l10n = AppLocalizations.of(context);
        final first = summary.errors.entries.first;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              [
                l10n.failed,
                '(${summary.errors.length}/${apps.length}):',
                '${first.key}:',
                first.value.toString(),
              ].join(' '),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _webChecking = false);
    }
  }

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  GetterAdapter get _getter => AppServices.of(context).getter;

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    if (!mounted) return;
    _selection.beginManualUpdate(<String>[for (final app in apps) app.id]);
    await _startUpdates(apps);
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
      final result = await getter.checkPackageForUpdate(
        app.id,
        installedVersion: app.installedVersion,
        pinVersion: app.pinVersion,
      );
      final action = result.action;
      if (action == null) {
        _selection.setLocalPhase(
          app.id,
          LocalUpdatePhase.error,
          error: result.update.status,
        );
        return;
      }
      await getter.submitRuntimeAction(action.actionId);
      _selection.setLocalPhase(app.id, LocalUpdatePhase.queued);
      await tasks.refresh();
    } catch (error) {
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
              } else if (app.updateStatus == 'no_candidates' ||
                  app.diagnostics.isNotEmpty) {
                attention.add(app);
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
                      : const Icon(Icons.refresh),
                  onPressed: kIsWeb
                      ? (_webChecking ? null : () => _checkAllOnWeb(apps))
                      : shell.reloadSnapshot,
                ),
              ],
            );
            return Scaffold(
              key: AppKeys.homeRoute,
              body: CustomScrollView(
                slivers: <Widget>[
                  if (selecting)
                    SliverAppBar(
                      key: AppKeys.selectionBar,
                      leading: IconButton(
                        key: AppKeys.cancelSelection,
                        tooltip: l10n.cancelSelection,
                        icon: const Icon(Icons.close),
                        onPressed: _selection.exit,
                      ),
                      title: menu
                          ? null
                          : Text(
                              _selection.mode == SelectionMode.updateAll
                                  ? l10n.updateAll
                                  : l10n.selectedCount(manualCount),
                            ),
                      actions: <Widget>[
                        if (manual && !menu)
                          TextButton(
                            onPressed: selectAll,
                            child: Text(l10n.selectAll),
                          ),
                        if (manual && menu)
                          IconButton(
                            tooltip: l10n.selectAll,
                            onPressed: selectAll,
                            icon: const Icon(Icons.select_all),
                          ),
                      ],
                    )
                  else if (menu)
                    SliverAppBar(actions: actions)
                  else
                    SliverAppBar.medium(
                      title: Text(l10n.navUpdates),
                      actions: actions,
                    ),
                  if (menu && manual)
                    SliverToBoxAdapter(
                      child: FilledButton(
                        key: AppKeys.updateSelected,
                        onPressed: manualCount == 0 ? null : updateSelected,
                        child: Text(l10n.updateSelected(manualCount)),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: ReadableWidth(
                      child: _SummaryCard(
                        updateCount: data?.updateCount ?? 0,
                        unknownCount: unknown.length,
                        status: snap.hasError
                            ? l10n.getterUnavailable
                            : data?.status ?? l10n.loading,
                        deviceLines: _deviceStatusLines(l10n, apps, segments),
                        loading: snap.connectionState != ConnectionState.done,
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
                  if (staleError != null && data != null)
                    SliverToBoxAdapter(
                      child: ReadableWidth(
                        child: _BannerCard(
                          key: const ValueKey<String>('web-stale-banner'),
                          icon: Icons.cloud_off_outlined,
                          title: l10n.webStaleDataTitle,
                          body: l10n.webStaleDataBody(staleError.toString()),
                          onTap: shell.reloadSnapshot,
                          emphasized: true,
                        ),
                      ),
                    ),
                  if (data != null && data.diagnostics.isNotEmpty)
                    SliverToBoxAdapter(
                      child: ReadableWidth(
                        child: _BannerCard(
                          icon: Icons.info_outline,
                          title: l10n.startupDiagnostics,
                          body: data.diagnostics
                              .map((d) => d.message)
                              .join('\n'),
                        ),
                      ),
                    ),
                  if (data?.setup.needsPackageSetup ?? false)
                    SliverToBoxAdapter(
                      child: ReadableWidth(
                        child: _BannerCard(
                          key: AppKeys.openFreshInstallSetup,
                          icon: Icons.auto_awesome,
                          title: l10n.setUpInstalledApps,
                          body: l10n.setUpInstalledAppsBody,
                          onTap: _openFreshInstallSetup,
                          emphasized: true,
                        ),
                      ),
                    ),
                  if (snap.connectionState == ConnectionState.done &&
                      apps.isEmpty &&
                      !(data?.setup.needsPackageSetup ?? false))
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: StateView(
                        key: AppKeys.updatesEmpty,
                        icon: Icons.inventory_2_outlined,
                        title: l10n.libraryEmpty,
                        body: kIsWeb
                            ? l10n.discoverEmptyBody
                            : l10n.importLegacyBody,
                        action: kIsWeb
                            ? FilledButton.tonalIcon(
                                onPressed: () => openDiscoverPage(context),
                                icon: const Icon(Icons.explore_outlined),
                                label: Text(l10n.discoverTitle),
                              )
                            : _getter.supportsLegacyRoomImport
                            ? FilledButton.tonalIcon(
                                onPressed: _openMigration,
                                icon: const Icon(Icons.move_down),
                                label: Text(l10n.importLegacy),
                              )
                            : null,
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
                          ),
                          ..._section(
                            l10n.sectionPinned,
                            pinned,
                            segments,
                            eligibility,
                            tasksStore,
                          ),
                          ..._section(
                            l10n.sectionStatusUnknown,
                            unknown,
                            segments,
                            eligibility,
                            tasksStore,
                          ),
                          if (upToDate.isNotEmpty)
                            ExpansionTile(
                              shape: const Border(),
                              collapsedShape: const Border(),
                              title: Text(l10n.showUpToDate(upToDate.length)),
                              children: _rows(
                                upToDate,
                                segments,
                                eligibility,
                                tasksStore,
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
              floatingActionButton: manual && !menu
                  ? FloatingActionButton.extended(
                      key: AppKeys.updateSelected,
                      onPressed: manualCount == 0 ? null : updateSelected,
                      icon: const Icon(Icons.download),
                      label: Text(l10n.updateSelected(manualCount)),
                    )
                  : shellFab(context),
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
      final name = device.displayName.isEmpty
          ? l10n.localDevice
          : device.displayName;
      lines.add(
        _DeviceLine(
          local: device.local,
          text: <String>[name, l10n.updatesAvailable(count)].join(' · '),
        ),
      );
    }
    return lines;
  }

  List<Widget> _section(
    String title,
    List<AppSummary> apps,
    SegmentContext segments,
    UpdateEligibilityIndex eligibility,
    RuntimeTasksStore tasksStore, {
    String? subtitle,
    Widget? trailing,
  }) {
    if (apps.isEmpty) return const <Widget>[];
    return <Widget>[
      SectionHeader(title, subtitle: subtitle, trailing: trailing),
      ..._rows(apps, segments, eligibility, tasksStore),
    ];
  }

  /// Rows of one section, segmented by device (local first, then remotes)
  /// with dashed device-name dividers when remote endpoints exist.
  List<Widget> _rows(
    List<AppSummary> apps,
    SegmentContext segments,
    UpdateEligibilityIndex eligibility,
    RuntimeTasksStore tasksStore,
  ) {
    final deviceSegments = groupByDevice(apps, segments);
    final widgets = <Widget>[];
    for (final segment in deviceSegments) {
      if (segments.hasRemoteHosts) {
        widgets.add(DeviceDivider(device: segment.device));
      }
      for (final app in segment.items) {
        widgets.add(
          UpdateRow(
            app: app,
            eligibility: eligibility.of(app),
            selection: _selection,
            task: tasksStore.taskForPackage(app.id),
            speed: tasksStore.speedForPackage(app.id),
            platformTag: segments.platformOf(app),
          ),
        );
      }
    }
    return widgets;
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.updateCount,
    this.unknownCount = 0,
    required this.status,
    required this.loading,
    required this.showUpdateAll,
    required this.onUpdateAll,
    this.deviceLines = const <_DeviceLine>[],
  });

  /// Per-device status lines; when non-empty they replace [status] and the
  /// title gets a "· N devices" suffix.

  final int updateCount;
  final int unknownCount;
  final String status;
  final bool loading;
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
    final onContainer = hasUpdates
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    return Padding(
      padding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        key: AppKeys.updateSummary,
        color: hasUpdates ? scheme.primaryContainer : scheme.surfaceContainer,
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
                          : unknownCount > 0
                          ? Icons.help_outline
                          : Icons.verified_outlined,
                      size: 32,
                      color: onContainer,
                    ),
                    const SizedBox(width: 16),
                  ],
                  Expanded(
                    child: Text(
                      deviceLines.isEmpty
                          ? (updateCount == 0 && unknownCount > 0
                                ? l10n.statusUnknownSummary(unknownCount)
                                : l10n.updatesAvailable(updateCount))
                          : '${l10n.updatesAvailable(updateCount)} · '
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
                    child: deviceLines.isEmpty
                        ? Text(
                            status,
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

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.onTap,
    this.emphasized = false,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        color: emphasized ? scheme.tertiaryContainer : null,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: narrowWindow(context) ? null : Icon(icon),
          title: Text(title),
          subtitle: Text(body),
          trailing: onTap == null ? null : const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }
}
