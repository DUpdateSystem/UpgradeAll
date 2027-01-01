import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../data/remote_getter_rpc.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/credentials_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/package_display.dart';
import '../../shared/source_platform.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../autogen/installed_autogen_page.dart';
import '../config/config_widgets.dart';
import '../config/repo_sync_sheet.dart';
import '../credentials/credentials_page.dart';
import '../credentials/self_hosted_instances_page.dart';
import '../discover/discover_page.dart';
import 'permissions_management_page.dart';
import 'provider_detail_page.dart';
import 'system_packages_page.dart';
import '../../data/system_packages_rpc.dart';
import 'provider_setup_section.dart';
import '../../linux/getter_daemon_ui.dart';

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
  const SourcesPage({super.key, this.platformResolver});

  final HostPlatformResolver? platformResolver;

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

  String? _hostPlatform() => widget.platformResolver != null
      ? widget.platformResolver!()
      : resolveHostPlatform();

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
    final credentialsClient = credentialsRpcClientFor(getter);
    return Scaffold(
      key: AppKeys.repositoriesRoute,
      appBar: usesNavigationMenu(context)
          ? null
          : PageAppBar(
              topLevel: true,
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
              if (isGetterDaemonNotRunning(snapshot.error)) {
                return const GetterDaemonNotRunningView();
              }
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
                          platformResolver: widget.platformResolver,
                          onOpenProvider: (descriptor) =>
                              _openProvider(setupClient, descriptor),
                        ),
                      ),
                    SectionHeader(l10n.sourcesAccess),
                    GroupedCard(
                      children: <Widget>[
                        if (credentialsClient != null) ...<Widget>[
                          ListTile(
                            key: const Key('sources_credentials_row'),
                            leading: narrow
                                ? null
                                : const Icon(Icons.key_outlined),
                            title: Text(
                              Localizations.localeOf(
                                        context,
                                      ).languageCode.toLowerCase() ==
                                      'zh'
                                  ? '登录凭证'
                                  : 'Credentials',
                            ),
                            subtitle: Text(
                              Localizations.localeOf(
                                        context,
                                      ).languageCode.toLowerCase() ==
                                      'zh'
                                  ? '统一管理 PAT、账号密码与 SSH 密钥'
                                  : 'Manage PATs, passwords, and SSH keys',
                            ),
                            trailing: narrow
                                ? null
                                : const Icon(Icons.chevron_right),
                            onTap: () => pushSourcesPage(
                              context,
                              CredentialsPage(client: credentialsClient),
                            ),
                          ),
                          ListTile(
                            key: const Key('sources_self_hosted_row'),
                            leading: narrow
                                ? null
                                : const Icon(Icons.dns_outlined),
                            title: Text(
                              Localizations.localeOf(
                                        context,
                                      ).languageCode.toLowerCase() ==
                                      'zh'
                                  ? '自托管节点'
                                  : 'Self-hosted instances',
                            ),
                            subtitle: Text(
                              Localizations.localeOf(
                                        context,
                                      ).languageCode.toLowerCase() ==
                                      'zh'
                                  ? 'GitLab / Gitea / Forgejo / Savane / Azure DevOps / Perforce'
                                  : 'GitLab / Gitea / Forgejo / Savane / Azure DevOps / Perforce',
                            ),
                            trailing: narrow
                                ? null
                                : const Icon(Icons.chevron_right),
                            onTap: () => pushSourcesPage(
                              context,
                              SelfHostedInstancesPage(
                                client: credentialsClient,
                              ),
                            ),
                          ),
                        ],
                        FutureBuilder<void>(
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
                        ListenableBuilder(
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
                      ],
                    ),
                    if (getter is GetterRpcClient) ...<Widget>[
                      const SizedBox(height: 12),
                      GroupedCard(
                        children: <Widget>[
                          ListTile(
                            key: const Key('sources_system_packages_row'),
                            leading: narrow
                                ? null
                                : const Icon(Icons.inventory_2_outlined),
                            title: Text(l10n.syspkgTitle),
                            subtitle: Text(l10n.syspkgDescription),
                            trailing: narrow
                                ? null
                                : const Icon(Icons.chevron_right),
                            onTap: () => pushSourcesPage(
                              context,
                              SystemPackagesPage(
                                client: SystemPackagesRpcClient(
                                  getter as GetterRpcClient,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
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
                    GroupedCard(
                      key: AppKeys.repositoriesList,
                      dividerIndent: 72,
                      children: <Widget>[
                        for (final (i, repository) in repositories.indexed)
                          if (sourceSupportsPlatform(
                            platformsForSourceId(repository.id),
                            _hostPlatform(),
                          ))
                            _RepositoryTile(
                              position: i + 1,
                              repository: repository,
                            ),
                      ],
                    ),
                    if (repositories.any(
                      (r) => !sourceSupportsPlatform(
                        platformsForSourceId(r.id),
                        _hostPlatform(),
                      ),
                    ))
                      ExpansionTile(
                        key: const ValueKey<String>(
                          'sources.repositories.other',
                        ),
                        initiallyExpanded: false,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        title: Text(l10n.sourcesOtherPlatformRepositories),
                        children: <Widget>[
                          GroupedCard(
                            dividerIndent: 72,
                            children: <Widget>[
                              for (final (i, repository)
                                  in repositories.indexed)
                                if (!sourceSupportsPlatform(
                                  platformsForSourceId(repository.id),
                                  _hostPlatform(),
                                ))
                                  _RepositoryTile(
                                    position: i + 1,
                                    repository: repository,
                                  ),
                            ],
                          ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    GroupedCard(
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
                        if (AppServices.of(context).hostBridge != null)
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

class _RepositoryTile extends StatelessWidget {
  const _RepositoryTile({required this.position, required this.repository});

  /// 1-based rank; 1 is consulted first.
  final int position;
  final RepositorySummary repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final narrow = narrowWindow(context);
    final name = repositoryDisplayName(repository.id, l10n);
    final priority = StatusBadge(label: l10n.priority(repository.priority));
    return ListTile(
      key: AppKeys.repoRow(repository.id),
      leading: narrow
          ? null
          : CircleAvatar(
              backgroundColor: scheme.secondaryContainer,
              foregroundColor: scheme.onSecondaryContainer,
              child: Text('$position'),
            ),
      title: Text(name == l10n.repositoryOther ? repository.id : name),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            if (narrow) priority,
            SourcePlatformTags(platforms: platformsForSourceId(repository.id)),
          ],
        ),
      ),
      trailing: narrow ? null : priority,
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
      appBar: PageAppBar(title: Text(l10n.devices)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: const DevicesSection(editable: !kIsWeb),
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
  const DevicesSection({super.key, this.dataHost, this.editable = true});

  /// Host used for Keystore token storage. Defaults to the platform channel.
  final DataHostClient? dataHost;

  /// False on Web, where the page only talks to the server it came from.
  final bool editable;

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

  String _probeFailure(AppLocalizations l10n, String? message) =>
      message == null
      ? l10n.deviceUnknownError
      : userFacingDetail(l10n, message);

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
                  helperMaxLines: 3,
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
                  helperMaxLines: 3,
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
                        final l10n = AppLocalizations.of(context);
                        dialogStatus = probe.reachable
                            ? l10n.deviceConnectedCount(probe.trackedCount ?? 0)
                            : l10n.deviceUnreachable(
                                _probeFailure(l10n, probe.message),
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
                _probeFailure(AppLocalizations.of(context), probe.message),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Text(
                l10n.devicesBody,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            GroupedCard(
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
                                        key: AppKeys.deviceEdit(e.device.id),
                                        value: 'edit',
                                        child: Text(l10n.deviceEditAction),
                                      ),
                                      PopupMenuItem<String>(
                                        value: 'view',
                                        child: Text(l10n.deviceViewPackages),
                                      ),
                                      PopupMenuItem<String>(
                                        key: AppKeys.deviceRemove(e.device.id),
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
                if (widget.editable)
                  ListTile(
                    key: AppKeys.addDevice,
                    leading: narrowWindow(context)
                        ? null
                        : Icon(
                            Icons.add,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                    title: Text(
                      l10n.addDevice,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    onTap: () => _edit(context, registry),
                  ),
              ],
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
