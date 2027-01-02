import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/app_shell.dart';
import '../../app/navigation_history.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../data/proposed_getter_api.dart';
import '../../data/system_packages_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/host_bridge_client.dart';
import '../../data/source_remediation.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../data/source_permission_grants.dart';
import '../../shared/abi_mismatch.dart';
import '../../shared/device_segments.dart';
import '../../shared/permission_required.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/horizontal_chip_bar.dart';
import '../../shared/launch_logo.dart';
import '../../shared/package_display.dart';
import '../../shared/package_platform.dart';
import '../../shared/remediation_card.dart';
import '../../shared/split_pane.dart';
import '../../shared/self_install_guard.dart';
import '../../shared/self_install_policy.dart';
import '../../shared/ui_labels.dart';
import '../../shared/update_eligibility.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../../web/web_update_checks.dart';
import '../onboarding/fresh_install_setup_page.dart';
import '../onboarding/migration_page.dart';
import '../dependencies/unused_dependencies_section.dart';
import '../package_detail/package_detail_page.dart';
import '../sources/system_packages_page.dart';
import '../sources/permission_grant_sheet.dart';
import '../tasks/inline_tasks_section.dart';
import '../../linux/getter_daemon_ui.dart';

enum LibraryFilter { all, updates, pinned, network, notInstalled, magisk }

enum LibrarySort { name, status, source }

bool _freshInstallSetupAvailable(BuildContext context) =>
    !kIsWeb && AppServices.of(context).hostBridge != null;

bool _legacyImportAvailable(BuildContext context) =>
    AppServices.of(context).hostBridge != null;

