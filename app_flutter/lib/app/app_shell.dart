import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../features/add_package/add_package_page.dart';
import '../features/library/library_page.dart';
import '../features/settings/settings_page.dart';
import '../features/sources/sources_page.dart';
import '../features/tasks/tasks_page.dart';
import '../features/updates/updates_page.dart';
import '../l10n/gen/app_localizations.dart';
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
/// * large/extra-large (≥1200dp): expanded NavigationRail.
class AppShell extends StatelessWidget {
  const AppShell({super.key, this.onSignOut});

  final VoidCallback? onSignOut;

  static void openSettings(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const SettingsPage()));
  }

  static void openAddPackage(BuildContext context) {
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
                if (!size.usesNavigationBar)
                  NavigationRail(
                    scrollable: true,
                    leadingAtTop: !short,
                    key: AppKeys.shellNavigation,
                    extended: extended,
                    minExtendedWidth: 220,
                    selectedIndex: selected,
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    groupAlignment: -0.85,
                    onDestinationSelected: (index) =>
                        shell.select(visibleKinds[index]),
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 16),
                      child: extended
                          ? FloatingActionButton.extended(
                              key: AppKeys.openAddPackage,
                              heroTag: 'rail-fab',
                              elevation: 0,
                              onPressed: () => openAddPackage(context),
                              icon: const Icon(Icons.add),
                              label: Text(l10n.addPackage),
                            )
                          : FloatingActionButton(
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
                      padding: const EdgeInsets.only(bottom: 16),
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
                              key: const ValueKey<String>('web-signout-button'),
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
              children: [
                for (final (i, d) in destinations.indexed)
                  TextButton.icon(
                    key: d.key,
                    icon: i == shell.current.index ? d.selectedIcon : d.icon,
                    label: Text(d.label),
                    onPressed: () {
                      Navigator.pop(dialog);
                      shell.select(ShellDestination.values[i]);
                    },
                  ),
                TextButton.icon(
                  key: AppKeys.openAddPackage,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addPackage),
                  onPressed: () {
                    Navigator.pop(dialog);
                    openAddPackage(context);
                  },
                ),
                TextButton.icon(
                  key: AppKeys.openSettings,
                  icon: const Icon(Icons.settings_outlined),
                  label: Text(l10n.settings),
                  onPressed: () {
                    Navigator.pop(dialog);
                    openSettings(context);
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
