import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/source_permission_grants.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';
import '../autogen/installed_autogen_page.dart';
import '../config/config_widgets.dart';
import '../config/repo_sync_sheet.dart';
import '../discover/discover_page.dart';
import 'permission_grant_sheet.dart';
import 'provider_setup_section.dart';

/// Devices (getter endpoints), repositories / overlays (priority-ordered)
/// and providers.
class SourcesPage extends StatefulWidget {
  const SourcesPage({super.key});

  @override
  State<SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<SourcesPage> {
  Future<void>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppServices.of(context);
    _catalog ??= services.grants.ensureCatalog(services.getter);
  }

  Future<void> _grant(
    SourcePermissionGrantStore grants,
    List<SourcePermissionProfile> profiles,
  ) async {
    final lines = grants.pendingForProfiles(profiles);
    if (lines.isEmpty) return;
    final ok = await confirmPermissionGrants(context, lines);
    if (!ok || !mounted) return;
    try {
      await grants.apply(lines);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shell = ShellScope.of(context);
    final getter = AppServices.of(context).getter;
    final grants = AppServices.of(context).grants;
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
                _BuiltinGrantCard(catalog: _catalog, onGrant: _grant),
                if (providerSetupRpcClientFor(getter) != null)
                  ListenableBuilder(
                    listenable: grants,
                    builder: (context, _) => ProviderSetupSection(
                      client: providerSetupRpcClientFor(getter)!,
                    ),
                  ),
                SectionHeader(l10n.sourcesRepositories),
                if (configRpcClientFor(getter) != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton.tonalIcon(
                        key: AppKeys.repoSyncButton,
                        onPressed: () => showRepoSyncSheet(
                          context,
                          client: configRpcClientFor(getter)!,
                        ),
                        icon: const Icon(Icons.sync),
                        label: Text(l10n.configRepoSync),
                      ),
                    ),
                  ),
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
                SectionHeader(l10n.discoverTitle),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    color: scheme.secondaryContainer,
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: AppKeys.sourcesOpenDiscover,
                      leading: const Icon(Icons.travel_explore),
                      title: Text(l10n.discoverBrowse),
                      subtitle: Text(l10n.discoverBrowseBody),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => openDiscoverPage(context),
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: grants,
                  builder: (context, _) {
                    final pending = grants.profiles
                        .where((profile) => profile.pending(grants).isNotEmpty)
                        .toList(growable: false);
                    return SectionHeader(
                      l10n.sourcesProviders,
                      trailing: pending.isEmpty
                          ? null
                          : TextButton(
                              key: AppKeys.grantAllPending,
                              onPressed: () => _grant(grants, pending),
                              child: Text(l10n.grantAllPending),
                            ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text(
                    l10n.sourcesProvidersBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                FutureBuilder<void>(
                  future: _catalog,
                  builder: (context, catalog) {
                    if (catalog.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return ListenableBuilder(
                      listenable: grants,
                      builder: (context, _) {
                        final items = grants.profiles;
                        if (items.isEmpty) {
                          return const ApiMissingTile(api: 'providers.list');
                        }
                        return Column(
                          key: AppKeys.providersList,
                          children: <Widget>[
                            for (final profile in items)
                              _SourcePermissionCard(
                                profile: profile,
                                grants: grants,
                                onGrantAll: () => _grant(
                                  grants,
                                  <SourcePermissionProfile>[profile],
                                ),
                              ),
                          ],
                        );
                      },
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

class _BuiltinGrantCard extends StatelessWidget {
  const _BuiltinGrantCard({required this.catalog, required this.onGrant});

  final Future<void>? catalog;
  final Future<void> Function(
    SourcePermissionGrantStore grants,
    List<SourcePermissionProfile> profiles,
  )
  onGrant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grants = AppServices.of(context).grants;
    return FutureBuilder<void>(
      future: catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return ListenableBuilder(
          listenable: grants,
          builder: (context, _) {
            final builtin = grants.builtinProfiles
                .where((profile) => profile.pending(grants).isNotEmpty)
                .toList(growable: false);
            if (builtin.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Card(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.grantBuiltinSources,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(l10n.builtinSourcesBody),
                      const SizedBox(height: 12),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton.tonalIcon(
                          key: AppKeys.grantBuiltinSources,
                          onPressed: () => onGrant(grants, builtin),
                          icon: const Icon(Icons.verified_user_outlined),
                          label: Text(l10n.grantAll),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SourcePermissionCard extends StatelessWidget {
  const _SourcePermissionCard({
    required this.profile,
    required this.grants,
    required this.onGrantAll,
  });

  final SourcePermissionProfile profile;
  final SourcePermissionGrantStore grants;
  final VoidCallback onGrantAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pending = profile.pending(grants);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        key: AppKeys.providerRow(profile.id),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(profile.name, style: theme.textTheme.titleMedium),
              Text(
                '${profile.id} · ${profile.builtin ? l10n.sourceKindBuiltin : l10n.sourceKindExtra}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.sourceRequestedPermissions,
                style: theme.textTheme.labelLarge,
              ),
              for (final id in profile.requested)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(permissionDisplayName(id, l10n)),
                  trailing: grants.isSourceGranted(sourceId: profile.id, id: id)
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            StatusBadge(label: l10n.permissionGranted),
                            IconButton(
                              key: AppKeys.revokeSourcePermission(
                                profile.id,
                                id,
                              ),
                              tooltip: l10n.revokePermission(
                                permissionDisplayName(id, l10n),
                              ),
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                try {
                                  await grants.revokeSource(
                                    sourceId: profile.id,
                                    permissionId: id,
                                  );
                                } catch (error) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('$error')),
                                  );
                                }
                              },
                            ),
                          ],
                        )
                      : StatusBadge(label: l10n.permissionPending),
                ),
              if (pending.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton(
                    key: AppKeys.sourceGrantAll(profile.id),
                    onPressed: onGrantAll,
                    child: Text(l10n.grantAll),
                  ),
                ),
            ],
          ),
        ),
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
