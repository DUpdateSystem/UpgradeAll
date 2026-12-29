import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import 'permission_grant_sheet.dart';

/// Permissions management secondary page.
///
/// Lists script-level / global permissions (such as allow_free_network) and
/// every source's requested permissions, pending and granted, with Allow and
/// Revoke actions. Nothing is filtered out.
class PermissionsManagementPage extends StatefulWidget {
  const PermissionsManagementPage({super.key});

  @override
  State<PermissionsManagementPage> createState() =>
      _PermissionsManagementPageState();
}

class _PermissionsManagementPageState extends State<PermissionsManagementPage> {
  Future<void>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppServices.of(context);
    _catalog ??= services.grants.ensureCatalog(services.getter);
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      if (mounted) ShellScope.maybeRead(context)?.reloadSnapshot();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _confirmAndApply(List<PendingGrant> lines) async {
    if (lines.isEmpty) return;
    final grants = AppServices.of(context).grants;
    final ok = await confirmPermissionGrants(context, lines);
    if (!ok || !mounted) return;
    await _run(() => grants.apply(lines));
  }

  Future<void> _grantOne(String permissionId, String sectionTitle) {
    return _confirmAndApply(<PendingGrant>[
      PendingGrant(
        sectionId: permissionId,
        sectionTitle: sectionTitle,
        permissionId: permissionId,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final grants = AppServices.of(context).grants;
    return Scaffold(
      key: AppKeys.permissionsRoute,
      appBar: AppBar(title: Text(l10n.permissionsTitle)),
      body: ReadableWidth(
        child: FutureBuilder<void>(
          future: _catalog,
          builder: (context, catalog) {
            if (catalog.connectionState != ConnectionState.done) {
              return const StateView.loading();
            }
            return ListenableBuilder(
              listenable: grants,
              builder: (context, _) {
                final global = grants.globalPermissions;
                final profiles = grants.profiles;
                final pendingAll = grants.pendingAllGrants();
                final builtinPending = grants.builtinProfiles
                    .where((profile) => profile.pending(grants).isNotEmpty)
                    .toList(growable: false);
                return SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Text(
                          l10n.permissionsIntro,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (pendingAll.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: FilledButton(
                              key: AppKeys.grantAllPermissions,
                              onPressed: () => _confirmAndApply(pendingAll),
                              child: Text(l10n.grantAllPending),
                            ),
                          ),
                        ),
                      if (builtinPending.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Card(
                            color: theme.colorScheme.tertiaryContainer,
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.grantBuiltinSources,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(l10n.builtinSourcesBody),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: AlignmentDirectional.centerEnd,
                                    child: FilledButton.tonal(
                                      key: AppKeys.grantBuiltinSources,
                                      onPressed: () => _confirmAndApply(
                                        grants.pendingForProfiles(
                                          builtinPending,
                                        ),
                                      ),
                                      child: Text(l10n.grantAll),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (global.isEmpty && profiles.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: _EmptyPermissions()),
                        ),
                      if (global.isNotEmpty) ...<Widget>[
                        SectionHeader(l10n.permissionsScriptsSection),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: <Widget>[
                                for (var i = 0; i < global.length; i++) ...[
                                  if (i > 0)
                                    const Divider(height: 1, indent: 16),
                                  _GlobalPermissionTile(
                                    record: global[i],
                                    onGrant: () => _grantOne(
                                      global[i].id,
                                      l10n.permissionsScriptsSection,
                                    ),
                                    onRevoke: () => _run(
                                      () => grants.revokePermission(
                                        global[i].id,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                      if (profiles.isNotEmpty) ...<Widget>[
                        SectionHeader(
                          l10n.permissionsSourcesSection,
                          trailing: pendingAll.isEmpty
                              ? null
                              : TextButton(
                                  key: AppKeys.grantAllPending,
                                  onPressed: () =>
                                      _confirmAndApply(pendingAll),
                                  child: Text(l10n.grantAllPending),
                                ),
                        ),
                        for (final profile in profiles)
                          _SourcePermissionGroup(
                            profile: profile,
                            grants: grants,
                            onGrantAll: () => _confirmAndApply(
                              grants.pendingForProfiles(
                                <SourcePermissionProfile>[profile],
                              ),
                            ),
                            onRevoke: (id) => _run(
                              () => grants.revokeSource(
                                sourceId: profile.id,
                                permissionId: id,
                              ),
                            ),
                            onGrantOne: (id) => _grantOne(id, profile.name),
                          ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _EmptyPermissions extends StatelessWidget {
  const _EmptyPermissions();

  @override
  Widget build(BuildContext context) {
    return Text(AppLocalizations.of(context).permissionsEmpty);
  }
}

class _GlobalPermissionTile extends StatelessWidget {
  const _GlobalPermissionTile({
    required this.record,
    required this.onGrant,
    required this.onRevoke,
  });

  final PermissionStatusRecord record;
  final VoidCallback onGrant;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = permissionDisplayName(record.id, l10n);
    final granted = record.granted;
    final narrow = narrowWindow(context);
    final action = granted
        ? IconButton(
            key: AppKeys.revokePermission(record.id),
            tooltip: l10n.revokePermission(name),
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: onRevoke,
          )
        : FilledButton.tonal(
            key: AppKeys.grantPermission(record.id),
            onPressed: onGrant,
            child: Text(l10n.permissionGrantAction),
          );
    return ListTile(
      key: AppKeys.globalPermissionRow(record.id),
      leading: narrow
          ? null
          : Icon(
              granted
                  ? Icons.verified_user_outlined
                  : Icons.gpp_maybe_outlined,
            ),
      title: Text(name),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (record.id == SourcePermissionIds.network)
            Text(l10n.permissionAllowNetworkBody),
          Text(granted ? l10n.permissionGranted : l10n.permissionPending),
          if (narrow)
            Align(alignment: AlignmentDirectional.centerStart, child: action),
        ],
      ),
      trailing: narrow ? null : action,
    );
  }
}

class _SourcePermissionGroup extends StatelessWidget {
  const _SourcePermissionGroup({
    required this.profile,
    required this.grants,
    required this.onGrantAll,
    required this.onRevoke,
    required this.onGrantOne,
  });

  final SourcePermissionProfile profile;
  final SourcePermissionGrantStore grants;
  final VoidCallback onGrantAll;
  final ValueChanged<String> onRevoke;
  final ValueChanged<String> onGrantOne;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final pending = profile.pending(grants);
    final narrow = narrowWindow(context);
    final grantAllButton = pending.isEmpty
        ? null
        : TextButton(
            key: AppKeys.sourceGrantAll(profile.id),
            onPressed: onGrantAll,
            child: Text(l10n.grantAll),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        key: AppKeys.providerRow(profile.id),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ListTile(
              title: Text(profile.name, style: theme.textTheme.titleMedium),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    profile.builtin
                        ? l10n.sourceKindBuiltin
                        : l10n.sourceKindExtra,
                  ),
                  if (narrow && grantAllButton != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: grantAllButton,
                    ),
                ],
              ),
              trailing: narrow ? null : grantAllButton,
            ),
            for (final id in profile.requested) ...<Widget>[
              const Divider(height: 1, indent: 16),
              Builder(
                builder: (context) {
                  final granted = grants.isSourceGranted(
                    sourceId: profile.id,
                    id: id,
                  );
                  final name = permissionDisplayName(id, l10n);
                  final action = granted
                      ? IconButton(
                          key: AppKeys.revokeSourcePermission(profile.id, id),
                          tooltip: l10n.revokePermission(name),
                          icon: const Icon(Icons.close),
                          onPressed: () => onRevoke(id),
                        )
                      : TextButton(
                          key: AppKeys.grantPermission(id),
                          onPressed: () => onGrantOne(id),
                          child: Text(l10n.permissionGrantAction),
                        );
                  return ListTile(
                    dense: true,
                    leading: narrow
                        ? null
                        : Icon(
                            granted
                                ? Icons.check_circle_outline
                                : Icons.radio_button_unchecked,
                            size: 20,
                          ),
                    title: Text(name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          granted
                              ? l10n.permissionGranted
                              : l10n.permissionPending,
                        ),
                        if (narrow)
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: action,
                          ),
                      ],
                    ),
                    trailing: narrow ? null : action,
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
