import 'package:material_ui/material_ui.dart';

import '../../data/system_packages_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/package_platform.dart';
import '../../shared/page_layout.dart';
import '../../shared/user_facing_error.dart';

class SystemPackagesPage extends StatefulWidget {
  const SystemPackagesPage({
    super.key,
    required this.client,
    this.initialManager,
  });
  final SystemPackagesRpcClient client;
  final SystemPackageManager? initialManager;

  @override
  State<SystemPackagesPage> createState() => _SystemPackagesPageState();
}

class _SystemPackagesPageState extends State<SystemPackagesPage> {
  List<SystemPackageManagerInfo> _managers = const <SystemPackageManagerInfo>[];
  List<SystemPackage> _packages = const <SystemPackage>[];
  SystemPackageManager? _selected;
  String? _platform;
  String _query = '';
  bool _updatesOnly = false;
  bool _loading = true;
  bool _busy = false;
  bool _confirming = false;
  String? _error;
  String? _notice;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _loadManagers();
  }

  Future<void> _loadManagers() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final managers = await widget.client.managers();
      if (!mounted || generation != _generation) return;
      setState(() => _managers = managers);
      final next =
          widget.initialManager ??
          managers.where((m) => m.available).map((m) => m.manager).firstOrNull;
      if (next != null) {
        await _loadPackages(next);
      } else {
        setState(() => _loading = false);
      }
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _loadPackages(SystemPackageManager manager) async {
    final generation = ++_generation;
    setState(() {
      _selected = manager;
      _packages = const <SystemPackage>[];
      _loading = true;
      _error = null;
    });
    try {
      final packages = await widget.client.installed(manager);
      if (!mounted || generation != _generation) return;
      packages.sort((a, b) {
        if (a.updateAvailable != b.updateAvailable) {
          return a.updateAvailable ? -1 : 1;
        }
        return a.name.compareTo(b.name);
      });
      setState(() {
        _packages = packages;
        _loading = false;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  List<SystemPackageManagerInfo> get _visibleManagers =>
      <SystemPackageManagerInfo>[
        for (final info in _managers)
          if (_platform == null || info.platforms.contains(_platform)) info,
      ];

  Future<void> _setPlatform(String? platform) async {
    setState(() {
      _platform = platform;
      _notice = null;
    });
    final visible = _visibleManagers;
    if (visible.any((m) => m.manager == _selected)) return;
    final next =
        visible.where((m) => m.available).firstOrNull ?? visible.firstOrNull;
    if (next != null) {
      await _loadPackages(next.manager);
    } else {
      ++_generation;
      setState(() {
        _selected = null;
        _packages = const <SystemPackage>[];
        _loading = false;
        _error = null;
      });
    }
  }

  Future<void> _run(
    SystemPackageManager manager,
    String package, {
    required bool upgrade,
    String? scope,
  }) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final command = await widget.client.plan(
        manager,
        package,
        upgrade: upgrade,
        scope: scope,
      );
      if (!mounted) return;
      setState(() => _confirming = true);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            upgrade
                ? l10n.syspkgUpgradePackage(package)
                : l10n.syspkgInstallPackage(package),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SelectableText(command.join(' ')),
              const SizedBox(height: 12),
              Text(l10n.syspkgPermissionNotice),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('syspkg_confirm'),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(upgrade ? l10n.syspkgUpgrade : l10n.syspkgInstall),
            ),
          ],
        ),
      );
      if (mounted) setState(() => _confirming = false);
      if (confirmed != true || !mounted) return;
      final result = await widget.client.execute(
        manager,
        package,
        upgrade: upgrade,
        scope: scope,
      );
      if (!mounted) return;
      String notice;
      if (!result.ok) {
        final detail = result.stderr.trim().isNotEmpty
            ? result.stderr.trim()
            : result.stdout.trim();
        notice = [
          l10n.syspkgFailed(package),
          if (detail.isNotEmpty) detail,
        ].join('\n');
      } else if (result.escalatedWith != 'none') {
        notice = l10n.syspkgSuccessElevated(package, result.escalatedWith);
      } else {
        notice = l10n.syspkgSuccess(package);
      }
      setState(() => _notice = notice);
      if (result.ok) {
        try {
          final managers = await widget.client.managers();
          if (mounted) setState(() => _managers = managers);
        } catch (_) {
          // Reloading the inventory below reports any connection error.
        }
        if (mounted) await _loadPackages(manager);
      }
    } catch (e) {
      if (mounted) {
        final detail = describeRawErrorText('$e', l10n);
        setState(
          () => _notice = [l10n.syspkgFailed(package), detail].join('\n'),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _promptInstall(SystemPackageManager manager) async {
    final answer = await showDialog<(String, String?)>(
      context: context,
      builder: (context) => _InstallDialog(manager: manager),
    );
    if (answer == null || !mounted) return;
    await _run(manager, answer.$1, upgrade: false, scope: answer.$2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = _selected;
    final info = _managers.where((m) => m.manager == selected).firstOrNull;
    final q = _query.trim().toLowerCase();
    final packages = _packages
        .where((p) {
          if (_updatesOnly && !p.updateAvailable) return false;
          return q.isEmpty ||
              p.name.toLowerCase().contains(q) ||
              (p.description?.toLowerCase().contains(q) ?? false);
        })
        .toList(growable: false);

    return Scaffold(
      appBar: PageAppBar(
        title: Text(l10n.syspkgTitle),
        actions: <Widget>[
          IconButton(
            key: const Key('syspkg_check_updates'),
            tooltip: l10n.syspkgCheckUpdates,
            icon: const Icon(Icons.refresh),
            onPressed: _loading || _busy
                ? null
                : () => selected == null
                      ? _loadManagers()
                      : _loadPackages(selected),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(l10n.syspkgDescription),
                  const SizedBox(height: 12),
                  if (_managers.isNotEmpty)
                    DropdownButton<String>(
                      key: const Key('syspkg_platform_filter'),
                      isExpanded: true,
                      value: _platform ?? '',
                      items: <DropdownMenuItem<String>>[
                        DropdownMenuItem<String>(
                          value: '',
                          child: Text(l10n.syspkgAllPlatforms),
                        ),
                        for (final platform in kSystemPackagePlatforms)
                          DropdownMenuItem<String>(
                            value: platform,
                            child: Text(platformTagLabel(platform, l10n)),
                          ),
                      ],
                      onChanged: _busy
                          ? null
                          : (value) => _setPlatform(
                              value == null || value.isEmpty ? null : value,
                            ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final m in _visibleManagers)
                        ChoiceChip(
                          key: Key('syspkg_manager_${m.manager.id}'),
                          avatar: m.available
                              ? const Icon(Icons.check_circle_outline, size: 18)
                              : null,
                          label: Text(
                            systemPackageManagerLabel(m.manager, l10n),
                          ),
                          tooltip: m.available
                              ? l10n.syspkgDetected
                              : l10n.syspkgNotDetected,
                          selected: m.manager == selected,
                          onSelected: _busy
                              ? null
                              : (_) {
                                  setState(() => _notice = null);
                                  _loadPackages(m.manager);
                                },
                        ),
                    ],
                  ),
                  if (_notice != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SelectableText(
                          _notice!,
                          key: const Key('syspkg_notice'),
                        ),
                      ),
                    ),
                  ],
                  if (_busy && !_confirming) ...<Widget>[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(),
                  ],
                  if (selected != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          '${systemPackageManagerLabel(selected, l10n)} · ${platformLabels(info?.platforms ?? selected.platforms, l10n)}',
                          style: theme.textTheme.titleMedium,
                        ),
                        FilledButton.tonalIcon(
                          key: const Key('syspkg_install'),
                          onPressed: _busy || _loading
                              ? null
                              : () => _promptInstall(selected),
                          icon: const Icon(Icons.add),
                          label: Text(l10n.syspkgInstall),
                        ),
                      ],
                    ),
                    if (info != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        info.available
                            ? l10n.syspkgDetected
                            : l10n.syspkgNotDetected,
                        style: theme.textTheme.bodySmall,
                      ),
                      for (final path in info.dbPaths)
                        Text(path, style: theme.textTheme.bodySmall),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('syspkg_search'),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: l10n.syspkgSearch,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FilterChip(
                        key: const Key('syspkg_updates_only'),
                        label: Text(l10n.syspkgUpdatesOnly),
                        selected: _updatesOnly,
                        onSelected: (value) =>
                            setState(() => _updatesOnly = value),
                      ),
                    ),
                  ],
                  if (_loading) ...<Widget>[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
                  ] else if (_error != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(describeRawErrorText(_error!, l10n)),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: _busy
                            ? null
                            : () => selected == null
                                  ? _loadManagers()
                                  : _loadPackages(selected),
                        child: Text(l10n.retry),
                      ),
                    ),
                  ] else if (packages.isEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      selected == null
                          ? l10n.syspkgNoManagers
                          : l10n.syspkgEmpty,
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: packages.length,
            itemBuilder: (context, index) {
              final p = packages[index];
              final id = [p.manager.id, p.scope, p.name].join('_');
              final version = p.updateAvailable && p.candidateVersion != null
                  ? l10n.syspkgVersionUpdate(p.version, p.candidateVersion!)
                  : l10n.syspkgInstalledVersion(p.version);
              return ListTile(
                key: Key('syspkg_package_$id'),
                title: Text(p.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(version),
                    if (p.description != null && p.description!.isNotEmpty)
                      Text(
                        p.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    Text(
                      p.scope == 'user'
                          ? l10n.syspkgScopeUser
                          : l10n.syspkgScopeSystem,
                    ),
                  ],
                ),
                trailing: p.canUpgrade
                    ? TextButton(
                        key: Key('syspkg_upgrade_$id'),
                        onPressed: _busy
                            ? null
                            : () => _run(
                                p.manager,
                                p.upgradeTarget,
                                upgrade: true,
                                scope: p.scope,
                              ),
                        child: Text(l10n.syspkgUpgrade),
                      )
                    : null,
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _InstallDialog extends StatefulWidget {
  const _InstallDialog({required this.manager});
  final SystemPackageManager manager;

  @override
  State<_InstallDialog> createState() => _InstallDialogState();
}

class _InstallDialogState extends State<_InstallDialog> {
  final TextEditingController _controller = TextEditingController();
  String _scope = 'user';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _scoped =>
      widget.manager == SystemPackageManager.flatpak ||
      widget.manager == SystemPackageManager.appman;

  void _submit() {
    final value = _controller.text.trim();
    if (value.isNotEmpty) {
      Navigator.of(
        context,
      ).pop<(String, String?)>((value, _scoped ? _scope : null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(systemPackageManagerLabel(widget.manager, l10n)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            key: const Key('syspkg_install_name'),
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.syspkgPackageName,
              hintText: widget.manager == SystemPackageManager.freebsdPorts
                  ? 'editors/vim'
                  : null,
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          if (_scoped) ...<Widget>[
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'user',
                  label: Text(l10n.syspkgScopeUser),
                ),
                ButtonSegment<String>(
                  value: 'system',
                  label: Text(l10n.syspkgScopeSystem),
                ),
              ],
              selected: <String>{_scope},
              onSelectionChanged: (values) =>
                  setState(() => _scope = values.first),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('syspkg_install_next'),
          onPressed: _controller.text.trim().isEmpty ? null : _submit,
          child: Text(l10n.syspkgInstall),
        ),
      ],
    );
  }
}

String systemPackageManagerLabel(
  SystemPackageManager manager,
  AppLocalizations l10n,
) => switch (manager) {
  SystemPackageManager.freebsdPorts => l10n.syspkgFreeBsdPorts,
  _ => manager.label,
};
