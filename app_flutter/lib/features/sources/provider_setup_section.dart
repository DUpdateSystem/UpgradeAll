import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import 'permission_grant_sheet.dart';
import '../../data/host_bridge_client.dart';
import '../../data/provider_setup_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/source_category.dart';
import '../../shared/source_platform.dart';
import '../../shared/window_size.dart';
import 'provider_setup_sheet.dart';
import 'token_scopes_dialog.dart';

const int _kMaxAutoActionHops = 2;

/// Displays every provider returned by `provider.setup.list` identically —
/// both official built-in modules and third-party Lua setup scripts — with
/// privacy badges, status badges, capabilities, mode selector, one-tap
/// anonymous quick-start, and reset.
class ProviderSetupSection extends StatefulWidget {
  const ProviderSetupSection({
    super.key,
    required this.client,
    this.hostBridge = const MethodChannelHostBridgeClient(),
    this.compact = false,
    this.onlyProviderId,
    this.onOpenProvider,
    this.platformResolver,
  });

  final ProviderSetupRpcClient client;
  final HostBridgeClient hostBridge;

  /// Compact grouped rows (one per provider) for the Sources overview.
  /// Tapping a row calls [onOpenProvider].
  final bool compact;

  /// Show only this provider (used by the provider detail page).
  final String? onlyProviderId;

  final ValueChanged<SetupDescriptor>? onOpenProvider;

  /// Overrides detection of the running platform.
  final HostPlatformResolver? platformResolver;

  @override
  State<ProviderSetupSection> createState() => ProviderSetupSectionState();
}

