import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../data/remote_getter_rpc.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/provider_setup_rpc.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../autogen/installed_autogen_page.dart';
import '../config/config_widgets.dart';
import '../config/repo_sync_sheet.dart';
import '../discover/discover_page.dart';
import 'permissions_management_page.dart';
import 'provider_detail_page.dart';
import 'provider_setup_section.dart';

/// Pushes [page] and returns when it is popped.
Future<void> pushSourcesPage(BuildContext context, Widget page) {
  return Navigator.of(
    context,
  ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
}

/// Devices (getter endpoints), repositories / overlays (priority-ordered)
/// and providers.
///
/// Progressive disclosure: the overview is a compact grouped list. Provider
/// setup, permissions and devices each open their own secondary page.
class SourcesPage extends StatefulWidget {
  const SourcesPage({super.key});

  @override
  State<SourcesPage> createState() => _SourcesPageState();
}

class _SourcesPageState extends State<SourcesPage> {
  Future<void>? _catalog;
  final GlobalKey<ProviderSetupSectionState> _providersKey =
      GlobalKey<ProviderSetupSectionState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppServices.of(context);
    _catalog ??= services.grants.ensureCatalog(services.getter);
  }

  Future<void> _openProvider(
    ProviderSetupRpcClient client,
    SetupDescriptor descriptor,
  ) async {
    await pushSourcesPage(
      context,
      ProviderDetailPage(client: client, descriptor: descriptor),
    );
    if (!mounted) return;
    await _providersKey.currentState?.reload();
    if (!mounted) return;
    final services = AppServices.of(context);
    if (services.grants.hasRpc) {
      try {
        await services.grants.refresh();
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final shell = ShellScope.of(context);
    final getter = AppServices.of(context).getter;
    final grants = AppServices.of(context).grants;
    final narrow = narrowWindow(context);
    final setupClient = providerSetupRpcClientFor(getter);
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
          initialData: shell.cachedSnapshot,
          future: shell.snapshot,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done &&
                !snapshot.hasData) {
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
                    if (setupClient != null)
                      ListenableBuilder(
                        listenable: grants,
                        builder: (context, _) => ProviderSetupSection(
                          key: _providersKey,
                          client: setupClient,
                          compact: true,
                          onOpenProvider: (descriptor) =>
                              _openProvider(setupClient, descriptor),
                        ),
                      ),
                    SectionHeader(l10n.permissionsTitle),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 4 : 16,
                      ),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: FutureBuilder<void>(
                          future: _catalog,
                          builder: (context, _) => ListenableBuilder(
                            listenable: grants,
                            builder: (context, _) {
                              final pending =
                                  grants.allPendingPermissionIds.length;
                              final granted =
                                  grants.allGrantedPermissionIds.length;
                              final summary = pending > 0
                                  ? l10n.permissionsSummaryPending(pending)
                                  : granted > 0
                                  ? l10n.permissionsSummaryAllGranted(granted)
                                  : l10n.permissionsSummaryNone;
                              return ListTile(
                                key: AppKeys.sourcesPermissionsRow,
                                leading: narrow
                                    ? null
                                    : Icon(
                                        pending > 0
                                            ? Icons.gpp_maybe_outlined
                                            : Icons.verified_user_outlined,
                                        color: pending > 0
                                            ? scheme.tertiary
                                            : null,
                                      ),
                                title: Text(l10n.permissionsTitle),
                                subtitle: Text(summary),
                                trailing: narrow
                                    ? null
                                    : const Icon(Icons.chevron_right),
                                onTap: () => pushSourcesPage(
                                  context,
                                  const PermissionsManagementPage(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    SectionHeader(l10n.devices),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 4 : 16,
                      ),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListenableBuilder(
                          listenable: shell.devices,
                          builder: (context, _) => ListTile(
                            key: AppKeys.sourcesDevicesRow,
                            leading: narrow
                                ? null
                                : const Icon(Icons.devices_outlined),
                            title: Text(l10n.devices),
                            subtitle: Text(
                              l10n.deviceCount(shell.devices.endpoints.length),
                            ),
                            trailing: narrow
                                ? null
                                : const Icon(Icons.chevron_right),
                            onTap: () => pushSourcesPage(
                              context,
                              const DevicesManagementPage(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SectionHeader(
                      l10n.sourcesRepositories,
                      trailing: configRpcClientFor(getter) == null
                          ? null
                          : TextButton.icon(
                              key: AppKeys.repoSyncButton,
                              onPressed: () async {
                                await showRepoSyncSheet(
                                  context,
                                  client: configRpcClientFor(getter)!,
                                );
                                if (context.mounted) {
                                  ShellScope.read(context).reloadSnapshot();
                                }
                              },
                              icon: const Icon(Icons.sync),
                              label: Text(l10n.configRepoSync),
                            ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 4 : 16,
                      ),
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
                                  repositoryDisplayName(
                                            repositories[i].id,
                                            l10n,
                                          ) ==
                                          l10n.repositoryOther
                                      ? repositories[i].id
                                      : repositoryDisplayName(
                                          repositories[i].id,
                                          l10n,
                                        ),
                                ),
                                subtitle: narrow
                                    ? StatusBadge(
                                        label: l10n.priority(
                                          repositories[i].priority,
                                        ),
                                      )
                                    : null,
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
                    const SizedBox(height: 8),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: narrow ? 4 : 16,
                      ),
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: <Widget>[
                            ListTile(
                              key: AppKeys.sourcesOpenDiscover,
                              leading: narrow
                                  ? null
                                  : const Icon(Icons.travel_explore),
                              title: Text(l10n.discoverBrowse),
                              trailing: narrow
                                  ? null
                                  : const Icon(Icons.chevron_right),
                              onTap: () => openDiscoverPage(context),
                            ),
                            const Divider(height: 1, indent: 56),
                            ListTile(
                              key: AppKeys.openInstalledAutogen,
                              leading: narrow
                                  ? null
                                  : const Icon(Icons.auto_fix_high),
                              title: Text(l10n.sourcesGenerate),
                              subtitle: Text(l10n.sourcesGenerateBody),
                              trailing: narrow
                                  ? null
                                  : const Icon(Icons.chevron_right),
                              onTap: () => pushSourcesPage(
                                context,
                                InstalledAutogenPage(getter: getter),
                              ),
                            ),
                          ],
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

/// Devices management secondary page (Sources and Settings).
class DevicesManagementPage extends StatelessWidget {
  const DevicesManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.devicesRoute,
      appBar: AppBar(title: Text(l10n.devices)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: kIsWeb ? const SizedBox.shrink() : const DevicesSection(),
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

class _DeviceStatus {
  const _DeviceStatus(this.text, {this.error = false, this.packages});

  final String text;
  final bool error;
  final List<String>? packages;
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
          title: Text(existing == null ? l10n.addDevice : 'Edit device'),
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
                  helperText:
                      'host:port, tcp://host:port or http(s)://host:port',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: AppKeys.deviceTokenField,
                controller: token,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Access token (optional)',
                  helperText:
                      'Sent as a bearer token to http(s) endpoints; '
                      'stored in the Android Keystore.',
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
                          dialogStatus =
                              'Enter a valid getter endpoint, '
                              'for example tcp://192.168.1.20:7420.';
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
                        final l10n = AppLocalizations.of(context);
                        dialogStatus = probe.reachable
                            ? l10n.deviceConnectedCount(probe.trackedCount ?? 0)
                            : l10n.deviceUnreachable(
                                probe.message ?? l10n.deviceUnknownError,
                              );
                      });
                    },
              child: Text(AppLocalizations.of(context).deviceTestConnection),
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
                        ? AppLocalizations.of(context).deviceNameRequired
                        : AppLocalizations.of(context).deviceInvalidAddress;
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
              child: Text(existing == null ? l10n.add : 'Save'),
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
        _status[id] = _DeviceStatus(
          AppLocalizations.of(context).deviceInvalidEndpointStatus,
          error: true,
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
              AppLocalizations.of(
                context,
              ).deviceConnectedCountShort(probe.trackedCount ?? 0),
              packages: packages,
            )
          : _DeviceStatus(
              AppLocalizations.of(context).deviceUnreachableShort(
                probe.message ??
                    AppLocalizations.of(context).deviceUnknownError,
              ),
              error: true,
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
                  status?.text ?? AppLocalizations.of(context).deviceNotTested,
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
            child: const Text('Close'),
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
              padding: EdgeInsets.symmetric(horizontal: 16),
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
                                _status[e.device.id]!.text,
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
                                    tooltip: 'Test connection',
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
                                            child: const Text('Edit'),
                                          ),
                                          const PopupMenuItem<String>(
                                            value: 'view',
                                            child: Text('View packages'),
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
