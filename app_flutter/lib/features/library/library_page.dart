import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/package_platform.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../package_detail/package_detail_page.dart';

enum LibraryFilter { all, updates, pinned, network, notInstalled }

/// Every tracked package, searchable and filterable, segmented by device.
/// List–detail on wide windows (M3 canonical layout).
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _query = '';
  LibraryFilter _filter = LibraryFilter.all;
  String? _platform;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = ShellScope.read(context).focusPackageId;
  }

  bool _matches(AppSummary app, SegmentContext segments) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !app.name.toLowerCase().contains(q) &&
        !app.id.toLowerCase().contains(q)) {
      return false;
    }
    if (_platform != null && segments.platformOf(app) != _platform) {
      return false;
    }
    return switch (_filter) {
      LibraryFilter.all => true,
      LibraryFilter.updates => app.updateStatus == 'available',
      LibraryFilter.pinned => app.pinVersion != null,
      LibraryFilter.network => app.hasFreeNetworkWarning,
      LibraryFilter.notInstalled => app.updateStatus == 'not_installed',
    };
  }

  String _filterLabel(LibraryFilter f, AppLocalizations l10n) => switch (f) {
    LibraryFilter.all => l10n.filterAll,
    LibraryFilter.updates => l10n.filterUpdates,
    LibraryFilter.pinned => l10n.filterPinned,
    LibraryFilter.network => l10n.filterNetwork,
    LibraryFilter.notInstalled => l10n.filterNotInstalled,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shell = ShellScope.of(context);
    final split = windowSizeClassOf(context).usesSplitPane;
    return Scaffold(
      key: AppKeys.appsRoute,
      appBar: AppBar(
        title: Text(l10n.navLibrary),
        actions: shellAppBarActions(context),
      ),
      floatingActionButton: shellFab(context),
      body: FutureBuilder<(GetterSnapshot, SegmentContext)>(
        future: () async {
          final snapshot = await shell.snapshot;
          return (snapshot, await shell.segmentContext);
        }(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const StateView.loading();
          }
          if (snapshot.hasError) {
            return StateView(
              icon: Icons.cloud_off,
              title: l10n.getterUnavailable,
              body: '${snapshot.error}',
              action: FilledButton.tonal(
                onPressed: shell.reloadSnapshot,
                child: Text(l10n.retry),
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
              <String>{for (final a in apps) segments.platformOf(a)}.toList()
                ..sort((a, b) {
                  final o = platformTagOrder(a).compareTo(platformTagOrder(b));
                  return o != 0 ? o : a.compareTo(b);
                });
          final list = _buildList(context, visible, segments, platforms, split);
          if (!split) return list;
          AppSummary? selected;
          for (final app in apps) {
            if (app.id == _selectedId) selected = app;
          }
          return Row(
            children: <Widget>[
              SizedBox(width: 400, child: list),
              const VerticalDivider(width: 1),
              Expanded(
                child: KeyedSubtree(
                  key: AppKeys.detailPane,
                  child: selected == null
                      ? StateView(
                          key: AppKeys.detailPlaceholder,
                          icon: Icons.touch_app_outlined,
                          title: l10n.selectPackage,
                        )
                      : PackageDetailView(
                          key: ValueKey<String>(selected.id),
                          app: selected,
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    List<AppSummary> visible,
    SegmentContext segments,
    List<String> platforms,
    bool split,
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
            platformTag: segments.platformOf(app),
            selected: split && app.id == _selectedId,
            onTap: () {
              if (split) {
                setState(() => _selectedId = app.id);
              } else {
                PackageDetailPage.open(context, app);
              }
            },
          ),
        );
      }
    }
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SearchBar(
            key: AppKeys.librarySearch,
            hintText: l10n.searchPackages,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll<double>(0),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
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
        ),
        Expanded(
          child: visible.isEmpty
              ? StateView(
                  key: AppKeys.libraryEmpty,
                  icon: Icons.search_off,
                  title: l10n.libraryEmpty,
                  body: l10n.libraryEmptyBody,
                )
              : ListView(
                  key: AppKeys.appsList,
                  padding: EdgeInsets.only(
                    bottom: listBottomPaddingForFab(context),
                  ),
                  children: children,
                ),
        ),
      ],
    );
  }
}

class _LibraryRow extends StatelessWidget {
  const _LibraryRow({
    required this.app,
    required this.platformTag,
    required this.selected,
    required this.onTap,
  });

  final AppSummary app;
  final String platformTag;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        leading: PackageAvatar(name: app.name),
        title: Row(
          children: <Widget>[
            Flexible(child: Text(app.name, overflow: TextOverflow.ellipsis)),
            const SizedBox(width: 8),
            PlatformTag(
              key: AppKeys.platformTag(app.id),
              label: platformTagLabel(platformTag, l10n),
            ),
          ],
        ),
        subtitle: Text(appSummaryLine(app, l10n)),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}
