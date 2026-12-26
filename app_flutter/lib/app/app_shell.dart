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
/// * compact (<600dp): NavigationBar + per-page FAB, settings in top app bar.
/// * medium (600–839dp): collapsed NavigationRail with FAB and settings.
/// * expanded (840–1199dp): collapsed rail; list–detail panes inside pages.
/// * large/extra-large (≥1200dp): expanded NavigationRail.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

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
    final selected = ShellDestination.values.indexOf(shell.current);

    return ListenableBuilder(
      listenable: tasksStore,
      builder: (context, _) {
        final destinations = _destinations(l10n, tasksStore.activeCount);
        if (size == WindowSizeClass.compact) {
          return Scaffold(
            body: body,
            bottomNavigationBar: NavigationBar(
              key: AppKeys.shellNavigation,
              selectedIndex: selected,
              onDestinationSelected: (index) =>
                  shell.select(ShellDestination.values[index]),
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
          );
        }

        final extended = size.usesExtendedRail;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: <Widget>[
                NavigationRail(
                  key: AppKeys.shellNavigation,
                  extended: extended,
                  minExtendedWidth: 220,
                  selectedIndex: selected,
                  labelType: extended
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  groupAlignment: -0.85,
                  onDestinationSelected: (index) =>
                      shell.select(ShellDestination.values[index]),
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
                  trailingAtBottom: true,
                  trailing: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IconButton(
                      key: AppKeys.openSettings,
                      tooltip: l10n.settings,
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => openSettings(context),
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

  List<_Destination> _destinations(AppLocalizations l10n, int activeTasks) {
    Widget badged(IconData icon) => activeTasks > 0
        ? Badge.count(count: activeTasks, child: Icon(icon))
        : Icon(icon);
    return <_Destination>[
      _Destination(
        key: AppKeys.openUpdates,
        icon: const Icon(Icons.update_outlined),
        selectedIcon: const Icon(Icons.update),
        label: l10n.navUpdates,
      ),
      _Destination(
        key: AppKeys.openApps,
        icon: const Icon(Icons.apps_outlined),
        selectedIcon: const Icon(Icons.apps),
        label: l10n.navLibrary,
      ),
      _Destination(
        key: AppKeys.openDownloads,
        icon: badged(Icons.download_outlined),
        selectedIcon: badged(Icons.download),
        label: l10n.navTasks,
      ),
      _Destination(
        key: AppKeys.openRepositories,
        icon: const Icon(Icons.hub_outlined),
        selectedIcon: const Icon(Icons.hub),
        label: l10n.navSources,
      ),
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
  final compact = windowSizeClassOf(context) == WindowSizeClass.compact;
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
  if (windowSizeClassOf(context) != WindowSizeClass.compact) return null;
  final l10n = AppLocalizations.of(context);
  return FloatingActionButton.extended(
    key: AppKeys.openAddPackage,
    onPressed: () => AppShell.openAddPackage(context),
    icon: const Icon(Icons.add),
    label: Text(l10n.addPackage),
  );
}