/// Unified main view merging Tasks (`进行中`), Updates (`可用更新`), and
/// Library (`已是最新` / tracked apps), with desktop draggable list–detail split.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();
  final _libraryHeaderKey = GlobalKey(debugLabel: 'libraryHeader');
  String get _query => _search.text;

  LibraryFilter _filter = LibraryFilter.all;
  LibrarySort _sort = LibrarySort.name;
  String? _platform;
  String? _selectedId;
  double? _listDragWidth;
  Future<RootModulesInventory>? _rootModules;

  Future<RootModulesInventory> _loadRootModules() =>
      _rootModules ??= listRootModules(AppServices.of(context).hostBridge);

  void _refreshRootModules() {
    setState(() => _rootModules = null);
  }
  bool _updatesExpanded = true;
  bool _upToDateExpanded = true;
  bool _checkingUpdates = false;
  final Set<String> _startingAppIds = <String>{};
  SourceRemediation? _remediation;
  Future<GetterSnapshot>? _trackedSnapshot;
  Future<(GetterSnapshot, SegmentContext, UpdateEligibilityIndex)>? _combinedFuture;

  Future<(GetterSnapshot, SegmentContext, UpdateEligibilityIndex)> _loadData(
    ShellController shell,
    SourcePermissionGrantStore grants,
  ) {
    final snap = shell.snapshot;
    if (_trackedSnapshot != snap || _combinedFuture == null) {
      _trackedSnapshot = snap;
      // Attach an immediate error listener so an early rejection before
      // grants.ensureCatalog completes never surfaces as an unhandled error.
      snap.ignore();
      _combinedFuture = () async {
        await grants.ensureCatalog(_getter);
        final s = await snap;
        final sc = await shell.segmentContext;
        return (
          s,
          sc,
          UpdateEligibilityIndex(
            sc.facts,
            grants: grants,
            sources: <String, SourcePermissionProfile>{
              for (final p in grants.profiles) p.id: p,
            },
          ),
        );
      }();
    }
    return _combinedFuture!;
  }

  @override
  void initState() {
    super.initState();
    _selectedId = ShellScope.read(context).focusPackageId;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  GetterAdapter get _getter => AppServices.of(context).getter;

  void _selectPackageId(String? nextId, {bool recordHistory = true}) {
    final prev = _selectedId;
    if (prev == nextId) return;
    if (recordHistory) {
      NavigationHistoryScope.maybeRead(context)?.recordShellSelection<String?>(
        previous: prev,
        next: nextId,
        apply: (value) {
          if (mounted) setState(() => _selectedId = value);
        },
      );
    }
    setState(() => _selectedId = nextId);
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
    if (mounted) setState(() => _remediation = null);
  }

  Future<void> _checkForUpdates(List<AppSummary> apps) async {
    if (_checkingUpdates) return;
    final shell = ShellScope.read(context);
    setState(() => _checkingUpdates = true);
    try {
      if (kIsWeb && apps.isNotEmpty) {
        final summary = await runWebUpdateChecks(
          context,
          List<AppSummary>.of(apps),
        );
        if (!mounted) return;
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
      }
      shell.reloadSnapshot();
      await shell.snapshot;
      shell.markCheckedNow();
    } catch (_) {
      // Snapshot error is rendered by FutureBuilder.
    } finally {
      if (mounted) setState(() => _checkingUpdates = false);
    }
  }

  Future<void> _startUpdates(
    List<AppSummary> apps,
    UpdateEligibilityIndex eligibility,
  ) async {
    if (apps.isEmpty) return;
    final grants = AppServices.of(context).grants;
    final lines = eligibility.pendingGrantsFor(apps);
    if (lines.isNotEmpty) {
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
    }
    if (!mounted) return;
    final getter = _getter;
    final tasks = AppServices.of(context).tasks;
    setState(() {
      for (final app in apps) {
        _startingAppIds.add(app.id);
      }
    });
    for (final app in apps) {
      unawaited(_runOneUpdate(getter, tasks, app));
    }
  }

  Future<void> _runOneUpdate(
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
        if (mounted) {
          final msg = result.diagnostics.isEmpty
              ? result.update.status
              : result.diagnostics.first.message;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                userFacingDetail(AppLocalizations.of(context), msg),
              ),
            ),
          );
        }
        return;
      }
      await getter.submitRuntimeAction(action.actionId);
      await tasks.refresh();
    } catch (error) {
      final rem = extractSourceRemediation(error);
      if (rem != null && mounted) {
        setState(() => _remediation = rem);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFacingDetail(AppLocalizations.of(context), '$error'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _startingAppIds.remove(app.id));
      }
    }
  }

  Future<void> _openFreshInstallSetup() async {
    final getter = _getter;
    await Navigator.of(context).push<void>(
      HistoryPageRoute<void>(
        builder: (context) => FreshInstallSetupPage(getter: getter),
      ),
    );
    if (!mounted) return;
    ShellScope.read(context).reloadSnapshot();
  }

  void _openMigration() {
    final services = AppServices.of(context);
    Navigator.of(context).push<void>(
      HistoryPageRoute<void>(
        builder: (context) => MigrationPage(
          getter: services.getter,
          legacyMigrationPlatform: services.legacyMigrationPlatform,
        ),
      ),
    );
  }

  bool _matches(AppSummary app, SegmentContext segments) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !app.name.toLowerCase().contains(q) &&
        !app.id.toLowerCase().contains(q)) {
      return false;
    }
    if (_platform != null && !segments.platformsOf(app).contains(_platform)) {
      return false;
    }
    return switch (_filter) {
      LibraryFilter.all => true,
      LibraryFilter.updates => app.updateStatus == 'available',
      LibraryFilter.pinned => app.pinVersion != null,
      LibraryFilter.network => app.hasFreeNetworkWarning,
      LibraryFilter.notInstalled => app.updateStatus == 'not_installed',
      LibraryFilter.magisk => app.isMagiskModule,
    };
  }

  List<AppSummary> _sorted(List<AppSummary> input) {
    final copy = List<AppSummary>.of(input);
    switch (_sort) {
      case LibrarySort.name:
        copy.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case LibrarySort.status:
        int rank(AppSummary app) => switch (app.updateStatus) {
          'available' => 0,
          'not_installed' => 1,
          _ => 2,
        };
        copy.sort((a, b) {
          final r = rank(a).compareTo(rank(b));
          return r != 0
              ? r
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
      case LibrarySort.source:
        copy.sort((a, b) {
          final sa = a.repositoryId ?? '';
          final sb = b.repositoryId ?? '';
          final r = sa.compareTo(sb);
          return r != 0
              ? r
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });
    }
    return copy;
  }

  String _filterLabel(LibraryFilter f, AppLocalizations l10n) => switch (f) {
    LibraryFilter.all => l10n.filterAll,
    LibraryFilter.updates => l10n.filterUpdates,
    LibraryFilter.pinned => l10n.filterPinned,
    LibraryFilter.network => l10n.filterNetwork,
    LibraryFilter.notInstalled => l10n.filterNotInstalled,
    LibraryFilter.magisk => l10n.filterMagisk,
  };

  String _formatLastChecked(DateTime? at, AppLocalizations l10n) {
    if (at == null) return l10n.libraryLastCheckedNotYet;
    final diff = DateTime.now().difference(at);
    if (diff.inMinutes < 1) return l10n.libraryLastCheckedJustNow;
    if (diff.inHours < 1) return l10n.libraryLastCheckedMinutes(diff.inMinutes);
    return l10n.libraryLastCheckedHours(diff.inHours);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = ShellScope.of(context);
    final size = windowSizeClassOf(context);
    final split = size.usesSplitPane;
    final menu = usesNavigationMenu(context);
    final tasksStore = AppServices.of(context).tasks;
    final grants = AppServices.of(context).grants;

    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[tasksStore, grants]),
      builder: (context, _) {
        return FutureBuilder<(GetterSnapshot, SegmentContext, UpdateEligibilityIndex)>(
          future: _loadData(shell, grants),
          builder: (context, snap) {
            final cached = shell.cachedSnapshot;
            final loadDone =
                snap.connectionState == ConnectionState.done || snap.hasError;
            if (snap.connectionState == ConnectionState.waiting &&
                cached == null) {
              return InitialLoadReporter(
                done: false,
                child: Scaffold(
                  key: AppKeys.appsRoute,
                  appBar: menu ? null : _listAppBar(context, const <AppSummary>[], busy: true),
                  body: const StateView.loading(),
                ),
              );
            }
            if (snap.hasError && cached == null && isGetterDaemonNotRunning(snap.error)) {
              return const InitialLoadReporter(
                done: true,
                child: Scaffold(
                  key: AppKeys.appsRoute,
                  body: SafeSystemInsets(child: GetterDaemonNotRunningView()),
                ),
              );
            }
            if (snap.hasError && cached == null) {
              final mismatch = abiMismatchOf(snap.error);
              return InitialLoadReporter(
                done: true,
                child: Scaffold(
                  key: AppKeys.appsRoute,
                  appBar: menu ? null : _listAppBar(context, const <AppSummary>[]),
                  body: SafeSystemInsets(
                    child: ReadableWidth(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: <Widget>[
                          NoticeCard(
                            key: const ValueKey<String>('startup-error-banner'),
                            icon: mismatch == null
                                ? Icons.cloud_off_outlined
                                : Icons.memory_outlined,
                            title: mismatch == null
                                ? l10n.getterUnavailable
                                : l10n.abiMismatchTitle,
                            body:
                                mismatch?.localizedMessage(l10n) ??
                                userFacingDetail(l10n, '${snap.error}'),
                            onTap: shell.reloadSnapshot,
                            tone: StatusTone.tertiary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            final data = snap.data;
            final snapshot = data?.$1 ?? cached!;
            final segments = data?.$2 ?? const SegmentContext();
            final eligibility =
                data?.$3 ?? const UpdateEligibilityIndex(<String, PackageFacts>{});
            final apps = snapshot.apps;
            final platforms = <String>{for (final a in apps) ...segments.platformsOf(a)}.toList()..sort();
            if (_platform != null && !platforms.contains(_platform)) {
              _platform = null;
            }
            final visible = _sorted(
              apps.where((a) => _matches(a, segments)).toList(growable: false),
            );
            final selected = apps
                .where((a) => a.id == _selectedId)
                .firstOrNull;
            final detailOnly = !split && selected != null;

            void back() => _selectPackageId(null);

            final listContent = _buildUnifiedList(
              context,
              snapshot: snapshot,
              staleError: snap.hasError ? snap.error : null,
              loadingSnapshot: snap.connectionState != ConnectionState.done,
              apps: apps,
              visible: visible,
              segments: segments,
              platforms: platforms,
              eligibility: eligibility,
              split: split,
              tasksStore: tasksStore,
              shell: shell,
            );

            if (split) {
              return InitialLoadReporter(
                done: loadDone,
                child: Scaffold(
                key: AppKeys.appsRoute,
                body: SafeSystemInsets(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final settings = AppSettingsScope.of(context);
                      final listWidth = resolveListPaneWidth(
                        availableWidth: constraints.maxWidth,
                        defaultWidth: _listPaneWidth(context),
                        preferredWidth: settings.libraryListWidth,
                        dragWidth: _listDragWidth,
                      );
                      return Row(
                        children: <Widget>[
                          SizedBox(
                            width: listWidth,
                            child: Scaffold(
                              appBar: _listAppBar(context, apps, busy: snap.connectionState != ConnectionState.done),
                              body: _pullToRefresh(context, listContent),
                            ),
                          ),
                          ResizableSplitDivider(
                            key: AppKeys.librarySplitDivider,
                            onDragStart: () =>
                                setState(() => _listDragWidth = listWidth),
                            onDragUpdate: (dx) => setState(
                              () => _listDragWidth =
                                  (_listDragWidth ?? listWidth) + dx,
                            ),
                            onDragEnd: () {
                              final dragged = _listDragWidth;
                              setState(() => _listDragWidth = null);
                              if (dragged == null) return;
                              settings.setLibraryListWidth(
                                resolveListPaneWidth(
                                  availableWidth: constraints.maxWidth,
                                  defaultWidth: _listPaneWidth(context),
                                  dragWidth: dragged,
                                ),
                              );
                            },
                            onReset: () {
                              setState(() => _listDragWidth = null);
                              settings.setLibraryListWidth(null);
                            },
                          ),
                          Expanded(
                            key: AppKeys.detailPane,
                            child: SafeArea(
                              left: false,
                              right: false,
                              bottom: false,
                              child: selected == null
                                  ? StateView(
                                      key: AppKeys.detailPlaceholder,
                                      icon: Icons.touch_app_outlined,
                                      title: l10n.selectPackage,
                                    )
                                  : ReadableWidth(
                                      child: PackageDetailView(
                                        key: ValueKey<String>(selected.id),
                                        app: selected,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              );
            }

            return InitialLoadReporter(
              done: loadDone,
              child: PopScope(
              canPop: !detailOnly,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && detailOnly) back();
              },
              child: Scaffold(
                key: AppKeys.appsRoute,
                appBar: menu
                    ? null
                    : detailOnly
                    ? AppBar(
                        key: AppKeys.appDetailRoute,
                        leading: BackButton(onPressed: back),
                        title: Text(selected.name),
                      )
                    : _listAppBar(context, apps, busy: snap.connectionState != ConnectionState.done),
                body: SafeSystemInsets(
                  child: detailOnly
                      ? KeyedSubtree(
                          key: AppKeys.detailPane,
                          child: PackageDetailView(
                            key: ValueKey<String>(selected.id),
                            onBack: menu ? back : null,
                            showName: menu,
                            app: selected,
                          ),
                        )
                      : _pullToRefresh(context, listContent),
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  static double _listPaneWidth(BuildContext context) =>
      windowSizeClassOf(context).usesExtendedRail ? 420 : 360;

  PreferredSizeWidget _listAppBar(
    BuildContext context,
    List<AppSummary> apps, {
    bool busy = false,
  }) {
    final l10n = AppLocalizations.of(context);
    final shell = ShellScope.of(context);
    return AppBar(
      title: Text(l10n.navLibrary),
      titleTextStyle: topLevelTitleTextStyle(context),
      actions: shellAppBarActions(
        context,
        leading: <Widget>[
          IconButton(
            key: AppKeys.refreshUpdates,
            tooltip: l10n.checkForUpdates,
            icon: RefreshLogoIcon(busy: busy),
            onPressed: shell.reloadSnapshot,
          ),
        ],
      ),
    );
  }

  Widget _pullToRefresh(BuildContext context, Widget child) {
    final shell = ShellScope.read(context);
    return RefreshIndicator(
      onRefresh: () async {
        shell.reloadSnapshot();
        try {
          await shell.snapshot;
        } catch (_) {}
      },
      child: child,
    );
  }

  Widget _buildUnifiedList(
    BuildContext context, {
    required GetterSnapshot snapshot,
    Object? staleError,
    bool loadingSnapshot = false,
    required List<AppSummary> apps,
    required List<AppSummary> visible,
    required SegmentContext segments,
    required List<String> platforms,
    required UpdateEligibilityIndex eligibility,
    required bool split,
    required RuntimeTasksStore tasksStore,
    required ShellController shell,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final namesById = <String, String>{
      for (final app in apps) app.id: app.name,
    };

    final activeTaskPackageIds = <String>{
      for (final task in tasksStore.tasks)
        if (!isTaskFinished(task.status)) task.packageId,
    };
    final pendingUpdates = apps
        .where(
          (a) =>
              a.updateStatus == 'available' &&
              !activeTaskPackageIds.contains(a.id),
        )
        .toList(growable: false);

    final startupProblems = startupProblemDiagnostics(snapshot.diagnostics);
    final attentionApps = apps
        .where(
          (a) =>
              a.updateStatus != 'available' &&
              !isAppNotCheckedYet(a) &&
              (appProblemDiagnostics(a).isNotEmpty ||
                  a.updateStatus == 'no_candidates'),
        )
        .toList(growable: false);
    final attentionIds = <String>{for (final a in attentionApps) a.id};
    final notInstalledApps = apps
        .where(
          (a) =>
              a.updateStatus == 'not_installed' && !attentionIds.contains(a.id),
        )
        .toList(growable: false);
    final notInstalledIds = <String>{for (final a in notInstalledApps) a.id};

    final isFiltering =
        _query.trim().isNotEmpty ||
        _filter != LibraryFilter.all ||
        _platform != null;
    final trackedApps = isFiltering
        ? visible
        : visible
              .where(
                (a) =>
                    a.updateStatus != 'available' &&
                    !attentionIds.contains(a.id) &&
                    !notInstalledIds.contains(a.id),
              )
              .toList(growable: false);

    final header = KeyedSubtree(
      key: _libraryHeaderKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Top status bar: last checked time + Check for updates button
          Padding(
            key: AppKeys.libraryStatusBar,
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _formatLastChecked(shell.lastCheckedAt, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  key: AppKeys.libraryCheckUpdatesButton,
                  onPressed: _checkingUpdates
                      ? null
                      : () => _checkForUpdates(apps),
                  icon: _checkingUpdates
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync, size: 16),
                  label: Text(l10n.checkUpdates),
                ),
              ],
            ),
          ),
          if (apps.isNotEmpty) ...<Widget>[
            // Search bar + Sort menu
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      key: AppKeys.librarySearch,
                      controller: _search,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: l10n.searchPackages,
                        isDense: true,
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _search.clear();
                                  setState(() {});
                                },
                              ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<LibrarySort>(
                    tooltip: l10n.librarySortName,
                    icon: const Icon(Icons.sort),
                    initialValue: _sort,
                    onSelected: (value) => setState(() => _sort = value),
                    itemBuilder: (context) => <PopupMenuEntry<LibrarySort>>[
                      PopupMenuItem<LibrarySort>(
                        value: LibrarySort.name,
                        child: Text(l10n.librarySortName),
                      ),
                      PopupMenuItem<LibrarySort>(
                        value: LibrarySort.status,
                        child: Text(l10n.librarySortStatus),
                      ),
                      PopupMenuItem<LibrarySort>(
                        value: LibrarySort.source,
                        child: Text(l10n.librarySortSource),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Horizontal scrollable filter chips
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: HorizontalScrollStrip(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: <Widget>[
                      for (final f in LibraryFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            key: AppKeys.libraryFilter(f.name),
                            selected: _filter == f,
                            label: Text(_filterLabel(f, l10n)),
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        ),
                      for (final p in platforms)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            key: AppKeys.platformFilter(p),
                            selected: _platform == p,
                            label: Text(platformTagLabel(p, l10n)),
                            onSelected: (on) =>
                                setState(() => _platform = on ? p : null),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final content = <Widget>[
        if (_remediation case final rem?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SourceRemediationCard(
              remediation: rem,
              onSaveSecret: _saveRemediationSecret,
              onRetry: () => _checkForUpdates(apps),
            ),
          ),

        if (_getter case final GetterRpcClient rpc)
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 4, 0, 4),
            child: GroupedCard(
              children: <Widget>[
                ListTile(
                  key: AppKeys.librarySystemPackages,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(l10n.syspkgTitle),
                  subtitle: Text(
                    l10n.syspkgDescription,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push<void>(
                    HistoryPageRoute<void>(
                      builder: (_) => SystemPackagesPage(
                        client: SystemPackagesRpcClient(rpc),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

        // Section 1: 进行中 (In progress tasks + recent)
        InlineTasksSection(namesByPackageId: namesById),

        // Section 2: 可用更新 (Pending updates banner + Update All + per-app Update)
        if (!isFiltering && pendingUpdates.isNotEmpty)
          Column(
            key: AppKeys.libraryUpdatesSection,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Card(
                  color: scheme.secondaryContainer,
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.libraryUpdatesAvailableBanner(
                                  pendingUpdates.length,
                                ),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton(
                          key: AppKeys.updateAll,
                          onPressed: () =>
                              _startUpdates(pendingUpdates, eligibility),
                          child: Text(l10n.updateAll),
                        ),
                        IconButton(
                          key: AppKeys.libraryUpdatesToggle,
                          icon: Icon(
                            _updatesExpanded
                                ? Icons.expand_less
                                : Icons.expand_more,
                            color: scheme.onSecondaryContainer,
                          ),
                          onPressed: () => setState(
                            () => _updatesExpanded = !_updatesExpanded,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_updatesExpanded)
                for (final app in pendingUpdates)
                  _buildUpdateRow(
                    context,
                    app: app,
                    eligibility: eligibility,
                    split: split,
                    tasksStore: tasksStore,
                  ),
            ],
          ),

        if (staleError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: NoticeCard(
              key: const ValueKey<String>('web-stale-banner'),
              icon: Icons.cloud_off_outlined,
              title: l10n.webStaleDataTitle,
              body: l10n.webStaleDataBody(
                userFacingDetail(l10n, '$staleError'),
              ),
              onTap: shell.reloadSnapshot,
              tone: StatusTone.tertiary,
            ),
          ),

        if (snapshot.setup.needsPackageSetup &&
            _freshInstallSetupAvailable(context))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: NoticeCard(
              key: AppKeys.openFreshInstallSetup,
              icon: Icons.auto_awesome,
              title: l10n.setUpInstalledApps,
              body: l10n.setUpInstalledAppsBody,
              onTap: _openFreshInstallSetup,
              tone: StatusTone.tertiary,
            ),
          ),

        // Unused dependencies
        if (!isFiltering)
          UnusedDependenciesSection(
            onChanged: () => ShellScope.read(context).reloadSnapshot(),
          ),

        // Needs attention (permission required / check errors)
        if (!isFiltering && attentionApps.isNotEmpty) ...<Widget>[
          SectionHeader(
            l10n.sectionAttention,
            trailing: () {
              final allGrants = <PendingGrant>[
                for (final a in attentionApps)
                  if (permissionRequiredIdsOfApp(a) case final ids?)
                    ...pendingGrantsForPermissionIds(
                      ids,
                      sectionId: a.id,
                      sectionTitle: a.name,
                    ),
              ];
              if (allGrants.isEmpty) return null;
              return TextButton(
                key: AppKeys.authorizeAttention,
                onPressed: () => authorizeMissingPermissions(context, allGrants),
                child: Text(l10n.authorizeAttention),
              );
            }(),
          ),
          for (final app in attentionApps)
            _buildAttentionTile(
              context,
              app: app,
              split: split,
            ),
        ],

        // Not installed
        if (!isFiltering && notInstalledApps.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.statusNotInstalled),
          for (final app in notInstalledApps)
            _buildTrackedAppTile(
              context,
              app: app,
              split: split,
              tasksStore: tasksStore,
            ),
        ],

        if (apps.isNotEmpty && startupProblems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: NoticeCard(
              key: const ValueKey<String>('state.startup_diagnostics'),
              icon: Icons.warning_amber_rounded,
              title: l10n.startupDiagnostics,
              body: startupProblems
                  .map((d) => startupDiagnosticText(l10n, d))
                  .join('\n'),
              tone: StatusTone.tertiary,
            ),
          ),

        // Empty state when no apps are tracked
        if (apps.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
            child: StateView(
              icon: Icons.apps_outlined,
              title: l10n.libraryEmptyTitle,
              body: l10n.libraryEmptyBody,
              action: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => AppShell.openDiscover(context),
                    icon: const Icon(Icons.search),
                    label: Text(l10n.discoverAppsAction),
                  ),
                  if (_freshInstallSetupAvailable(context))
                    OutlinedButton.icon(
                      onPressed: _openFreshInstallSetup,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l10n.discoverScanInstalledApps),
                    ),
                  if (_legacyImportAvailable(context))
                    TextButton(
                      onPressed: _openMigration,
                      child: Text(l10n.importLegacy),
                    ),
                ],
              ),
            ),
          ),
        if (apps.isEmpty && startupProblems.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: NoticeCard(
              key: const ValueKey<String>('state.startup_diagnostics'),
              icon: Icons.warning_amber_rounded,
              title: l10n.startupDiagnostics,
              body: startupProblems
                  .map((d) => startupDiagnosticText(l10n, d))
                  .join('\n'),
              tone: StatusTone.tertiary,
            ),
          ),
        if (apps.isNotEmpty) ...<Widget>[
          if (_filter == LibraryFilter.magisk)
            _buildMagiskSection(
              context,
              tracked: visible,
              allApps: apps,
              split: split,
              tasksStore: tasksStore,
            )
          else
          // Section 3: 已是最新 (Up to date / tracked apps)
          Column(
            key: AppKeys.libraryUpToDateSection,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                child: InkWell(
                  key: AppKeys.libraryUpToDateToggle,
                  borderRadius: BorderRadius.circular(8),
                  onTap: () =>
                      setState(() => _upToDateExpanded = !_upToDateExpanded),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            isFiltering
                                ? l10n.libraryAllAppsHeader(trackedApps.length)
                                : l10n.libraryUpToDateHeader(
                                    trackedApps.length,
                                  ),
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Icon(
                          _upToDateExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_upToDateExpanded)
                if (trackedApps.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        l10n.libraryEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  for (final app in trackedApps)
                    _buildTrackedAppTile(
                      context,
                      app: app,
                      split: split,
                      tasksStore: tasksStore,
                    ),
            ],
          ),
        ],
    ];
    ListView list({required bool includeHeader}) => ListView(
      key: AppKeys.appsList,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 32),
      children: includeHeader ? <Widget>[header, ...content] : content,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final extraText =
            (MediaQuery.textScalerOf(context).scale(64) - 64).clamp(
              0.0,
              double.infinity,
            );
        final minimumPinnedHeight = (apps.isEmpty ? 160.0 : 320.0) + extraText;
        // Very short windows and open keyboards need the whole page to scroll.
        // The header still precedes every filtered section.
        if (constraints.maxHeight < minimumPinnedHeight) {
          return list(includeHeader: true);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            header,
            Expanded(child: list(includeHeader: false)),
          ],
        );
      },
    );
  }

  Widget _buildAttentionTile(
    BuildContext context, {
    required AppSummary app,
    required bool split,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final problems = appProblemDiagnostics(app);
    final firstDiag = problems.isNotEmpty ? problems.first : null;
    final missingPermissions = permissionRequiredIdsOfApp(app);
    final subtitle = missingPermissions != null
        ? permissionRequiredRowText(missingPermissions, l10n)
        : (firstDiag != null
              ? appDiagnosticText(
                  l10n,
                  code: firstDiag.code,
                  message: firstDiag.message,
                )
              : app.updateStatus == 'no_candidates'
              ? l10n.updateCheckNoCandidates
              : userFacingDetail(l10n, app.updateStatus));

    return ListTile(
      key: AppKeys.appRow(app.id),
      selected: split && _selectedId == app.id,
      leading: PackageAvatar(name: app.name, size: 40),
      title: Text(app.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
          ),
          if (missingPermissions != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AuthorizePermissionButton(
                key: AppKeys.authorizePermission(app.id),
                onPressed: () => authorizeMissingPermissions(
                  context,
                  pendingGrantsForPermissionIds(
                    missingPermissions,
                    sectionId: app.id,
                    sectionTitle: app.name,
                  ),
                ),
              ),
            ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openApp(context, app, split: split),
    );
  }

  Widget _buildUpdateRow(
    BuildContext context, {
    required AppSummary app,
    required UpdateEligibilityIndex eligibility,
    required bool split,
    required RuntimeTasksStore tasksStore,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final starting = _startingAppIds.contains(app.id);
    final versionLine = app.installedVersion != null && app.latestVersion != null
        ? '${app.installedVersion} → ${app.latestVersion}'
        : (app.latestVersion ?? app.installedVersion ?? '');
    final selected = split && _selectedId == app.id;

    return ListTile(
      key: AppKeys.appRow(app.id),
      selected: selected,
      leading: PlayStoreAvatarProgress(
        size: 40,
        phase: starting ? TaskVisualPhase.preparing : null,
        progress: null,
        child: PackageAvatar(name: app.name),
      ),
      title: Text(
        app.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: versionLine.isEmpty
          ? null
          : Text(
              versionLine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
      trailing: SelfInstallActionGuard(
        packageId: app.id,
        getter: _getter,
        builder: (context, selfDisabled, tooltip) => selfInstallTooltip(
          disabled: selfDisabled,
          tooltip: tooltip,
          child: FilledButton.tonal(
            onPressed: starting || selfDisabled
                ? null
                : () => _startUpdates(<AppSummary>[app], eligibility),
            child: starting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.update),
          ),
        ),
      ),
      onTap: () => _openApp(context, app, split: split),
    );
  }

  Widget _buildTrackedAppTile(
    BuildContext context, {
    required AppSummary app,
    required bool split,
    required RuntimeTasksStore tasksStore,
    RootModuleInventoryItem? installedModule,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = split && _selectedId == app.id;
    final task = tasksStore.tasks.where((t) => t.packageId == app.id).lastOrNull;
    final phase = task == null ? null : resolveTaskVisualPhase(task);
    final fraction = task == null
        ? null
        : normalizeTaskProgress(task.progress)?.fraction;
    // `hasFreeNetworkWarning` only says the app's source declares
    // allow_free_network. Mention the network permission on the row only
    // while that permission is still missing.
    final needsNetworkPermission =
        app.hasFreeNetworkWarning &&
        !AppServices.of(
          context,
        ).grants.isPermissionGranted(SourcePermissionIds.network);
    final subtitleParts = <String>[
      if (app.updateStatus == 'unknown')
        l10n.updateStatusUnknown
      else if (app.installedVersion != null)
        app.installedVersion!,
      if (app.pinVersion != null) l10n.filterPinned,
      if (needsNetworkPermission) l10n.networkAccessRequired,
      if (installedModule != null) ...<String>[
        l10n.magiskInstalledOnDevice,
        if (installedModule.versionName != null) installedModule.versionName!,
        installedModule.enabled ? l10n.magiskEnabled : l10n.magiskDisabled,
        if (installedModule.pendingReboot) l10n.magiskPendingReboot,
        if (installedModule.removeMarked) l10n.magiskRemoveMarked,
      ],
    ];

    return ListTile(
      key: AppKeys.appRow(app.id),
      selected: selected,
      leading: PlayStoreAvatarProgress(
        size: 40,
        phase: phase,
        progress: fraction,
        child: PackageAvatar(name: app.name),
      ),
      title: Text(
        app.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: subtitleParts.isEmpty
          ? null
          : Text(
              subtitleParts.join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
      trailing: app.pinVersion != null
          ? Icon(Icons.push_pin_outlined, size: 18, color: scheme.primary)
          : (needsNetworkPermission
                ? Tooltip(
                    message: l10n.networkAccessRequired,
                    child: Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: scheme.error,
                      semanticLabel: l10n.networkAccessRequired,
                    ),
                  )
                : null),
      onTap: () => _openApp(context, app, split: split),
    );
  }

  void _openApp(BuildContext context, AppSummary app, {required bool split}) {
    _selectPackageId(app.id);
  }
  Widget _buildMagiskSection(
    BuildContext context, {
    required List<AppSummary> tracked,
    required List<AppSummary> allApps,
    required bool split,
    required RuntimeTasksStore tasksStore,
  }) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<RootModulesInventory>(
      future: _loadRootModules(),
      builder: (context, snapshot) {
        final inventory = snapshot.data;
        final loading = snapshot.connectionState != ConnectionState.done;
        final installedById = <String, RootModuleInventoryItem>{
          if (inventory != null && inventory.available)
            for (final m in inventory.modules) m.moduleId: m,
        };
        final trackedModuleIds = <String>{
          for (final app in allApps)
            if (app.magiskModuleId != null) app.magiskModuleId!,
        };
        final q = _query.trim().toLowerCase();
        final untracked = <RootModuleInventoryItem>[
          for (final m in installedById.values)
            if (!trackedModuleIds.contains(m.moduleId) &&
                (q.isEmpty ||
                    m.moduleId.toLowerCase().contains(q) ||
                    m.displayName.toLowerCase().contains(q)))
              m,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionHeader(
              l10n.magiskTrackedHeader,
              trailing: IconButton(
                key: AppKeys.magiskRefresh,
                tooltip: l10n.magiskRefresh,
                icon: const Icon(Icons.refresh),
                onPressed: _refreshRootModules,
              ),
            ),
            if (tracked.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  l10n.magiskNoTracked,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (final app in tracked)
                _buildTrackedAppTile(
                  context,
                  app: app,
                  split: split,
                  tasksStore: tasksStore,
                  installedModule: app.magiskModuleId == null
                      ? null
                      : installedById[app.magiskModuleId!],
                ),
            SectionHeader(l10n.magiskInstalledHeader),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (inventory == null || !inventory.available)
              StateView(
                key: AppKeys.magiskUnavailable,
                icon: Icons.shield_outlined,
                title: l10n.magiskUnavailableTitle,
                body: <String>[
                  l10n.magiskUnavailableBody,
                  if (inventory?.error != null) inventory!.error!,
                ].join('\n'),
              )
            else if (inventory.modules.isEmpty)
              StateView(
                key: AppKeys.magiskInstalledEmpty,
                icon: Icons.extension_off_outlined,
                title: l10n.magiskInstalledEmpty,
              )
            else if (untracked.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(l10n.magiskAllInstalledTracked),
              )
            else
              for (final m in untracked) _InstalledModuleRow(module: m),
          ],
        );
      },
    );
  }

}

class _InstalledModuleRow extends StatelessWidget {
  const _InstalledModuleRow({required this.module});

  final RootModuleInventoryItem module;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final meta = <String>[
      module.moduleId,
      if (module.versionName != null) module.versionName!,
      if (module.author != null) module.author!,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        key: AppKeys.magiskModuleRow(module.moduleId),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: narrowWindow(context)
            ? null
            : CircleAvatar(
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  Icons.extension_outlined,
                  color: scheme.onSecondaryContainer,
                ),
              ),
        title: Text(module.displayName, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(meta),
            if (module.description != null) Text(module.description!),
            Text(l10n.magiskNotTracked),
            StatusBadge(
              label: module.removeMarked
                  ? l10n.magiskRemoveMarked
                  : module.enabled
                  ? l10n.magiskEnabled
                  : l10n.magiskDisabled,
              tone: module.enabled && !module.removeMarked
                  ? StatusTone.neutral
                  : StatusTone.tertiary,
            ),
          ],
        ),
        isThreeLine: module.description != null,
      ),
    );
  }
}
