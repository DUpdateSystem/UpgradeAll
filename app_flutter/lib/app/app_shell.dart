import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../features/add_package/add_package_page.dart';
import '../features/discover/discover_page.dart';
import '../features/library/library_page.dart';
import '../features/settings/settings_page.dart';
import '../features/sources/sources_page.dart';
import '../features/tasks/tasks_page.dart';
import '../features/updates/updates_page.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/upgradeall_logo.dart';
import '../shared/window_size.dart';
import 'app_keys.dart';
import 'services.dart';

/// Adaptive top-level scaffold (4 destinations: Updates / Library / Tasks /
/// Sources — owner decision: keep Tasks as a primary destination).
///
/// * narrow or short compact: scrollable destination and action menu.
/// * other compact (<600dp): NavigationBar + per-page FAB and settings.
/// * medium (600–839dp): collapsed NavigationRail with FAB and settings.
/// * expanded (840–1199dp): collapsed rail; list–detail panes inside pages.
/// * large/extra-large (≥1200dp): labelled sidebar whose brand, Add app,
///   destinations, settings and sign-out rows share one left edge.
class AppShell extends StatelessWidget {
  const AppShell({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  static const ValueKey<String> webSignOutKey = ValueKey<String>(
    'web-signout-button',
  );

  static void openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
  }

  static void openAddPackage(BuildContext context) {
    if (!AppServices.of(context).getter.supportsInstalledAutogen) {
      openDiscoverPage(context);
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const AddPackagePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shell = ShellScope.of(context);
    final l10n = AppLocalizations.of(context);
    final size = windowSizeClassOf(context);
    final tasksStore = AppServices.of(context).tasks;
    final body = KeyedSubtree(
      key: ValueKey<ShellDestination>(shell.current),
      child: switch (shell.current) {
        ShellDestination.updates => const UpdatesPage(),
        ShellDestination.library => const LibraryPage(),
        ShellDestination.tasks => const TasksPage(),
        ShellDestination.sources => const SourcesPage(),
      },
    );
    final visibleKinds = kIsWeb
        ? const <ShellDestination>[
            ShellDestination.updates,
            ShellDestination.library,
            ShellDestination.sources,
          ]
        : ShellDestination.values;
    final rawSelected = visibleKinds.indexOf(shell.current);
    final selected = rawSelected < 0 ? 0 : rawSelected;

    return ListenableBuilder(
      listenable: tasksStore,
      builder: (context, _) {
        final destinations = _destinations(
          l10n,
          tasksStore.activeCount,
          visibleKinds,
        );
        final menu = usesNavigationMenu(context);
        final short = MediaQuery.sizeOf(context).height < 520;
        final extended = size.usesExtendedRail;
        return Scaffold(
          bottomNavigationBar: !size.usesNavigationBar
              ? null
              : menu
              ? SafeArea(
                  // The menu button is not a NavigationBar, so it does not
                  // inset itself; keep it above the system navigation bar.
                  top: false,
                  child: TextButton.icon(
                    key: AppKeys.shellNavigation,
                    onPressed: () =>
                        _openMenu(context, destinations, visibleKinds, shell),
                    icon: const Icon(Icons.menu),
                    label: Text(
                      destinations[selected].label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
              : NavigationBar(
                  key: AppKeys.shellNavigation,
                  selectedIndex: selected,
                  onDestinationSelected: (index) =>
                      shell.select(visibleKinds[index]),
                  destinations: <Widget>[
                    for (final d in destinations)
                      NavigationDestination(
                        key: d.key,
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: d.label,
                        tooltip: '',
                      ),
                  ],
                ),
          // The top inset is left to the pages so their app bars paint behind
          // the status bar. In menu mode Library, Tasks and Sources have no
          // app bar, so the shell keeps their content below the status bar.
          // Side and bottom insets are left to the rail and the pages, so
          // their surfaces paint behind side navigation bars and cutouts.
          body: SafeArea(
            top: menu && shell.current != ShellDestination.updates,
            left: false,
            right: false,
            bottom: false,
            child: Row(
              children: <Widget>[
                if (extended)
                  _Sidebar(
                    key: AppKeys.shellNavigation,
                    destinations: destinations,
                    selectedIndex: selected,
                    onSelected: (index) => shell.select(visibleKinds[index]),
                    onSignOut: onSignOut,
                  )
                else if (!size.usesNavigationBar)
                  NavigationRail(
                    scrollable: true,
                    leadingAtTop: !short,
                    key: AppKeys.shellNavigation,
                    selectedIndex: selected,
                    labelType: NavigationRailLabelType.all,
                    groupAlignment: -1,
                    onDestinationSelected: (index) =>
                        shell.select(visibleKinds[index]),
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: FloatingActionButton(
                        key: AppKeys.openAddPackage,
                        heroTag: 'rail-fab',
                        elevation: 0,
                        tooltip: l10n.addPackage,
                        onPressed: () => openAddPackage(context),
                        child: const Icon(Icons.add),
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
                            onPressed: () => openSettings(context),
                          ),
                          if (onSignOut != null)
                            IconButton(
                              key: webSignOutKey,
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
                          selectedIcon: KeyedSubtree(
                            key: d.key,
                            child: d.selectedIcon,
                          ),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openMenu(
    BuildContext context,
    List<_Destination> destinations,
    List<ShellDestination> visibleKinds,
    ShellController shell,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      // Let the dialog surface reach behind the transparent system bars;
      // its content is inset instead.
      useSafeArea: false,
      builder: (dialog) => Dialog.fullscreen(
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final (i, d) in destinations.indexed)
                  _NavigationRow(
                    key: d.key,
                    icon: visibleKinds[i] == shell.current
                        ? d.selectedIcon
                        : d.icon,
                    label: d.label,
                    selected: visibleKinds[i] == shell.current,
                    onTap: () {
                      Navigator.pop(dialog);
                      shell.select(visibleKinds[i]);
                    },
                  ),
                const Divider(height: 9),
                _NavigationRow(
                  key: AppKeys.openAddPackage,
                  icon: const Icon(Icons.add),
                  label: l10n.addPackage,
                  onTap: () {
                    Navigator.pop(dialog);
                    openAddPackage(context);
                  },
                ),
                _NavigationRow(
                  key: AppKeys.openSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: l10n.settings,
                  onTap: () {
                    Navigator.pop(dialog);
                    openSettings(context);
                  },
                ),
                if (onSignOut case final signOut?)
                  _NavigationRow(
                    key: webSignOutKey,
                    icon: const Icon(Icons.logout_outlined),
                    label: l10n.webSignOutAction,
                    onTap: () {
                      Navigator.pop(dialog);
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

  List<_Destination> _destinations(
    AppLocalizations l10n,
    int activeTasks,
    List<ShellDestination> visibleKinds,
  ) {
    Widget badged(IconData icon) => activeTasks > 0
        ? Badge.count(count: activeTasks, child: Icon(icon))
        : Icon(icon);
    return <_Destination>[
      for (final kind in visibleKinds)
        switch (kind) {
          ShellDestination.updates => _Destination(
            key: AppKeys.openUpdates,
            icon: const Icon(Icons.update_outlined),
            selectedIcon: const Icon(Icons.update),
            label: l10n.navUpdates,
          ),
          ShellDestination.library => _Destination(
            key: AppKeys.openApps,
            icon: const Icon(Icons.apps_outlined),
            selectedIcon: const Icon(Icons.apps),
            label: l10n.navLibrary,
          ),
          ShellDestination.tasks => _Destination(
            key: AppKeys.openDownloads,
            icon: badged(Icons.download_outlined),
            selectedIcon: badged(Icons.download),
            label: l10n.navTasks,
          ),
          ShellDestination.sources => _Destination(
            key: AppKeys.openRepositories,
            icon: const Icon(Icons.hub_outlined),
            selectedIcon: const Icon(Icons.hub),
            label: l10n.navSources,
          ),
        },
    ];
  }
}

class _Destination {
  const _Destination({
    required this.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final Key key;
  final Widget icon;
  final Widget selectedIcon;
  final String label;
}

/// Labelled navigation for large windows: brand, primary action and
/// destinations at the top, app-level actions at the bottom.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.onSignOut,
  });

  final List<_Destination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback? onSignOut;

  static const double _width = 248;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: _width,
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
                            key: AppKeys.openAddPackage,
                            icon: const Icon(Icons.add),
                            label: l10n.addPackage,
                            prominent: true,
                            onTap: () => AppShell.openAddPackage(context),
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
}

/// One icon + label row, shared by the sidebar and the compact menu so every
/// entry has the same height, left edge and highlight shape.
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

  /// Filled primary action (Add app).
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = prominent
        ? scheme.onPrimaryContainer
        : selected
        ? scheme.onSecondaryContainer
        : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: prominent
            ? scheme.primaryContainer
            : selected
            ? scheme.secondaryContainer
            : Colors.transparent,
        borderRadius: BorderRadius.circular(prominent ? 16 : 24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: <Widget>[
                  IconTheme.merge(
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
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Common top app bar actions for shell pages: settings only on compact
/// (rail hosts it otherwise).
List<Widget> shellAppBarActions(BuildContext context, {List<Widget>? leading}) {
  final compact = usesShellFab(context);
  return <Widget>[
    ...?leading,
    if (compact)
      IconButton(
        key: AppKeys.openSettings,
        tooltip: AppLocalizations.of(context).settings,
        icon: const Icon(Icons.settings_outlined),
        onPressed: () => AppShell.openSettings(context),
      ),
    const SizedBox(width: 4),
  ];
}

/// FAB for compact layouts (the rail hosts it otherwise).
Widget? shellFab(BuildContext context) {
  if (!usesShellFab(context)) return null;
  final l10n = AppLocalizations.of(context);
  return FloatingActionButton.extended(
    key: AppKeys.openAddPackage,
    onPressed: () => AppShell.openAddPackage(context),
    icon: const Icon(Icons.add),
    label: Text(l10n.addPackage),
  );
}