class ProviderSetupSectionState extends State<ProviderSetupSection>
    with AutomaticKeepAliveClientMixin {
  List<SetupDescriptor> _descriptors = const <SetupDescriptor>[];
  final Map<String, SetupStatus> _statuses = <String, SetupStatus>{};
  final Map<String, String> _selectedModes = <String, String>{};
  final Set<String> _busyProviders = <String>{};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Re-reads providers and statuses (after returning from a detail page).
  Future<void> reload() => _load();

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final providers = await widget.client.list();
      final statuses = await Future.wait<SetupStatus?>(
        providers.map((p) async {
          try {
            return await widget.client.status(p.providerId);
          } catch (_) {
            return null;
          }
        }),
      );
      if (!mounted) return;
      setState(() {
        _descriptors = providers;
        _statuses.clear();
        for (var i = 0; i < providers.length; i++) {
          final status = statuses[i];
          if (status != null) {
            _statuses[providers[i].providerId] = status;
          }
          _selectedModes.putIfAbsent(
            providers[i].providerId,
            () => status?.activeMode ?? providers[i].preferredMode?.id ?? '',
          );
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = '$error';
        _loading = false;
      });
    }
  }

  Future<void> _refreshOne(String providerId) async {
    try {
      final status = await widget.client.status(providerId);
      if (!mounted) return;
      setState(() {
        _statuses[providerId] = status;
        if (status.activeMode != null) {
          _selectedModes[providerId] = status.activeMode!;
        }
      });
    } catch (_) {}
  }

  Future<void> _quickStart(
    SetupDescriptor descriptor,
    SetupModeDescriptor mode,
  ) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busyProviders.add(descriptor.providerId));
    try {
      var transition = await widget.client.start(
        descriptor.providerId,
        mode: mode.id,
      );
      var hops = 0;
      while (transition.step is AutoActionSetupStep &&
          transition.sessionId != null &&
          hops < _kMaxAutoActionHops) {
        final auto = transition.step as AutoActionSetupStep;
        transition = await widget.client.submit(
          transition.sessionId!,
          <String, Object?>{'action': auto.actionId},
        );
        hops++;
      }
      if (!mounted) return;
      setState(() {
        _statuses[descriptor.providerId] = transition.status;
        if (transition.status.activeMode != null) {
          _selectedModes[descriptor.providerId] = transition.status.activeMode!;
        }
      });
      if (transition.step is DoneSetupStep) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.setupQuickStartDone(descriptor.displayName)),
          ),
        );
      } else {
        // Flow needs user interaction or hit an error: open unified step sheet.
        final updated = await showProviderSetupSheet(
          context,
          client: widget.client,
          descriptor: descriptor,
          hostBridge: widget.hostBridge,
          initialMode: mode.id,
          initialTransition: transition,
        );
        if (updated != null && mounted) {
          setState(() => _statuses[descriptor.providerId] = updated);
        } else {
          await _refreshOne(descriptor.providerId);
        }
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyProviders.remove(descriptor.providerId));
      }
    }
  }

  Future<void> _openSheet(SetupDescriptor descriptor, String modeId) async {
    final updated = await showProviderSetupSheet(
      context,
      client: widget.client,
      descriptor: descriptor,
      hostBridge: widget.hostBridge,
      initialMode: modeId.isEmpty ? null : modeId,
    );
    if (!mounted) return;
    if (updated != null) {
      setState(() {
        _statuses[descriptor.providerId] = updated;
        if (updated.activeMode != null) {
          _selectedModes[descriptor.providerId] = updated.activeMode!;
        }
      });
    } else {
      await _refreshOne(descriptor.providerId);
    }
  }

  Future<void> _reset(SetupDescriptor descriptor) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.restart_alt),
        title: Text(l10n.setupResetConfirmTitle(descriptor.displayName)),
        content: Text(l10n.setupResetConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.setupReset),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busyProviders.add(descriptor.providerId));
    try {
      final result = await widget.client.reset(descriptor.providerId);
      if (!mounted) return;
      setState(() {
        _statuses[descriptor.providerId] = result.status;
        _selectedModes[descriptor.providerId] =
            descriptor.preferredMode?.id ?? '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.setupResetDone(descriptor.displayName))),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyProviders.remove(descriptor.providerId));
      }
    }
  }

  /// ADR-0015 permission source id for a setup provider id.
  static String permissionSourceIdFor(String providerId) =>
      providerId == 'izzyondroid' ? 'fdroid:izzyondroid' : providerId;

  SourcePermissionGrantStore? get _grants =>
      context.dependOnInheritedWidgetOfExactType<AppServices>()?.grants;

  SourcePermissionProfile? _permissionProfile(String providerId) =>
      _grants?.profileFor(permissionSourceIdFor(providerId));

  int _pendingPermissionCount(String providerId) {
    final grants = _grants;
    if (grants == null) return 0;
    return _permissionProfile(providerId)?.pending(grants).length ?? 0;
  }

  Future<void> _reviewPermissions(String providerId) async {
    final grants = _grants;
    if (grants == null) return;
    final profile = _permissionProfile(providerId);
    if (profile == null) return;
    final lines = grants.pendingForProfiles(<SourcePermissionProfile>[profile]);
    if (lines.isEmpty) {
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                title: Text(profile.name),
                subtitle: Text(
                  AppLocalizations.of(context).setupPermissionsGranted,
                ),
              ),
              for (final id in profile.requested)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(
                    permissionDisplayName(id, AppLocalizations.of(context)),
                  ),
                ),
            ],
          ),
        ),
      );
      return;
    }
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
    if (mounted) setState(() {});
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Keep alive while scrolled off a lazy list.
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      key: AppKeys.providerSetupSection,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.onlyProviderId == null)
          SectionHeader(
            l10n.setupSectionTitle,
            trailing: IconButton(
              tooltip: l10n.setupRefresh,
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ),
        if (widget.onlyProviderId == null && !widget.compact)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l10n.setupSectionBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        if (_loading)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: scheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  l10n.setupLoadFailed(userFacingDetail(l10n, _error!)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          )
        else if (_descriptors.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.setupEmpty),
              ),
            ),
          )
        else if (widget.compact)
          _buildCategorizedCompactList(context, l10n)
        else
          Column(
            key: AppKeys.providerSetupList,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final descriptor in _descriptors)
                if (widget.onlyProviderId == null ||
                    descriptor.providerId == widget.onlyProviderId)
                  _ProviderSetupCard(
                    descriptor: descriptor,
                    showName: widget.onlyProviderId == null,
                    status: _statuses[descriptor.providerId],
                    selectedModeId:
                        _selectedModes[descriptor.providerId] ??
                        descriptor.preferredMode?.id ??
                        '',
                    busy: _busyProviders.contains(descriptor.providerId),
                    onSelectMode: (modeId) => setState(
                      () => _selectedModes[descriptor.providerId] = modeId,
                    ),
                    onQuickStart: (mode) => _quickStart(descriptor, mode),
                    onConfigure: (modeId) => _openSheet(descriptor, modeId),
                    onReset: () => _reset(descriptor),
                    permissionProfile: _permissionProfile(
                      descriptor.providerId,
                    ),
                    pendingPermissions: _pendingPermissionCount(
                      descriptor.providerId,
                    ),
                    onReviewPermissions: () =>
                        _reviewPermissions(descriptor.providerId),
                  ),
            ],
          ),
      ],
    );
  }

  Widget _providerRow(SetupDescriptor descriptor) => _ProviderSetupRow(
    descriptor: descriptor,
    status: _statuses[descriptor.providerId],
    pendingPermissions: _pendingPermissionCount(descriptor.providerId),
    onTap: widget.onOpenProvider == null
        ? null
        : () => widget.onOpenProvider!(descriptor),
  );

  Widget _buildCategorizedCompactList(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final current = widget.platformResolver != null
        ? widget.platformResolver!()
        : resolveHostPlatform();
    final compatible = _descriptors
        .where((d) => sourceSupportsPlatform(sourcePlatformsOf(d), current))
        .toList(growable: false);
    final appStores = compatible
        .where((d) => classifySourceGroup(d.providerId) == SourceGroup.appStore)
        .toList(growable: false);
    final codeHosting = compatible
        .where(
          (d) => classifySourceGroup(d.providerId) == SourceGroup.codeHosting,
        )
        .toList(growable: false);

    // Group incompatible sources by their platform set so that a source
    // serving several other platforms is shown only once.
    final others = <String, List<SetupDescriptor>>{};
    final otherPlatforms = <String, List<String>>{};
    final order = <String>[
      ...kSourcePlatforms,
      for (final d in _descriptors) ...sourcePlatformsOf(d),
    ];
    final incompatible =
        _descriptors
            .where(
              (d) => !sourceSupportsPlatform(sourcePlatformsOf(d), current),
            )
            .toList()
          ..sort((a, b) {
            final pa = sourcePlatformsOf(a);
            final pb = sourcePlatformsOf(b);
            final ca = order.indexOf(pa.first);
            final cb = order.indexOf(pb.first);
            return ca.compareTo(cb);
          });
    for (final d in incompatible) {
      final platforms = sourcePlatformsOf(d);
      final key = platforms.join('_');
      otherPlatforms[key] = platforms;
      others.putIfAbsent(key, () => <SetupDescriptor>[]).add(d);
    }

    final currentContent = <Widget>[
      if (appStores.isNotEmpty) ...<Widget>[
        SectionHeader(
          l10n.sourceGroupAppStores,
          key: AppKeys.sourcesGroupAppStores,
        ),
        GroupedCard(
          children: <Widget>[
            for (final descriptor in appStores) _providerRow(descriptor),
          ],
        ),
      ],
      if (codeHosting.isNotEmpty) ...<Widget>[
        SectionHeader(
          l10n.sourceGroupCodeHosting,
          key: AppKeys.sourcesGroupCodeHosting,
        ),
        GroupedCard(
          children: <Widget>[
            for (final descriptor in codeHosting) _providerRow(descriptor),
          ],
        ),
      ],
    ];

    return Column(
      key: AppKeys.providerSetupList,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (currentContent.isNotEmpty)
          ExpansionTile(
            key: ValueKey<String>('sources.platform.current.$current'),
            initiallyExpanded: true,
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              current == null
                  ? l10n.sourcesAllPlatforms
                  : l10n.sourcesPlatformGroup(
                      sourcePlatformLabel(current),
                      compatible.length,
                    ),
            ),
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: currentContent,
              ),
            ],
          ),
        for (final entry in others.entries)
          ExpansionTile(
            key: ValueKey<String>('sources.platform.other.${entry.key}'),
            initiallyExpanded: false,
            shape: const Border(),
            collapsedShape: const Border(),
            title: Text(
              l10n.sourcesPlatformGroup(
                otherPlatforms[entry.key]!.map(sourcePlatformLabel).join(' / '),
                entry.value.length,
              ),
            ),
            children: <Widget>[
              GroupedCard(
                children: <Widget>[
                  for (final descriptor in entry.value)
                    _providerRow(descriptor),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
      ],
    );
  }
}

