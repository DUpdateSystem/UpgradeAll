import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/host_bridge_client.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../app/app_settings.dart';
import '../../shared/horizontal_chip_bar.dart';
import '../../shared/split_pane.dart';
import '../../shared/package_display.dart';
import '../../shared/package_platform.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../dependencies/unused_dependencies_section.dart';
import '../package_detail/package_detail_page.dart';

enum LibraryFilter { all, updates, pinned, network, notInstalled, magisk }

/// Every tracked package, searchable and filterable, segmented by device.
/// List–detail on wide windows (M3 canonical layout).
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  final _search = TextEditingController();
  String get _query => _search.text;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  LibraryFilter _filter = LibraryFilter.all;
  String? _platform;
  String? _selectedId;

  /// Live list pane width while the split divider is being dragged.
  double? _listDragWidth;
  Future<RootModulesInventory>? _rootModules;

  @override
  void initState() {
    super.initState();
    _selectedId = ShellScope.read(context).focusPackageId;
  }

  Future<RootModulesInventory> _loadRootModules() =>
      _rootModules ??= listRootModules(AppServices.of(context).hostBridge);

  void _refreshRootModules() {
    setState(() => _rootModules = null);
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

  String _filterLabel(LibraryFilter f, AppLocalizations l10n) => switch (f) {
    LibraryFilter.all => l10n.filterAll,
    LibraryFilter.updates => l10n.filterUpdates,
    LibraryFilter.pinned => l10n.filterPinned,
    LibraryFilter.network => l10n.filterNetwork,
    LibraryFilter.notInstalled => l10n.filterNotInstalled,
    LibraryFilter.magisk => l10n.filterMagisk,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = ShellScope.of(context);
    final split = windowSizeClassOf(context).usesSplitPane;
    final cached = shell.cachedSnapshot;
    return FutureBuilder<(GetterSnapshot, SegmentContext)>(
      initialData: cached != null ? (cached, const SegmentContext()) : null,
      future: () async {
        final snapshot = await shell.snapshot;
        return (snapshot, await shell.segmentContext);
      }(),
      builder: (context, snapshot) {
        if (!snapshot.hasData &&
            snapshot.connectionState != ConnectionState.done) {
          return _stateScaffold(context, const StateView.loading());
        }
        if (snapshot.hasError) {
          return _stateScaffold(
            context,
            StateView(
              icon: Icons.cloud_off,
              title: l10n.getterUnavailable,
              body: userFacingDetail(l10n, '${snapshot.error}'),
              action: FilledButton.tonal(
                onPressed: shell.reloadSnapshot,
                child: Text(l10n.retry),
              ),
            ),
          );
        }
        final apps = snapshot.data?.$1.apps ?? const <AppSummary>[];
        final segments = snapshot.data?.$2 ?? const SegmentContext();
        final visible = apps.where((a) => _matches(a, segments)).toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
        final platforms =
            <String>{for (final a in apps) ...segments.platformsOf(a)}.toList()
              ..sort((a, b) {
                final o = platformTagOrder(a).compareTo(platformTagOrder(b));
                return o != 0 ? o : a.compareTo(b);
              });
        AppSummary? selected;
        for (final app in apps) {
          if (app.id == _selectedId) selected = app;
        }
        final detailOnly = !split && selected != null;
        final menu = usesNavigationMenu(context);
        void back() => setState(() => _selectedId = null);
        return PopScope(
          canPop: !detailOnly,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && detailOnly) back();
          },
          child: split
              ? Scaffold(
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
                              // A nested scaffold keeps the title bar on the list
                              // pane and its scrolled-under tint independent of
                              // the detail pane.
                              child: Scaffold(
                                appBar: _listAppBar(context),
                                body: _pullToRefresh(
                                  context,
                                  _buildList(
                                    context,
                                    visible,
                                    segments,
                                    platforms,
                                    split,
                                    apps,
                                  ),
                                ),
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
                )
              : Scaffold(
                  key: AppKeys.appsRoute,
                  appBar: menu
                      ? null
                      : detailOnly
                      ? AppBar(
                          key: AppKeys.appDetailRoute,
                          leading: BackButton(onPressed: back),
                          title: Text(selected.name),
                        )
                      : _listAppBar(context),
                  floatingActionButton: detailOnly ? null : shellFab(context),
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
                        : _pullToRefresh(
                            context,
                            _buildList(
                              context,
                              visible,
                              segments,
                              platforms,
                              split,
                              apps,
                            ),
                          ),
                  ),
                ),
        );
      },
    );
  }

  static double _listPaneWidth(BuildContext context) =>
      windowSizeClassOf(context).usesExtendedRail ? 400 : 360;

  PreferredSizeWidget _listAppBar(BuildContext context) => AppBar(
    title: Text(AppLocalizations.of(context).navLibrary),
    titleTextStyle: topLevelTitleTextStyle(context),
    actions: shellAppBarActions(context),
  );

  /// Loading and error states keep the page title and its actions.
  /// Pull down to reload the tracked apps from getter (for example after a
  /// backup restore), instead of only re-showing the in-memory snapshot.
  Widget _pullToRefresh(BuildContext context, Widget child) {
    final shell = ShellScope.read(context);
    return RefreshIndicator(
      onRefresh: () async {
        shell.reloadSnapshot();
        try {
          await shell.snapshot;
        } catch (_) {
          // The page shows the load error itself.
        }
      },
      child: child,
    );
  }

  Widget _stateScaffold(BuildContext context, Widget body) => Scaffold(
    key: AppKeys.appsRoute,
    appBar: usesNavigationMenu(context) ? null : _listAppBar(context),
    body: SafeSystemInsets(child: body),
  );

  Widget _buildList(
    BuildContext context,
    List<AppSummary> visible,
    SegmentContext segments,
    List<String> platforms,
    bool split,
    List<AppSummary> allApps,
  ) {
    final l10n = AppLocalizations.of(context);
    final deviceSegments = groupByDevice(visible, segments);
    final children = <Widget>[];
    for (final segment in deviceSegments) {
      if (segments.hasRemoteHosts) {
        children.add(DeviceDivider(device: segment.device));
      }
      for (final app in segment.items) {
        children.add(
          _LibraryRow(
            app: app,
            platforms: segments.platformsOf(app),
            selected: split && app.id == _selectedId,
            onTap: () => setState(() => _selectedId = app.id),
          ),
        );
      }
    }
    final headers = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: SearchBar(
          key: AppKeys.librarySearch,
          hintText: l10n.searchPackages,
          leading: const Icon(Icons.search),
          elevation: const WidgetStatePropertyAll<double>(0),
          controller: _search,
          onChanged: (_) => setState(() {}),
        ),
      ),
      HorizontalScrollStrip.row(
        height: 48,
        scrollKey: const PageStorageKey('library-filters'),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: <Widget>[
          for (final f in LibraryFilter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                key: AppKeys.libraryFilter(f.name),
                label: Text(_filterLabel(f, l10n)),
                selected: _filter == f,
                showCheckmark: false,
                onSelected: (_) => setState(() => _filter = f),
              ),
            ),
          if (platforms.length > 1) ...<Widget>[
            const VerticalDivider(indent: 10, endIndent: 10),
            const SizedBox(width: 8),
            for (final tag in platforms)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  key: AppKeys.platformFilter(tag),
                  avatar: const Icon(Icons.devices_other, size: 18),
                  label: Text(platformTagLabel(tag, l10n)),
                  selected: _platform == tag,
                  showCheckmark: false,
                  onSelected: (selected) =>
                      setState(() => _platform = selected ? tag : null),
                ),
              ),
          ],
        ],
      ),
    ];
    final inline =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        420;
    final prefix = inline ? headers : const <Widget>[];
    final list = _filter == LibraryFilter.magisk
        ? _buildMagiskList(context, visible, segments, allApps, split, prefix)
        : ListView(
            key: AppKeys.appsList,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(bottom: listBottomPaddingForFab(context)),
            children: [
              ...prefix,
              if (_filter == LibraryFilter.all && _query.trim().isEmpty)
                UnusedDependenciesSection(
                  onChanged: () => ShellScope.read(context).reloadSnapshot(),
                ),
              if (visible.isEmpty)
                StateView(
                  key: AppKeys.libraryEmpty,
                  icon: Icons.search_off,
                  title: l10n.libraryEmpty,
                  body: l10n.libraryEmptyBody,
                )
              else
                ...children,
            ],
          );
    return Column(
      children: [
        if (!inline) ...headers,
        Expanded(key: const PageStorageKey('library-list'), child: list),
      ],
    );
  }

  /// Magisk filter: tracked Magisk packages plus the installed module
  /// inventory from the root host bridge, matched by module id.
  Widget _buildMagiskList(
    BuildContext context,
    List<AppSummary> tracked,
    SegmentContext segments,
    List<AppSummary> allApps,
    bool split,
    List<Widget> prefix,
  ) {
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
        final children = <Widget>[
          ...prefix,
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
              _LibraryRow(
                app: app,
                platforms: segments.platformsOf(app),
                installedModule: app.magiskModuleId == null
                    ? null
                    : installedById[app.magiskModuleId!],
                selected: split && app.id == _selectedId,
                onTap: () => setState(() => _selectedId = app.id),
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
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(l10n.magiskAllInstalledTracked),
            )
          else
            for (final module in untracked) _InstalledModuleRow(module: module),
        ];
        return ListView(
          key: AppKeys.appsList,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(bottom: listBottomPaddingForFab(context)),
          children: children,
        );
      },
    );
  }
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({
    required this.app,
    required this.platforms,
    required this.selected,
    required this.onTap,
    this.installedModule,
  });

  final AppSummary app;
  final List<String> platforms;

  /// Matching installed Magisk module, when the root inventory reported it.
  final RootModuleInventoryItem? installedModule;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final narrow = narrowWindow(context);
    final Widget? trailing = app.updateStatus == 'available'
        ? StatusBadge(label: l10n.statusAvailable, tone: StatusTone.primary)
        : app.pinVersion != null
        ? StatusBadge(
            icon: Icons.push_pin_outlined,
            label: app.pinVersion!,
            tone: StatusTone.tertiary,
          )
        : app.hasFreeNetworkWarning
        ? StatusBadge(
            icon: Icons.public,
            label: l10n.filterNetwork,
            tone: StatusTone.tertiary,
          )
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ListTile(
        key: AppKeys.appRow(app.id),
        selected: selected,
        selectedTileColor: Theme.of(context).colorScheme.secondaryContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: narrow
            ? const EdgeInsets.symmetric(horizontal: 4)
            : null,
        leading: narrow ? null : PackageAvatar(name: app.name),
        title: Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(app.name, overflow: TextOverflow.ellipsis),
            PlatformTag(
              key: AppKeys.platformTag(app.id),
              label: platformLabels(platforms, l10n),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(appSummaryLine(app, l10n)),
            if (installedModule != null)
              Text(_moduleStateLine(installedModule!, l10n)),
            if (narrow) ?trailing,
          ],
        ),
        trailing: narrow ? null : trailing,
        onTap: onTap,
      ),
    );
  }
}

String _moduleStateLine(RootModuleInventoryItem m, AppLocalizations l10n) {
  return <String>[
    l10n.magiskInstalledOnDevice,
    if (m.versionName != null) m.versionName!,
    m.enabled ? l10n.magiskEnabled : l10n.magiskDisabled,
    if (m.pendingReboot) l10n.magiskPendingReboot,
    if (m.removeMarked) l10n.magiskRemoveMarked,
  ].join(' · ');
}

/// Installed Magisk module that no tracked getter package matches.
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
