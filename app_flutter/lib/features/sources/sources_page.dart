import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_rpc.dart';
import '../../app/app_shell.dart';
import '../../app/services.dart';
import '../../data/credentials_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/device_segments.dart';
import '../../shared/inventory_subscription.dart';
import '../../shared/package_display.dart';
import '../../shared/pairing_permissions.dart';
import '../../shared/peer_inventory.dart';
import '../../shared/source_platform.dart';
import '../../shared/page_layout.dart';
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

/// Devices, repositories / overlays (priority-ordered)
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
    final devicesRow = DevicesManagementRow(
      key: AppKeys.sourcesDevicesRow,
      onTap: () => pushSourcesPage(context, const DevicesManagementPage()),
    );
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
            if (!snapshot.hasData) {
              return ReadableWidth(
                child: ListView(
                  children: [
                    GroupedCard(children: [devicesRow]),
                    if (!snapshot.hasError)
                      const StateView.loading()
                    else if (isGetterDaemonNotRunning(snapshot.error))
                      const GetterDaemonNotRunningView()
                    else
                      StateView(
                        icon: Icons.cloud_off,
                        title: l10n.getterUnavailable,
                      ),
                  ],
                ),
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
                        devicesRow,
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

bool _canManageDevices(DeviceRegistry registry) =>
    !kIsWeb && registry.local.getter is LocalGetterRpcClient;

class DevicesManagementRow extends StatelessWidget {
  const DevicesManagementRow({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final registry = ShellScope.of(context).devices;
    final narrow = narrowWindow(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: registry,
      builder: (context, _) => ListTile(
        leading: narrow ? null : const Icon(Icons.devices_outlined),
        title: Text(l10n.devices),
        subtitle: Text(
          l10n.deviceCount(
            registry.endpoints.length +
                (_canManageDevices(registry) ? registry.stored.length : 0),
          ),
        ),
        trailing: narrow ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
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
      appBar: PageAppBar(title: Text(l10n.devices)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: const DevicesSection(),
          ),
        ),
      ),
    );
  }
}

/// Saved devices are local settings. Only connected endpoints supply packages.
class DevicesSection extends StatelessWidget {
  const DevicesSection({super.key});

  Future<void> _edit(
    BuildContext context,
    DeviceRegistry registry, [
    DeviceAddress? device,
  ]) => showDialog<void>(
    context: context,
    builder: (_) => _DeviceDialog(registry: registry, device: device),
  );

  Future<bool?> _reviewUnpair(
    BuildContext context,
    PeerUnpairPreview preview,
  ) async {
    if (!context.mounted || ModalRoute.isCurrentOf(context) != true) {
      return null;
    }
    final l10n = AppLocalizations.of(context);
    var keep = false;
    return showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => windowDialog(
          context,
          title: Text(l10n.deviceUnpair),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SelectableText(preview.peerId),
                const SizedBox(height: 8),
                Text(l10n.pairingPeerFingerprint),
                SelectableText(preview.peerFingerprint),
                const Divider(),
                Text(l10n.deviceUnpairWarning),
                if (preview.addresses.isNotEmpty) ...[
                  for (final address in preview.addresses)
                    SelectableText(address),
                  CheckboxListTile(
                    title: Text(l10n.deviceUnpairKeepAddresses),
                    value: keep,
                    onChanged: (value) => setState(() => keep = value == true),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                if (ModalRoute.of(context)?.isCurrent == true) {
                  Navigator.pop(context, keep);
                }
              },
              child: Text(l10n.deviceUnpair),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeDevice(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    try {
      await change();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).deviceSaveError)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final registry = ShellScope.of(context).devices;
    return ListenableBuilder(
      listenable: registry,
      builder: (context, _) {
        final editable = _canManageDevices(registry);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (editable) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  l10n.devicesBody,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Center(
                child: TextButton.icon(
                  key: AppKeys.addDevice,
                  onPressed: registry.busy
                      ? null
                      : () => _edit(context, registry),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addDevice),
                ),
              ),
            ],
            GroupedCard(
              children: <Widget>[
                for (final e in registry.endpoints)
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
                    subtitle: Text(
                      e.device.local ? l10n.localEndpoint : e.device.endpoint,
                    ),
                  ),
                if (editable && registry.loadFailed)
                  ListTile(
                    title: Text(l10n.deviceLoadError),
                    subtitle: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: registry.busy ? null : registry.retryLoad,
                        child: Text(l10n.retry),
                      ),
                    ),
                  ),
                if (editable)
                  for (final device in registry.stored)
                    ListTile(
                      key: AppKeys.deviceRow(device.key),
                      title: Text(device.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (device.id != null && device.name != device.id)
                            SelectableText(device.id!),
                          Text(
                            device.id == null
                                ? l10n.devicePending
                                : l10n.devicePaired,
                            key: AppKeys.deviceStatus(device.key),
                          ),
                          if ((device.id, registry.local.getter) case (
                            final String id,
                            final LocalGetterRpcClient getter,
                          )) ...[
                            TextButton(
                              key: AppKeys.devicePermissions(id),
                              onPressed: registry.busy
                                  ? null
                                  : () => showDialog<List<String>>(
                                      context: context,
                                      builder: (_) =>
                                          PairingPermissionsDialog.forPeer(
                                            getter: getter,
                                            peerId: id,
                                          ),
                                    ),
                              child: Text(l10n.devicePermissions),
                            ),
                            TextButton(
                              key: AppKeys.deviceSubscription(id),
                              onPressed: registry.busy
                                  ? null
                                  : () => showDialog<void>(
                                      context: context,
                                      builder: (_) =>
                                          InventorySubscriptionDialog(
                                            getter: getter,
                                            peerId: id,
                                          ),
                                    ),
                              child: Text(l10n.deviceSubscription),
                            ),
                            TextButton(
                              key: AppKeys.deviceInventory(id),
                              onPressed: registry.busy
                                  ? null
                                  : () => Navigator.of(context).push<void>(
                                      MaterialPageRoute<void>(
                                        builder: (_) => PeerInventoryPage(
                                          getter: getter,
                                          peerId: id,
                                        ),
                                      ),
                                    ),
                              child: Text(l10n.deviceInventory),
                            ),
                            TextButton(
                              key: AppKeys.deviceUnpair(id),
                              onPressed: registry.busy
                                  ? null
                                  : () => _changeDevice(
                                      context,
                                      () => registry.unpair(
                                        id,
                                        (preview) =>
                                            _reviewUnpair(context, preview),
                                      ),
                                    ),
                              child: Text(l10n.deviceUnpair),
                            ),
                          ],
                          for (final seed in device.addresses) ...[
                            if (seed.name != device.name &&
                                seed.name != seed.address)
                              Text(seed.name),
                            if (seed.address.isNotEmpty) Text(seed.address),
                            Wrap(
                              children: [
                                IconButton(
                                  key: AppKeys.deviceEdit(seed.key),
                                  tooltip: l10n.editDevice,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: registry.busy
                                      ? null
                                      : () => _edit(context, registry, seed),
                                ),
                                IconButton(
                                  key: AppKeys.deviceRemove(seed.key),
                                  tooltip: device.id == null
                                      ? l10n.removeDevice
                                      : l10n.removeDeviceAddress,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: registry.busy
                                      ? null
                                      : () => _changeDevice(
                                          context,
                                          () => registry.remove(seed.key),
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DeviceDialog extends StatefulWidget {
  const _DeviceDialog({required this.registry, this.device});
  final DeviceRegistry registry;
  final DeviceAddress? device;

  @override
  State<_DeviceDialog> createState() => _DeviceDialogState();
}

class _DeviceDialogState extends State<_DeviceDialog> {
  late final _name = TextEditingController(text: widget.device?.name);
  late final _address = TextEditingController(text: widget.device?.address);
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save({required bool force}) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await widget.registry.save(
        _name.text,
        _address.text,
        force: force,
        key: widget.device?.key,
        review: (getter, prompt) async {
          if (!mounted) return null;
          return showDialog<List<String>>(
            context: context,
            builder: (_) =>
                PairingPermissionsDialog(getter: getter, prompt: prompt),
          );
        },
      );
      if (!mounted) return;
      if (saved) {
        Navigator.pop(context);
      } else {
        setState(() => _saving = false);
      }
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _saving = false;
        _error = switch (error) {
          GetterRpcException(code: -32001) => l10n.devicePairError,
          GetterRpcException(code: -32010) => l10n.peerUnreachable,
          GetterRpcException(code: -32011) => l10n.deviceIdentityMismatch,
          GetterRpcException(code: -32012) => l10n.deviceBindingMismatch,
          GetterRpcException(code: -32013) => null,
          GetterRpcException(code: -32014) => l10n.deviceUnconfirmed,
          GetterRpcException(code: -32602) => l10n.deviceInvalid,
          _ => l10n.deviceSaveError,
        };
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final editing = widget.device != null;
    return PopScope(
      canPop: !_saving,
      child: windowDialog(
        context,
        icon: const Icon(Icons.devices_outlined),
        title: Text(editing ? l10n.editDevice : l10n.addDevice),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: AppKeys.deviceNameField,
              controller: _name,
              enabled: !_saving,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.deviceName),
            ),
            const SizedBox(height: 12),
            TextField(
              key: AppKeys.deviceUrlField,
              controller: _address,
              enabled: !_saving,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: l10n.deviceAddress,
                hintText: '192.168.1.20:7420',
              ),
            ),
            if (_error != null)
              Text(
                _error!,
                key: AppKeys.deviceDialogStatus,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          if (!editing)
            TextButton(
              key: AppKeys.deviceSaveLater,
              onPressed: _saving ? null : () => _save(force: true),
              child: Text(l10n.deviceSaveLater),
            ),
          FilledButton(
            key: AppKeys.deviceDialogSave,
            onPressed: _saving ? null : () => _save(force: editing),
            child: Text(editing ? l10n.configSave : l10n.devicePair),
          ),
        ],
      ),
    );
  }
}
