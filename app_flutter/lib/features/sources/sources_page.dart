import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/proposed_getter_api.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';
import '../autogen/installed_autogen_page.dart';

/// Devices (getter endpoints), repositories / overlays (priority-ordered)
/// and providers.
class SourcesPage extends StatefulWidget {
  const SourcesPage({super.key});

  @override
  State<SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<SourcesPage> {
  Future<List<ProviderSummary>>? _providers;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final getter = AppServices.of(context).getter;
    if (_providers == null && getter is ProviderCatalogSource) {
      _providers = (getter as ProviderCatalogSource).listProviders();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shell = ShellScope.of(context);
    final getter = AppServices.of(context).getter;
    return Scaffold(
      key: AppKeys.repositoriesRoute,
      appBar: AppBar(
        title: Text(l10n.navSources),
        actions: shellAppBarActions(context),
      ),
      body: FutureBuilder<GetterSnapshot>(
        future: shell.snapshot,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const StateView.loading();
          }
          if (snapshot.hasError) {
            return StateView(
              icon: Icons.cloud_off,
              title: l10n.getterUnavailable,
            );
          }
          final repositories = <RepositorySummary>[
            ...?snapshot.data?.repositories,
          ]..sort((a, b) => b.priority.compareTo(a.priority));
          return ReadableWidth(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                const DevicesSection(),
                SectionHeader(l10n.sourcesRepositories),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.sourcesRepositoriesBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      key: AppKeys.repositoriesList,
                      children: <Widget>[
                        for (
                          var i = 0;
                          i < repositories.length;
                          i++
                        ) ...<Widget>[
                          if (i > 0) const Divider(height: 1, indent: 72),
                          ListTile(
                            key: AppKeys.repoRow(repositories[i].id),
                            leading: CircleAvatar(
                              backgroundColor: scheme.secondaryContainer,
                              foregroundColor: scheme.onSecondaryContainer,
                              child: Text('${i + 1}'),
                            ),
                            title: Text(repositories[i].id),
                            subtitle: Text(
                              repositoryDisplayName(repositories[i].id, l10n),
                            ),
                            trailing: StatusBadge(
                              label: l10n.priority(repositories[i].priority),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                SectionHeader(l10n.sourcesProviders),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.sourcesProvidersBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (_providers == null)
                  const ApiMissingTile(api: 'providers.list')
                else
                  FutureBuilder<List<ProviderSummary>>(
                    future: _providers,
                    builder: (context, providers) {
                      final items = providers.data ?? const <ProviderSummary>[];
                      return Column(
                        key: AppKeys.providersList,
                        children: <Widget>[
                          for (final p in items)
                            ListTile(
                              key: AppKeys.providerRow(p.id),
                              leading: Icon(switch (p.kind) {
                                'builtin' => Icons.extension,
                                'overlay' => Icons.layers,
                                _ => Icons.code,
                              }),
                              title: Text(p.name),
                              subtitle: Text(
                                <String>[
                                  p.id,
                                  if (p.description != null) p.description!,
                                ].join(' · '),
                              ),
                              trailing: Wrap(
                                spacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  if (p.hasCredentials)
                                    const Icon(Icons.key, size: 18),
                                  StatusBadge(label: '${p.packageCount}'),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                SectionHeader(l10n.sourcesGenerate),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    color: scheme.secondaryContainer,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: AppKeys.openInstalledAutogen,
                      leading: const Icon(Icons.auto_fix_high),
                      title: Text(l10n.sourcesGenerate),
                      subtitle: Text(l10n.sourcesGenerateBody),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => InstalledAutogenPage(getter: getter),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Simple "add device (name + RPC URL)" list, mocked: remote entries don't
/// dial anything yet.
class DevicesSection extends StatelessWidget {
  const DevicesSection({super.key});

  Future<void> _add(BuildContext context, DeviceRegistry registry) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController();
    final url = TextEditingController(text: 'http://');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.devices_outlined),
        title: Text(l10n.addDevice),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              controller: name,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.deviceName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: url,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: l10n.deviceRpcUrl),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      registry.addRemote(name.text.trim(), url.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registry = ShellScope.of(context).devices;
    return ListenableBuilder(
      listenable: registry,
      builder: (context, _) {
        final endpoints = registry.endpoints;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SectionHeader(
              l10n.devices,
              trailing: TextButton.icon(
                onPressed: () => _add(context, registry),
                icon: const Icon(Icons.add),
                label: Text(l10n.addDevice),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                l10n.devicesBody,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: <Widget>[
                    for (final e in endpoints)
                      ListTile(
                        leading: Icon(
                          e.device.local
                              ? Icons.smartphone
                              : Icons.desktop_windows_outlined,
                        ),
                        title: Text(
                          e.device.displayName.isEmpty
                              ? l10n.localDevice
                              : e.device.displayName,
                        ),
                        subtitle: Text(
                          e.device.local
                              ? l10n.localEndpoint
                              : e.device.endpoint,
                        ),
                        trailing: e.removable
                            ? IconButton(
                                tooltip: l10n.removeDevice,
                                icon: const Icon(Icons.close),
                                onPressed: () => registry.remove(e.device.id),
                              )
                            : null,
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
