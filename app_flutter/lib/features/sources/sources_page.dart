import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../data/remote_getter_rpc.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/source_permission_grants.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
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
    final narrow = narrowWindow(context);
    return Scaffold(
      key: AppKeys.repositoriesRoute,
      appBar: usesNavigationMenu(context)
          ? null
          : AppBar(
              titleTextStyle: topLevelTitleTextStyle(context),
              title: Text(l10n.navSources),
              actions: shellAppBarActions(context),
            ),
      body: SafeSystemInsets(
        child: FutureBuilder<GetterSnapshot>(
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                leading: narrow
                                    ? null
                                    : CircleAvatar(
                                        backgroundColor:
                                            scheme.secondaryContainer,
                                        foregroundColor:
                                            scheme.onSecondaryContainer,
                                        child: Text('${i + 1}'),
                                      ),
                                title: Text(
                                  const <String>{
                                        'local',
                                        'official',
                                        'autogen',
                                      }.contains(repositories[i].id)
                                      ? repositoryDisplayName(
                                          repositories[i].id,
                                          l10n,
                                        )
                                      : repositories[i].id,
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (!const <String>{
                                      'local',
                                      'official',
                                      'autogen',
                                    }.contains(repositories[i].id))
                                      Text(
                                        repositoryDisplayName(
                                          repositories[i].id,
                                          l10n,
                                        ),
                                      ),
                                    if (narrow)
                                      StatusBadge(
                                        label: l10n.priority(
                                          repositories[i].priority,
                                        ),
                                      ),
                                  ],
                                ),
                                trailing: narrow
                                    ? null
                                    : StatusBadge(
                                        label: l10n.priority(
                                          repositories[i].priority,
                                        ),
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
                          leading: narrow
                              ? null
                              : const Icon(Icons.travel_explore),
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
                            .where(
                              (profile) => profile.pending(grants).isNotEmpty,
                            )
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
                              return const ApiMissingTile(
                                api: 'providers.list',
                              );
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
                          leading: narrow
                              ? null
                              : const Icon(Icons.auto_fix_high),
                          title: Text(l10n.sourcesGenerate),
                          subtitle: Text(l10n.sourcesGenerateBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  InstalledAutogenPage(getter: getter),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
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
                          icon: narrowWindow(context)
                              ? null
                              : const Icon(Icons.verified_user_outlined),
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
                profile.builtin ? l10n.sourceKindBuiltin : l10n.sourceKindExtra,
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(permissionDisplayName(id, l10n)),
                    grants.isSourceGranted(sourceId: profile.id, id: id)
                        ? Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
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
                                      SnackBar(
                                        content: Text(
                                          userFacingDetail(
                                            AppLocalizations.of(context),
                                            '$error',
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          )
                        : StatusBadge(label: l10n.permissionPending),
                  ],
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

/// Devices section (Sources and Settings): local endpoint plus remote getter
/// JSON-RPC endpoints. Remote devices can be added, edited, tested, viewed and
/// removed; optional bearer tokens are stored in the Android Keystore.
class DevicesSection extends StatefulWidget {
  const DevicesSection({super.key, this.dataHost});

  /// Host used for Keystore token storage. Defaults to the platform channel.
  final DataHostClient? dataHost;

  @override
  State<DevicesSection> createState() => _DevicesSectionState();
}

enum _DeviceStatusKind { connected, unreachable, invalidEndpoint }

/// Connection result kept as data so it is rendered in the current language.
class _DeviceStatus {
  const _DeviceStatus(
    this.kind, {
    this.count = 0,
    this.reason,
    this.short = false,
    this.packages,
  });

  final _DeviceStatusKind kind;
  final int count;
  final String? reason;

  /// Whether this status came from the row's test button (short form).
  final bool short;
  final List<String>? packages;

  bool get error => kind != _DeviceStatusKind.connected;

  String text(AppLocalizations l10n) => switch (kind) {
    _DeviceStatusKind.connected =>
      short
          ? l10n.deviceConnectedCountShort(count)
          : l10n.deviceConnectedCount(count),
    _DeviceStatusKind.unreachable =>
      short
          ? l10n.deviceUnreachableShort(reason ?? l10n.deviceUnknownError)
          : l10n.deviceUnreachable(reason ?? l10n.deviceUnknownError),
    _DeviceStatusKind.invalidEndpoint => l10n.deviceInvalidEndpointStatus,
  };
}

class _DevicesSectionState extends State<DevicesSection> {
  final Map<String, _DeviceStatus> _status = <String, _DeviceStatus>{};
  final Set<String> _testing = <String>{};

  DataHostClient get _host =>
      widget.dataHost ?? const MethodChannelDataHostClient();

  RemoteGetterRpcClient? _clientFor(DeviceEndpoint e) {
    final getter = e.getter;
    if (getter is RemoteGetterAdapter) return getter.client;
    final parsed = parseRemoteEndpoint(e.device.endpoint);
    return parsed == null ? null : RemoteGetterRpcClient(parsed);
  }

  Future<void> _edit(
    BuildContext context,
    DeviceRegistry registry, {
    DeviceEndpoint? existing,
  }) async {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(
      text: existing?.device.displayName ?? '',
    );
    final url = TextEditingController(
      text: existing?.device.endpoint ?? 'tcp://',
    );
    final token = TextEditingController();
    String? dialogStatus;
    bool dialogError = false;
    bool testing = false;
    final saved = await showDialog<_DeviceFormResult>(
      context: context,
      useSafeArea: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => windowDialog(
          context,
          icon: const Icon(Icons.devices_outlined),
          title: Text(existing == null ? l10n.addDevice : l10n.deviceEdit),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                key: AppKeys.deviceNameField,
                controller: name,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.deviceName),
              ),
              const SizedBox(height: 12),
              TextField(
                key: AppKeys.deviceUrlField,
                controller: url,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: l10n.deviceRpcUrl,
                  hintText: 'tcp://192.168.1.20:7420',
                  helperText: l10n.deviceAddressHelp,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: AppKeys.deviceTokenField,
                controller: token,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: l10n.deviceTokenLabel,
                  helperText: l10n.deviceTokenHelp,
                ),
              ),
              if (dialogStatus != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    dialogStatus!,
                    key: AppKeys.deviceDialogStatus,
                    style: TextStyle(
                      color: dialogError
                          ? Theme.of(context).colorScheme.error
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              key: AppKeys.deviceDialogTest,
              onPressed: testing
                  ? null
                  : () async {
                      final parsed = parseRemoteEndpoint(url.text);
                      if (parsed == null) {
                        setDialogState(() {
                          dialogStatus = l10n.deviceInvalidAddress;
                          dialogError = true;
                        });
                        return;
                      }
                      setDialogState(() => testing = true);
                      final typed = token.text;
                      final probe = await probeRemoteGetter(
                        RemoteGetterRpcClient(
                          parsed,
                          tokenProvider: typed.isEmpty
                              ? null
                              : () async => typed,
                        ),
                      );
                      setDialogState(() {
                        testing = false;
                        dialogError = !probe.reachable;
                        dialogStatus = probe.reachable
                            ? l10n.deviceConnectedCount(probe.trackedCount ?? 0)
                            : l10n.deviceUnreachable(
                                probe.message ?? l10n.deviceUnknownError,
                              );
                      });
                    },
              child: Text(l10n.deviceTestConnection),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: AppKeys.deviceDialogSave,
              onPressed: () {
                if (name.text.trim().isEmpty ||
                    parseRemoteEndpoint(url.text) == null) {
                  setDialogState(() {
                    dialogStatus = name.text.trim().isEmpty
                        ? l10n.deviceNameRequired
                        : l10n.deviceInvalidAddress;
                    dialogError = true;
                  });
                  return;
                }
                Navigator.pop(
                  context,
                  _DeviceFormResult(
                    name.text.trim(),
                    url.text.trim(),
                    token.text,
                  ),
                );
              },
              child: Text(existing == null ? l10n.add : l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved != null) {
      final DeviceEndpoint endpoint;
      if (existing == null) {
        endpoint = registry.addRemote(saved.name, saved.url);
      } else {
        registry.updateRemote(existing.device.id, saved.name, saved.url);
        endpoint = existing;
        _status.remove(existing.device.id);
      }
      if (saved.token.isNotEmpty) {
        await _host.putSecret(
          DeviceRegistry.tokenRefFor(endpoint.device.id),
          saved.token,
        );
      }
      if (mounted) setState(() {});
    }
  }

  Future<void> _test(DeviceEndpoint e) async {
    final id = e.device.id;
    final client = _clientFor(e);
    setState(() => _testing.add(id));
    if (client == null) {
      setState(() {
        _testing.remove(id);
        _status[id] = const _DeviceStatus(
          _DeviceStatusKind.invalidEndpoint,
          short: true,
        );
      });
      return;
    }
    final probe = await probeRemoteGetter(client);
    List<String>? packages;
    if (probe.reachable) {
      try {
        final result = await client.jsonRpcMap('world.list');
        final entries = result['entries'];
        packages = <String>[
          if (entries is List)
            for (final entry in entries)
              if (entry is Map && entry['package_id'] is String)
                entry['package_id'] as String,
        ];
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _testing.remove(id);
      _status[id] = probe.reachable
          ? _DeviceStatus(
              _DeviceStatusKind.connected,
              count: probe.trackedCount ?? 0,
              short: true,
              packages: packages,
            )
          : _DeviceStatus(
              _DeviceStatusKind.unreachable,
              reason: probe.message,
              short: true,
            );
    });
  }

  Future<void> _view(DeviceEndpoint e) async {
    if (_status[e.device.id]?.packages == null) await _test(e);
    if (!mounted) return;
    final status = _status[e.device.id];
    final packages = status?.packages;
    await showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (context) => windowDialog(
        context,
        title: Text(
          e.device.displayName.isEmpty
              ? e.device.endpoint
              : e.device.displayName,
        ),
        content: SizedBox(
          width: 420,
          child: packages == null
              ? Text(
                  status?.text(AppLocalizations.of(context)) ??
                      AppLocalizations.of(context).deviceNotTested,
                )
              : packages.isEmpty
              ? Text(AppLocalizations.of(context).deviceNoPackages)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (final p in packages)
                      ListTile(dense: true, title: Text(p)),
                  ],
                ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).close),
          ),
        ],
      ),
    );
  }

  Future<void> _remove(DeviceRegistry registry, DeviceEndpoint e) async {
    registry.remove(e.device.id);
    _status.remove(e.device.id);
    await _host.deleteSecret(DeviceRegistry.tokenRefFor(e.device.id));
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
                onPressed: () => _edit(context, registry),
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
                        key: AppKeys.deviceRow(e.device.id),
                        leading: narrowWindow(context)
                            ? null
                            : Icon(
                                e.device.local
                                    ? Icons.smartphone
                                    : Icons.desktop_windows_outlined,
                              ),
                        title: Text(
                          e.device.displayName.isEmpty
                              ? l10n.localDevice
                              : e.device.displayName,
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              e.device.local
                                  ? l10n.localEndpoint
                                  : e.device.endpoint,
                            ),
                            if (_testing.contains(e.device.id))
                              const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: LinearProgressIndicator(),
                              )
                            else if (_status[e.device.id] != null)
                              Text(
                                _status[e.device.id]!.text(l10n),
                                key: AppKeys.deviceStatus(e.device.id),
                                style: TextStyle(
                                  color: _status[e.device.id]!.error
                                      ? Theme.of(context).colorScheme.error
                                      : Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            if (e.removable)
                              Wrap(
                                children: <Widget>[
                                  IconButton(
                                    key: AppKeys.deviceTest(e.device.id),
                                    tooltip: l10n.deviceTestConnection,
                                    icon: const Icon(Icons.wifi_tethering),
                                    onPressed: _testing.contains(e.device.id)
                                        ? null
                                        : () => _test(e),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'edit') {
                                        _edit(context, registry, existing: e);
                                      } else if (value == 'view') {
                                        _view(e);
                                      } else if (value == 'remove') {
                                        _remove(registry, e);
                                      }
                                    },
                                    itemBuilder: (context) =>
                                        <PopupMenuEntry<String>>[
                                          PopupMenuItem<String>(
                                            key: AppKeys.deviceEdit(
                                              e.device.id,
                                            ),
                                            value: 'edit',
                                            child: Text(l10n.deviceEditAction),
                                          ),
                                          PopupMenuItem<String>(
                                            value: 'view',
                                            child: Text(
                                              l10n.deviceViewPackages,
                                            ),
                                          ),
                                          PopupMenuItem<String>(
                                            key: AppKeys.deviceRemove(
                                              e.device.id,
                                            ),
                                            value: 'remove',
                                            child: Text(l10n.removeDevice),
                                          ),
                                        ],
                                  ),
                                ],
                              ),
                          ],
                        ),
                        onTap: e.device.local ? null : () => _view(e),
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

class _DeviceFormResult {
  const _DeviceFormResult(this.name, this.url, this.token);

  final String name;
  final String url;
  final String token;
}
