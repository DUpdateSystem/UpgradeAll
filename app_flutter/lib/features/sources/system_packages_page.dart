import 'package:material_ui/material_ui.dart';

import '../../data/system_packages_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/package_platform.dart';
import '../../shared/source_platform.dart';
import '../../shared/user_facing_error.dart';

enum _SearchScope { installed, all }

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
  final TextEditingController _searchController = TextEditingController();
  List<SystemPackageManagerInfo> _managers = const <SystemPackageManagerInfo>[];
  List<SystemPackage> _packages = const <SystemPackage>[];
  List<SystemPackage> _searchResults = const <SystemPackage>[];
  SystemPackageManager? _selected;
  String? _platform;
  bool _platformChosen = false;
  String _query = '';
  _SearchScope _searchScope = _SearchScope.installed;
  bool _updatesOnly = false;
  bool _loading = true;
  bool _searching = false;
  bool _busy = false;
  bool _confirming = false;
  String? _error;
  String? _notice;
  int _generation = 0;
  int _searchGeneration = 0;

  @override
  void initState() {
    super.initState();
    final platform = defaultPlatformFilter();
    _platform = kSystemPackagePlatforms.contains(platform) ? platform : null;
    final initial = widget.initialManager;
    if (initial != null &&
        _platform != null &&
        !initial.platforms.contains(_platform!)) {
      // Keep an explicitly requested manager visible.
      _platform = initial.platforms
          .where(kSystemPackagePlatforms.contains)
          .firstOrNull;
    }
    _loadManagers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      final visible = _visibleManagers;
      final preferred =
          _selected ?? (_platformChosen ? null : widget.initialManager);
      final next =
          (visible.any((m) => m.manager == preferred) ? preferred : null) ??
          visible.where((m) => m.available).map((m) => m.manager).firstOrNull ??
          (_platform == null ? null : visible.firstOrNull?.manager);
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
      _searchResults = const <SystemPackage>[];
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
      if (_searchScope == _SearchScope.all && _query.trim().isNotEmpty) {
        await _runSearch(manager, _query);
      }
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  Future<void> _runSearch(SystemPackageManager manager, String query) async {
    final trimmed = query.trim();
    final generation = ++_searchGeneration;
    if (trimmed.isEmpty) {
      setState(() {
        _searchResults = const <SystemPackage>[];
        _searching = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await widget.client.search(manager, trimmed);
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _searchResults = results;
        _searching = false;
      });
    } catch (e) {
      if (!mounted || generation != _searchGeneration) return;
      setState(() {
        _searching = false;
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
      _platformChosen = true;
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
        _searchResults = const <SystemPackage>[];
        _loading = false;
        _error = null;
      });
    }
  }

  Future<void> _refreshMetadata(SystemPackageManager manager) async {
    final l10n = AppLocalizations.of(context);
    final label = systemPackageManagerLabel(manager, l10n);
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final command = await widget.client.planRefresh(manager);
      if (!mounted) return;
      setState(() => _confirming = true);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.syspkgRefreshConfirmTitle(label)),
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
              child: Text(l10n.syspkgRefreshMetadata),
            ),
          ],
        ),
      );
      if (!mounted) return;
      setState(() => _confirming = false);
      if (confirmed != true) return;
      final result = await widget.client.refresh(manager);
      if (!mounted) return;
      final details = result.stderr.trim().isNotEmpty
          ? result.stderr.trim()
          : result.stdout.trim();
      final message = result.ok
          ? (result.escalatedWith == 'none'
                ? l10n.syspkgRefreshSuccess(label)
                : l10n.syspkgRefreshSuccessElevated(
                    label,
                    result.escalatedWith,
                  ))
          : details.isEmpty
          ? l10n.syspkgRefreshFailed(label)
          : '${l10n.syspkgRefreshFailed(label)}\n$details';
      setState(() => _notice = message);
      if (result.ok) await _loadPackages(manager);
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = describeRawErrorText('$e', l10n));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _confirming = false;
        });
      }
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
      if (!mounted) return;
      setState(() => _confirming = false);
      if (confirmed != true) return;
      final result = await widget.client.execute(
        manager,
        package,
        upgrade: upgrade,
        scope: scope,
      );
      if (!mounted) return;
      final details = result.stderr.trim().isNotEmpty
          ? result.stderr.trim()
          : result.stdout.trim();
      final message = result.ok
          ? (result.escalatedWith == 'none'
                ? l10n.syspkgSuccess(package)
                : l10n.syspkgSuccessElevated(package, result.escalatedWith))
          : details.isEmpty
          ? l10n.syspkgFailed(package)
          : '${l10n.syspkgFailed(package)}\n$details';
      setState(() => _notice = message);
      if (result.ok) await _loadPackages(manager);
    } catch (e) {
      if (!mounted) return;
      setState(() => _notice = describeRawErrorText('$e', l10n));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _confirming = false;
        });
      }
    }
  }

  Future<void> _promptInstall(SystemPackageManager manager) async {
    final choice = await showDialog<(String, String?)>(
      context: context,
      builder: (context) => _InstallDialog(manager: manager),
    );
    if (choice == null || !mounted) return;
    await _run(manager, choice.$1, upgrade: false, scope: choice.$2);
  }

  List<SystemPackage> get _filteredInstalled {
    final q = _query.trim().toLowerCase();
    return <SystemPackage>[
      for (final p in _packages)
        if ((!_updatesOnly || p.updateAvailable) &&
            (q.isEmpty ||
                p.name.toLowerCase().contains(q) ||
                (p.description?.toLowerCase().contains(q) ?? false)))
          p,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = _selected;
    final info = _managers.where((m) => m.manager == selected).firstOrNull;
    final visible = _searchScope == _SearchScope.installed
        ? _filteredInstalled
        : _searchResults;

    return Scaffold(
      appBar: AppBar(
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
                      focusColor: Colors.transparent,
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
                          : (value) {
                              FocusManager.instance.primaryFocus?.unfocus();
                              _setPlatform(
                                value == null || value.isEmpty ? null : value,
                              );
                            },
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
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            OutlinedButton.icon(
                              key: const Key('syspkg_refresh'),
                              onPressed: _busy || _loading
                                  ? null
                                  : () => _refreshMetadata(selected),
                              icon: const Icon(Icons.sync),
                              label: Text(l10n.syspkgRefreshMetadata),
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
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SegmentedButton<_SearchScope>(
                        key: const Key('syspkg_search_scope'),
                        segments: <ButtonSegment<_SearchScope>>[
                          ButtonSegment<_SearchScope>(
                            value: _SearchScope.installed,
                            label: Text(l10n.syspkgScopeInstalled),
                          ),
                          ButtonSegment<_SearchScope>(
                            value: _SearchScope.all,
                            label: Text(l10n.syspkgScopeAll),
                          ),
                        ],
                        selected: <_SearchScope>{_searchScope},
                        onSelectionChanged: (values) {
                          final nextScope = values.first;
                          setState(() {
                            _searchScope = nextScope;
                            _error = null;
                          });
                          if (nextScope == _SearchScope.all &&
                              _query.trim().isNotEmpty) {
                            _runSearch(selected, _query);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      key: const Key('syspkg_search'),
                      controller: _searchController,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: _searchScope == _SearchScope.installed
                            ? l10n.syspkgSearch
                            : l10n.syspkgSearchAll,
                        suffixIcon: _searchScope == _SearchScope.all
                            ? IconButton(
                                key: const Key('syspkg_search_submit'),
                                tooltip: l10n.syspkgSearchAll,
                                icon: const Icon(Icons.arrow_forward),
                                onPressed: _searching || _query.trim().isEmpty
                                    ? null
                                    : () => _runSearch(selected, _query),
                              )
                            : null,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                      onSubmitted: (value) {
                        if (_searchScope == _SearchScope.all) {
                          _runSearch(selected, value);
                        }
                      },
                    ),
                    if (_searchScope == _SearchScope.installed) ...<Widget>[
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
                  ],
                  if (_loading || _searching) ...<Widget>[
                    const SizedBox(height: 24),
                    const Center(child: CircularProgressIndicator()),
                  ] else if (_error != null) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(describeRawErrorText(_error!, l10n)),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => selected == null
                            ? _loadManagers()
                            : _searchScope == _SearchScope.all
                            ? _runSearch(selected, _query)
                            : _loadPackages(selected),
                        child: Text(l10n.retry),
                      ),
                    ),
                  ] else if (selected == null) ...<Widget>[
                    const SizedBox(height: 24),
                    Text(l10n.syspkgNoManagers),
                  ] else if (_searchScope == _SearchScope.all &&
                      _query.trim().isEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Text(l10n.syspkgSearchAllPrompt),
                  ] else if (visible.isEmpty) ...<Widget>[
                    const SizedBox(height: 24),
                    Text(l10n.syspkgEmpty),
                  ],
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: (_loading || _searching || _error != null)
                ? 0
                : visible.length,
            itemBuilder: (context, index) {
              final p = visible[index];
              final id = '${p.manager.id}_${p.scope}_${p.name}';
              final version = p.updateAvailable && p.candidateVersion != null
                  ? l10n.syspkgVersionUpdate(p.version, p.candidateVersion!)
                  : p.installed
                  ? l10n.syspkgInstalledVersion(p.version)
                  : p.version;
              Widget? trailing;
              if (p.canUpgrade) {
                trailing = TextButton(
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
                );
              } else if (!p.installed) {
                trailing = TextButton(
                  key: Key('syspkg_install_result_$id'),
                  onPressed: _busy
                      ? null
                      : () => _run(p.manager, p.upgradeTarget, upgrade: false),
                  child: Text(l10n.syspkgInstall),
                );
              } else if (_searchScope == _SearchScope.all) {
                trailing = Text(
                  l10n.syspkgInstalledBadge,
                  style: theme.textTheme.labelMedium,
                );
              }
              return ListTile(
                key: Key('syspkg_package_$id'),
                title: Text(p.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (version.isNotEmpty) Text(version),
                    if (p.description != null && p.description!.isNotEmpty)
                      Text(
                        p.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    if (p.installed)
                      Text(
                        p.scope == 'user'
                            ? l10n.syspkgScopeUser
                            : l10n.syspkgScopeSystem,
                      ),
                  ],
                ),
                trailing: trailing,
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
