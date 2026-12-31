import 'package:material_ui/material_ui.dart';

import '../features/discover/discover_page.dart';
import '../features/library/library_page.dart';
import '../features/settings/settings_page.dart';
import '../features/sources/sources_page.dart';
import '../l10n/gen/app_localizations.dart';
import '../linux/appimage_self_platform.dart';
import '../windows/windows_self_platform.dart';
import '../shared/split_pane.dart';
import '../shared/upgradeall_logo.dart';
import '../shared/window_size.dart';
import 'app_keys.dart';
import 'app_settings.dart';
import 'navigation_history.dart';
import 'services.dart';

/// Simplified adaptive top-level shell:
/// - Unified main `应用库` (Library) view merging Tasks + Updates + Library.
/// - Prominent Search / `发现应用` (Discover Apps) entry with `Icons.search`.
/// - `设置` (Settings) entry, and Sources (`源`) accessible from Discover's
///   top-right button.
///
/// * compact (<600dp): clean top AppBar actions (Search -> Discover, Settings)
///   with no redundant single-item bottom NavigationBar.
/// * medium / expanded (600–1199dp): collapsed NavigationRail with Search FAB,
///   unified Library destination, and Settings.
/// * large/extra-large (≥1200dp): draggable labelled sidebar with brand,
///   Search/Discover button, unified Library destination, Settings, and sign-out.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  static const ValueKey<String> webSignOutKey = ValueKey<String>(
    'web-signout-button',
  );

  static Future<void> openSettings(BuildContext context) {
    return Navigator.of(context).push<void>(
      HistoryPageRoute<void>(builder: (_) => const SettingsPage()),
    );
  }

  static Future<void> openDiscover(
    BuildContext context, {
    String initialQuery = '',
    String? initialCategory,
  }) {
    return Navigator.of(context).push<void>(
      HistoryPageRoute<void>(
        builder: (_) => DiscoverPage(
          initialQuery: initialQuery,
          initialCategory: initialCategory,
        ),
      ),
    );
  }

  static Future<void> openSources(BuildContext context) {
    return Navigator.of(context).push<void>(
      HistoryPageRoute<void>(builder: (_) => const SourcesPage()),
    );
  }

  /// Legacy alias: opens the unified Discover Apps page.
  static Future<void> openAddPackage(BuildContext context) =>
      openDiscover(context);

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  double? _sidebarDragWidth;
  bool? _sidebarDragCompact;

  VoidCallback? get onSignOut => widget.onSignOut;

  @override
  Widget build(BuildContext context) {
    final shell = ShellScope.of(context);
    final l10n = AppLocalizations.of(context);
    final size = windowSizeClassOf(context);
    final tasksStore = AppServices.of(context).tasks;
    final body = KeyedSubtree(
      key: ValueKey<ShellDestination>(shell.current),
      child: switch (shell.current) {
        ShellDestination.updates ||
        ShellDestination.library ||
        ShellDestination.tasks => const LibraryPage(),
        ShellDestination.sources => const SourcesPage(),
      },
    );
    const visibleKinds = <ShellDestination>[ShellDestination.library];
    const selected = 0;

    return AppImageSelfHost(
      child: WindowsSelfHost(
        child: ListenableBuilder(
        listenable: tasksStore,
        builder: (context, _) {
          final destinations = _destinations(l10n, tasksStore.activeCount);
          final menu = usesNavigationMenu(context);
          final short = MediaQuery.sizeOf(context).height < 520;
          final extended = size.usesExtendedRail;
          return Scaffold(
            bottomNavigationBar: !size.usesNavigationBar || !menu
                ? null
                : SafeArea(
                    top: false,
                    child: TextButton.icon(
                      key: AppKeys.shellNavigation,
                      onPressed: () => _openMenu(context, shell),
                      icon: const Icon(Icons.menu),
                      label: Text(
                        destinations[selected].label,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
            body: SafeArea(
              top: menu,
              left: false,
              right: false,
              bottom: false,
              child: Row(
                children: <Widget>[
                  ..._sideNavigation(
                    context,
                    size: size,
                    extended: extended,
                    short: short,
                    destinations: destinations,
                    selected: selected,
                    visibleKinds: visibleKinds,
                    shell: shell,
                    l10n: l10n,
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          );
        },
        ),
      ),
    );
  }

  final GlobalKey _sideNavKey = GlobalKey();

  double _renderedSideNavWidth(double fallback) {
    final box = _sideNavKey.currentContext?.findRenderObject();
    if (box is RenderBox && box.hasSize) return box.size.width;
    return fallback;
  }

  List<Widget> _sideNavigation(
    BuildContext context, {
    required WindowSizeClass size,
    required bool extended,
    required bool short,
    required List<_Destination> destinations,
    required int selected,
    required List<ShellDestination> visibleKinds,
    required ShellController shell,
    required AppLocalizations l10n,
  }) {
    if (size.usesNavigationBar) return const <Widget>[];
    final settings = AppSettingsScope.of(context);
    final preferred = settings.sidebarWidth;
    final layout = resolveSidebarLayout(
      windowWidth: MediaQuery.sizeOf(context).width,
      labelledByDefault: extended,
      preferredWidth: preferred,
      dragWidth: _sidebarDragWidth,
      dragCompact: _sidebarDragCompact,
    );
    final customized =
        preferred != null || _sidebarDragWidth != null || layout.compact;
    final Widget nav;
    if (layout.compact || extended || customized) {
      nav = _Sidebar(
        key: AppKeys.shellNavigation,
        width: layout.width,
        compact: layout.compact,
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (index) => shell.select(visibleKinds[index]),
        onSignOut: onSignOut,
      );
    } else {
      nav = NavigationRail(
        scrollable: true,
        leadingAtTop: !short,
        key: AppKeys.shellNavigation,
        selectedIndex: selected,
        labelType: NavigationRailLabelType.all,
        groupAlignment: -1,
        onDestinationSelected: (index) => shell.select(visibleKinds[index]),
        leading: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: FloatingActionButton(
            key: AppKeys.openDiscover,
            heroTag: 'rail-discover-fab',
            elevation: 0,
            tooltip: l10n.discoverAppsAction,
            onPressed: () => AppShell.openDiscover(context),
            child: const Icon(Icons.search),
          ),
        ),
        trailingAtBottom: !short,
        trailing: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              IconButton(
                key: AppKeys.openSettings,
                tooltip: l10n.settings,
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => AppShell.openSettings(context),
              ),
              if (onSignOut != null)
                IconButton(
                  key: AppShell.webSignOutKey,
                  tooltip: l10n.webSignOutAction,
                  icon: const Icon(Icons.logout_outlined),
                  onPressed: onSignOut,
                ),
            ],
          ),
        ),
        destinations: <NavigationRailDestination>[
          for (final d in destinations)
            NavigationRailDestination(
              icon: KeyedSubtree(key: d.key, child: d.icon),
              selectedIcon: KeyedSubtree(key: d.key, child: d.selectedIcon),
              label: Text(d.label),
            ),
        ],
      );
    }
    final sideNav = KeyedSubtree(key: _sideNavKey, child: nav);
    return <Widget>[
      sideNav,
      ResizableSplitDivider(
        key: AppKeys.sidebarSplitDivider,
        onDragStart: () {
          final start = _renderedSideNavWidth(layout.width);
          setState(() {
            _sidebarDragWidth = start;
            _sidebarDragCompact =
                layout.compact || !extended && preferred == null;
          });
        },
        onDragUpdate: (dx) {
          setState(() {
            final next = (_sidebarDragWidth ?? layout.width) + dx;
            _sidebarDragWidth = next;
            if (_sidebarDragCompact ?? false) {
              if (next >= SidebarMetrics.expandThreshold) {
                _sidebarDragCompact = false;
              }
            } else if (next < SidebarMetrics.collapseThreshold) {
              _sidebarDragCompact = true;
            }
          });
        },
        onDragEnd: () {
          final width = _sidebarDragWidth;
          final compact = _sidebarDragCompact;
          setState(() {
            _sidebarDragWidth = null;
            _sidebarDragCompact = null;
          });
          if (width == null || compact == null) return;
          settings.setSidebarWidth(
            compact
                ? SidebarMetrics.railWidth
                : width.clamp(
                    SidebarMetrics.expandedMin,
                    SidebarMetrics.expandedMax,
                  ),
          );
        },
        onReset: () {
          setState(() {
            _sidebarDragWidth = null;
            _sidebarDragCompact = null;
          });
          settings.setSidebarWidth(null);
        },
      ),
    ];
  }

  void _openMenu(BuildContext context, ShellController shell) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (dialogContext) => SafeArea(
        child: Dialog(
          insetPadding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  key: AppKeys.openApps,
                  leading: const Icon(Icons.apps),
                  title: Text(l10n.navLibrary),
                  selected: true,
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    shell.select(ShellDestination.library);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  key: AppKeys.openDiscover,
                  leading: const Icon(Icons.search),
                  title: Text(l10n.discoverAppsAction),
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    AppShell.openDiscover(context);
                  },
                ),
                ListTile(
                  key: AppKeys.openSettings,
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settings),
                  onTap: () {
                    Navigator.of(dialogContext).pop();
                    AppShell.openSettings(context);
                  },
                ),
                if (onSignOut case final signOut?)
                  ListTile(
                    key: AppShell.webSignOutKey,
                    leading: const Icon(Icons.logout_outlined),
                    title: Text(l10n.webSignOutAction),
                    onTap: () {
                      Navigator.of(dialogContext).pop();
                      signOut();
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-level app-bar actions on compact windows: Discover (search icon),
/// Settings, and optional Web sign-out. On medium+ windows the side rail/sidebar
/// already hosts these.
List<Widget> shellAppBarActions(
  BuildContext context, {
  List<Widget> leading = const <Widget>[],
  bool includeDiscover = true,
}) {
  final l10n = AppLocalizations.of(context);
  final compact = windowSizeClassOf(context).usesNavigationBar;
  final onSignOut = AppServices.maybeOf(context)?.onSignOut;
  return <Widget>[
    ...leading,
    if (compact && includeDiscover)
      IconButton(
        key: AppKeys.openDiscover,
        tooltip: l10n.discoverAppsAction,
        icon: const Icon(Icons.search),
        onPressed: () => AppShell.openDiscover(context),
      ),
    if (compact)
      IconButton(
        key: AppKeys.openSettings,
        tooltip: l10n.settings,
        icon: const Icon(Icons.settings_outlined),
        onPressed: () => AppShell.openSettings(context),
      ),
    if (compact && onSignOut != null)
      IconButton(
        key: AppShell.webSignOutKey,
        tooltip: l10n.webSignOutAction,
        icon: const Icon(Icons.logout_outlined),
        onPressed: onSignOut,
      ),
  ];
}

/// Legacy helper kept for compatibility; returns null because Discover now lives
/// in the top bar (compact) and sidebar/rail (medium+).
Widget? shellAddFab(BuildContext context, {required String heroTag}) => null;

Widget? shellFab(BuildContext context, {String? heroTag}) => null;

class _Destination {
  const _Destination({
    required this.key,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final Key key;
  final String label;
  final Widget icon;
  final Widget selectedIcon;
}

List<_Destination> _destinations(AppLocalizations l10n, int activeTasks) {
  Widget libraryIcon(IconData data) => activeTasks > 0
      ? Badge.count(count: activeTasks, child: Icon(data))
      : Icon(data);
  return <_Destination>[
    _Destination(
      key: AppKeys.openApps,
      label: l10n.navLibrary,
      icon: libraryIcon(Icons.apps_outlined),
      selectedIcon: libraryIcon(Icons.apps),
    ),
  ];
}

/// Labelled desktop sidebar (or collapsed icon-only rail).
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.onSignOut,
    this.width = SidebarMetrics.expandedDefault,
    this.compact = false,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onSignOut;
  final double width;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (compact) {
      return _compactRail(context, l10n, scheme);
    }
    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: width,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              primary: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                            child: Row(
                              children: <Widget>[
                                const UpgradeAllLogo(size: 32),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.appTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _NavigationRow(
                            key: AppKeys.openDiscover,
                            icon: const Icon(Icons.search),
                            label: l10n.discoverAppsAction,
                            prominent: true,
                            onTap: () => AppShell.openDiscover(context),
                          ),
                          const SizedBox(height: 16),
                          for (final (i, d) in destinations.indexed)
                            _NavigationRow(
                              key: d.key,
                              icon: i == selectedIndex
                                  ? d.selectedIcon
                                  : d.icon,
                              label: d.label,
                              selected: i == selectedIndex,
                              onTap: () => onSelected(i),
                            ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            _NavigationRow(
                              key: AppKeys.openSettings,
                              icon: const Icon(Icons.settings_outlined),
                              label: l10n.settings,
                              onTap: () => AppShell.openSettings(context),
                            ),
                            if (onSignOut case final signOut?)
                              _NavigationRow(
                                key: AppShell.webSignOutKey,
                                icon: const Icon(Icons.logout_outlined),
                                label: l10n.webSignOutAction,
                                onTap: signOut,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _compactRail(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: width,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              primary: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Padding(
                            padding: EdgeInsets.only(top: 4, bottom: 16),
                            child: UpgradeAllLogo(size: 32),
                          ),
                          Tooltip(
                            message: l10n.discoverAppsAction,
                            child: FloatingActionButton(
                              key: AppKeys.openDiscover,
                              heroTag: 'compact-sidebar-discover-fab',
                              elevation: 0,
                              onPressed: () => AppShell.openDiscover(context),
                              child: const Icon(Icons.search),
                            ),
                          ),
                          const SizedBox(height: 16),
                          for (final (i, d) in destinations.indexed)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Tooltip(
                                message: d.label,
                                child: IconButton(
                                  key: d.key,
                                  isSelected: i == selectedIndex,
                                  style: i == selectedIndex
                                      ? IconButton.styleFrom(
                                          backgroundColor:
                                              scheme.secondaryContainer,
                                          foregroundColor:
                                              scheme.onSecondaryContainer,
                                        )
                                      : null,
                                  icon: i == selectedIndex
                                      ? d.selectedIcon
                                      : d.icon,
                                  onPressed: () => onSelected(i),
                                ),
                              ),
                            ),
                        ],
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          IconButton(
                            key: AppKeys.openSettings,
                            tooltip: l10n.settings,
                            icon: const Icon(Icons.settings_outlined),
                            onPressed: () => AppShell.openSettings(context),
                          ),
                          if (onSignOut case final signOut?)
                            IconButton(
                              key: AppShell.webSignOutKey,
                              tooltip: l10n.webSignOutAction,
                              icon: const Icon(Icons.logout_outlined),
                              onPressed: signOut,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationRow extends StatelessWidget {
  const _NavigationRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.prominent = false,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final Color? fill = prominent
        ? scheme.primaryContainer
        : selected
        ? scheme.secondaryContainer
        : null;
    final Color foreground = prominent
        ? scheme.onPrimaryContainer
        : selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    final radius = BorderRadius.circular(prominent ? 16 : 28);
    return Padding(
      padding: EdgeInsets.only(bottom: prominent ? 0 : 4),
      child: Material(
        color: fill ?? Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: SizedBox(
            height: prominent ? 56 : 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: <Widget>[
                  IconTheme(
                    data: IconThemeData(color: foreground, size: 24),
                    child: icon,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                        fontWeight: selected || prominent
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),    );
  }
}