class _ProviderSetupCard extends StatelessWidget {
  const _ProviderSetupCard({
    required this.descriptor,
    required this.showName,
    required this.status,
    required this.selectedModeId,
    required this.busy,
    required this.onSelectMode,
    required this.onQuickStart,
    required this.onConfigure,
    required this.onReset,
    this.permissionProfile,
    this.pendingPermissions = 0,
    this.onReviewPermissions,
  });

  final SetupDescriptor descriptor;

  /// False on the provider's own page, whose title is already the name.
  final bool showName;
  final SetupStatus? status;
  final String selectedModeId;
  final bool busy;
  final ValueChanged<String> onSelectMode;
  final ValueChanged<SetupModeDescriptor> onQuickStart;
  final ValueChanged<String> onConfigure;
  final VoidCallback onReset;
  final SourcePermissionProfile? permissionProfile;
  final int pendingPermissions;
  final VoidCallback? onReviewPermissions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final activeMode =
        descriptor.modeById(status?.activeMode) ??
        descriptor.modeById(selectedModeId) ??
        descriptor.preferredMode;
    final selectedMode =
        descriptor.modeById(selectedModeId) ?? descriptor.preferredMode;
    final privacy = activeMode == null
        ? null
        : setupPrivacyDisplay(activeMode.privacyLevel, l10n);
    final statusBadge = status == null
        ? null
        : setupStatusDisplay(status!.state, l10n);
    final capabilities = (status != null && status!.capabilities.isNotEmpty)
        ? status!.capabilities
        : (selectedMode?.capabilities ?? const <String>[]);
    final canQuickStart =
        selectedMode != null &&
        selectedMode.oneTap &&
        selectedMode.privacyLevel != SetupPrivacyLevel.account;
    final canReset =
        status != null &&
        (status!.activeMode != null ||
            status!.hasAnyStoredSecret ||
            status!.state == SetupStatusState.ready);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        key: AppKeys.providerSetupCard(descriptor.providerId),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (showName) ...<Widget>[
                Text(
                  descriptor.displayName,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
              ],
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  SourcePlatformTags(platforms: sourcePlatformsOf(descriptor)),
                  if (statusBadge != null)
                    StatusBadge(label: statusBadge.$1, tone: statusBadge.$2),
                  if (privacy != null)
                    StatusBadge(label: privacy.$1, tone: privacy.$2),
                ],
              ),
              if (status?.identityLabel != null ||
                  status?.retryAfterSecs != null) ...<Widget>[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    if (status?.identityLabel != null)
                      Text(
                        status!.identityLabel!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFamily: 'monospace',
                        ),
                      ),
                    if (status?.retryAfterSecs != null)
                      Text(
                        l10n.setupRetryAfter(status!.retryAfterSecs!),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                  ],
                ),
              ],
              if (status?.message != null &&
                  status!.message!.isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  status!.message!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (descriptor.modes.length > 1) ...<Widget>[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: <Widget>[
                    for (final mode in descriptor.modes)
                      ChoiceChip(
                        key: AppKeys.providerSetupModeChip(
                          descriptor.providerId,
                          mode.id,
                        ),
                        selected: selectedMode?.id == mode.id,
                        label: Text(
                          mode.recommended
                              ? '${mode.title} · ${l10n.setupRecommended}'
                              : mode.title,
                        ),
                        onSelected: busy ? null : (_) => onSelectMode(mode.id),
                      ),
                  ],
                ),
              ],
              if (selectedMode?.riskNote != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  selectedMode!.riskNote!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (capabilities.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final cap in capabilities)
                      StatusBadge(
                        label: setupCapabilityLabel(l10n, cap),
                        tone: StatusTone.neutral,
                      ),
                  ],
                ),
              ],
              if (permissionProfile != null) ...<Widget>[
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Icon(
                      pendingPermissions == 0
                          ? Icons.verified_user_outlined
                          : Icons.gpp_maybe_outlined,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        pendingPermissions == 0
                            ? l10n.setupPermissionsGranted
                            : l10n.setupPermissionsPending(pendingPermissions),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TextButton(
                      key: AppKeys.providerSetupPermissions(
                        descriptor.providerId,
                      ),
                      onPressed: onReviewPermissions,
                      child: Text(
                        pendingPermissions == 0
                            ? l10n.setupReviewPermissions
                            : l10n.grantAll,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (canQuickStart)
                    FilledButton.icon(
                      key: AppKeys.providerSetupQuickStart(
                        descriptor.providerId,
                      ),
                      onPressed: busy ? null : () => onQuickStart(selectedMode),
                      icon: busy
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.bolt, size: 18),
                      label: Text(l10n.setupQuickStart),
                    ),
                  OutlinedButton(
                    key: AppKeys.providerSetupConfigure(descriptor.providerId),
                    onPressed: busy
                        ? null
                        : () => onConfigure(selectedMode?.id ?? ''),
                    child: Text(
                      status?.state == SetupStatusState.ready
                          ? l10n.setupSwitchMode
                          : l10n.setupConfigure,
                    ),
                  ),
                  if ((descriptor.providerId == 'github' ||
                          descriptor.providerId == 'gitlab') &&
                      (status?.hasAnyStoredSecret ?? false))
                    OutlinedButton.icon(
                      key: AppKeys.providerCheckScopes(descriptor.providerId),
                      onPressed: busy
                          ? null
                          : () => showTokenScopesDialog(
                              context,
                              providerId: descriptor.providerId,
                            ),
                      icon: const Icon(Icons.verified_user_outlined, size: 18),
                      label: Text(l10n.tokenScopesCheckButton),
                    ),
                  if (canReset)
                    TextButton(
                      key: AppKeys.providerSetupReset(descriptor.providerId),
                      onPressed: busy ? null : onReset,
                      child: Text(l10n.setupReset),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One compact provider row on the Sources overview.
class _ProviderSetupRow extends StatelessWidget {
  const _ProviderSetupRow({
    required this.descriptor,
    required this.status,
    required this.pendingPermissions,
    required this.onTap,
  });

  final SetupDescriptor descriptor;
  final SetupStatus? status;
  final int pendingPermissions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final badge = status == null
        ? null
        : setupStatusDisplay(status!.state, l10n);
    final pending = pendingPermissions > 0
        ? l10n.setupPermissionsPending(pendingPermissions)
        : null;
    return ListTile(
      key: AppKeys.providerSetupRow(descriptor.providerId),
      leading: narrowWindow(context)
          ? null
          : const Icon(Icons.travel_explore_outlined),
      title: Text(descriptor.displayName),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SourcePlatformTags(platforms: sourcePlatformsOf(descriptor)),
            if (badge != null) StatusBadge(label: badge.$1, tone: badge.$2),
            if (pending != null) Text(pending),
          ],
        ),
      ),
      trailing: narrowWindow(context) ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
