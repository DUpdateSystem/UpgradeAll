import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../data/proposed_getter_api.dart';
import '../../app/navigation_history.dart';
import '../../app/services.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../data/appimage_rpc.dart';
import '../../data/system_packages_rpc.dart';
import '../sources/appimage_page.dart';
import '../sources/system_packages_page.dart';
import '../../data/provider_discover_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/repository_catalog.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/source_category.dart';
import '../../shared/source_platform.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../add_package/add_package_page.dart';
import '../autogen/autogen_url_parser.dart';
import '../autogen/forge_autogen_page.dart';
import '../autogen/installed_autogen_scan_page.dart';
import '../package_detail/package_detail_page.dart';
import '../sources/token_scopes_dialog.dart';

/// Fixed chip order; chips for other categories found in repositories follow.
const List<String> kDiscoverCategoryOrder = <String>[
  'github',
  'gitlab',
  'fdroid',
  'google_play',
  'coolapk',
  'izzyondroid',
  'magisk',
  'lsposed',
  'telegram',
  'homebrew',
  'winget',
  'scoop',
  'chocolatey',
  'msys2',
  'windows_apps',
  'macos_apps',
  'apt',
  'apk',
  'rpm',
  'emerge',
  'pacman',
  'aur',
  'xbps',
  'flatpak',
  'snap',
  'nix',
  'appman',
  'freebsd_pkg',
  'freebsd_ports',
];

String discoverCategoryLabel(String category, AppLocalizations l10n) =>
    switch (category) {
      'github' => 'GitHub',
      'google_play' => 'Google Play',
      'coolapk' => l10n.discoverCategoryCoolapk,
      'fdroid' => 'F-Droid',
      'izzyondroid' => 'IzzyOnDroid',
      'gitlab' => 'GitLab',
      'magisk' => 'Magisk',
      'lsposed' => 'LSPosed',
      'telegram' => 'Telegram Channel',
      'homebrew' => 'Homebrew',
      'winget' => 'WinGet',
      'scoop' => 'Scoop',
      'chocolatey' => 'Chocolatey',
      'msys2' => 'MSYS2',
      'windows_apps' => l10n.discoverCategoryWindowsApps,
      'macos_apps' => l10n.discoverCategoryMacosApps,
      'nodejs' => 'Node.js',
      _ when SystemPackageManager.tryParse(category) != null =>
        systemPackageManagerLabel(
          SystemPackageManager.tryParse(category)!,
          l10n,
        ),
      _ => category,
    };

/// Opens the Discover Apps screen with Back/Forward history support.
Future<void> openDiscoverPage(
  BuildContext context, {
  String initialQuery = '',
  String? initialCategory,
}) {
  return Navigator.of(context).push<void>(
    HistoryPageRoute<void>(
      builder: (_) => DiscoverPage(
        initialQuery: initialQuery,
        initialCategory: initialCategory,
      ),
    ),
  );
}

/// Unified Discover Apps page:
/// - Top-right button opens the Sources (`源`) management page.
/// - Search across configured stores OR paste a direct GitHub/GitLab/F-Droid URL.
/// - Sources act as app stores / discovery channels.
/// - GitHub & GitLab support PAT binding, localized "查看权限" (Check scopes),
///   and browsing/one-tap adding the user's Starred Repositories (`星标仓库`).
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({
    super.key,
    this.catalogSource,
    this.discoverClient,
    this.initialQuery = '',
    this.initialCategory,
    this.platformResolver,
  });

  final String initialQuery;
  final String? initialCategory;

  /// Test override for the repository package listing.
  final RepositoryCatalogSource? catalogSource;

  /// Test override for `provider.discover.*` RPC calls.
  final ProviderDiscoverRpcClient? discoverClient;

  /// Overrides detection of the running platform.
  final HostPlatformResolver? platformResolver;

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  RepositoryCatalog? _catalog;
  Map<String, String?> _tracked = <String, String?>{};
  OfficialRepositoryStatus? _official;
  bool _loading = true;
  bool _started = false;
  bool _addingOfficial = false;
  String? _error;
  String? _syncError;
  String _query = '';
  String? _category;
  SourceGroup? _sourceGroup;
  String? _selectedPlatform;
  Map<String, List<String>> _sourcePlatforms = const <String, List<String>>{};

  String get _platformFilter {
    if (_selectedPlatform != null) return _selectedPlatform!;
    return defaultPlatformFilter(widget.platformResolver);
  }

  bool _sourceMatches(String id) => sourceSupportsPlatform(
    platformsForSourceId(id, _sourcePlatforms),
    _platformFilter,
  );

  bool _entryMatches(RepositoryPackageEntry entry) => sourceSupportsPlatform(
    catalogPlatforms(entry, _sourcePlatforms),
    _platformFilter,
  );

  void _changePlatformFilter(String platform) {
    setState(() {
      _selectedPlatform = platform;
      if (_category != null && !_sourceMatches(_category!)) {
        _category = null;
      }
    });
  }

  Future<void> _loadSourcePlatforms() async {
    try {
      final client = providerSetupRpcClientFor(_getter);
      if (client == null) return;
      final providers = await client.list();
      if (!mounted) return;
      setState(() {
        _sourcePlatforms = <String, List<String>>{
          for (final provider in providers)
            provider.providerId.toLowerCase(): sourcePlatformsOf(provider),
        };
        if (_category != null && !_sourceMatches(_category!)) {
          _category = null;
        }
      });
    } catch (_) {
      // Older backends and adapters may not implement provider.setup.list.
      // Keep using the known platform mapping in that case.
    }
  }

  final Set<String> _busy = <String>{};
  final TextEditingController _search = TextEditingController();

  // GitHub / GitLab PAT starred repositories state
  final Map<String, StarredReposResult> _starredByProvider =
      <String, StarredReposResult>{};
  final Map<String, List<StarredRepoItem>> _starredItemsByProvider =
      <String, List<StarredRepoItem>>{};
  final Map<String, String> _starredErrorByProvider = <String, String>{};
  final Set<String> _loadingStarred = <String>{};
  String? _gitlabHost;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _query = widget.initialQuery;
      _search.text = widget.initialQuery;
      _category = widget.initialCategory;
      if (_category != null && !_sourceMatches(_category!)) {
        _category = null;
      }
      _load();
      _loadSourcePlatforms();
      if (_category == 'github' || _category == 'gitlab') {
        _loadStarred(_category!);
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  GetterAdapter get _getter => AppServices.of(context).getter;

  GetterConfigRpcClient? get _config => _getter is GetterRpcClient
      ? GetterConfigRpcClient(_getter as GetterRpcClient)
      : null;

  ProviderDiscoverRpcClient? get _discoverClient =>
      widget.discoverClient ?? providerDiscoverRpcClientFor(_getter);

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final config = _config;
      final source =
          widget.catalogSource ?? repositoryCatalogSourceFor(_getter);
      final catalog = source == null
          ? const RepositoryCatalog(
              repositories: <RepositoryCatalogRepository>[],
              packages: <RepositoryPackageEntry>[],
            )
          : await source.listRepositoryPackages();
      Map<String, String?> tracked = <String, String?>{};
      if (config != null) {
        try {
          final rpc = _getter is GetterRpcClient
              ? _getter as GetterRpcClient
              : null;
          tracked = rpc == null
              ? <String, String?>{}
              : await listTrackedRepositories(rpc);
        } catch (_) {
          tracked = <String, String?>{};
        }
      }
      OfficialRepositoryStatus? official;
      if (config != null) {
        try {
          official = await OfficialRepositoryPreset(config).status();
        } catch (_) {
          official = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _tracked = tracked;
        _official = official;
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

  Future<void> _loadStarred(String providerId, {bool loadMore = false}) async {
    final client = _discoverClient;
    if (client == null) return;
    if (_loadingStarred.contains(providerId)) return;
    final prev = _starredByProvider[providerId];
    final nextPage = loadMore && prev != null ? prev.page + 1 : 1;
    setState(() {
      _loadingStarred.add(providerId);
      _starredErrorByProvider.remove(providerId);
    });
    try {
      final result = await client.listStarred(
        providerId: providerId,
        page: nextPage,
        perPage: 30,
        host: providerId == 'gitlab' ? _gitlabHost : null,
      );
      if (!mounted) return;
      setState(() {
        _starredByProvider[providerId] = result;
        if (loadMore && result.isOk) {
          final existing =
              _starredItemsByProvider[providerId] ?? const <StarredRepoItem>[];
          final seen = <String>{for (final e in existing) e.fullName};
          _starredItemsByProvider[providerId] = <StarredRepoItem>[
            ...existing,
            for (final item in result.items)
              if (seen.add(item.fullName)) item,
          ];
        } else {
          _starredItemsByProvider[providerId] = result.items;
        }
        _loadingStarred.remove(providerId);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _starredErrorByProvider[providerId] = userFacingDetail(
          AppLocalizations.of(context),
          '$error',
        );
        _loadingStarred.remove(providerId);
      });
    }
  }

  Future<void> _bindPat(String providerId) async {
    final res = await showBindPatDialog(
      context,
      providerId: providerId,
      initialHost: providerId == 'gitlab' ? _gitlabHost : null,
    );
    if (res == null || !res.saved || !mounted) return;
    if (providerId == 'gitlab' && res.host != null) {
      _gitlabHost = res.host;
    }
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.discoverPatSaved(discoverCategoryLabel(providerId, l10n)),
        ),
      ),
    );
    await _loadStarred(providerId);
  }

  Future<void> _addOfficial() async {
    final config = _config;
    if (config == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _addingOfficial = true;
      _syncError = null;
    });
    String? syncError;
    try {
      final result = await OfficialRepositoryPreset(config).addAndSync();
      if (!mounted) return;
      final problems = result.sync.repoResults.where(_syncEntryFailed).toList();
      if (problems.isNotEmpty) {
        final problem = problems.first;
        final detail =
            problem.error ?? problem.reason ?? problem.errorCode ?? '';
        syncError = l10n.discoverSyncFailedBanner(
          result.alias,
          detail.trim().isEmpty
              ? l10n.discoverSyncFailedUnknown
              : describeRawErrorText(detail, l10n),
        );
      }
      final message = syncError ?? l10n.discoverOfficialAdded(result.alias);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      await _load();
      if (mounted) {
        setState(() => _syncError = syncError);
      }
    } catch (error) {
      if (!mounted) return;
      final detail = describeRawErrorText('$error', l10n);
      setState(() => _syncError = detail);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(detail)));
    } finally {
      if (mounted) setState(() => _addingOfficial = false);
    }
  }

  static bool _syncEntryFailed(RepoSyncEntryReport entry) {
    if (entry.status == RepoSyncStatus.failed) return true;
    final error = entry.error?.trim() ?? '';
    final code = entry.errorCode?.trim() ?? '';
    return error.isNotEmpty || code.isNotEmpty;
  }

  Future<void> _toggleTrack(RepositoryPackageEntry entry) async {
    final config = _config;
    if (config == null) return;
    final l10n = AppLocalizations.of(context);
    final id = entry.packageId;
    final selected = _tracked[id];
    if (selected != null && selected != entry.repositoryId) return;
    final wasTracked = _tracked.containsKey(id);
    setState(() => _busy.add(id));
    try {
      if (wasTracked) {
        await untrackPackageFromWorld(config, id);
      } else {
        await trackPackageInWorld(config, id, repositoryId: entry.repositoryId);
      }
      if (!mounted) return;
      setState(() {
        if (wasTracked) {
          _tracked.remove(id);
        } else {
          _tracked[id] = entry.repositoryId;
        }
      });
      ShellScope.maybeRead(context)?.reloadSnapshot();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            wasTracked
                ? l10n.discoverUntracked(entry.displayName)
                : l10n.discoverTracked(entry.displayName),
          ),
        ),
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
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  bool _isStarredTracked(StarredRepoItem item) {
    final lowerFull = item.fullName.toLowerCase();
    final lowerCoord = item.coordinate.toLowerCase();
    for (final id in _tracked.keys) {
      final lid = id.toLowerCase();
      if (lid == lowerCoord ||
          lid.endsWith('/$lowerFull') ||
          lid == lowerFull) {
        return true;
      }
    }
    return false;
  }

  RepositoryPackageEntry? _matchingCatalogEntry(StarredRepoItem item) {
    final packages = _catalog?.packages ?? const <RepositoryPackageEntry>[];
    final lowerFull = item.fullName.toLowerCase();
    for (final pkg in packages) {
      if (pkg.packageId.toLowerCase().contains(lowerFull)) {
        return pkg;
      }
    }
    return null;
  }

  Future<void> _addStarredRepo(String providerId, StarredRepoItem item) async {
    final matched = _matchingCatalogEntry(item);
    if (matched != null && !_tracked.containsKey(matched.packageId)) {
      await _toggleTrack(matched);
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      HistoryPageRoute<void>(
        builder: (_) => ForgeAutogenPage(
          getter: _getter,
          forge: providerId == 'gitlab'
              ? AutogenForge.gitlab
              : AutogenForge.github,
          initialOwner: item.owner,
          initialRepository: item.repo,
          initialHost: providerId == 'gitlab' ? _gitlabHost : null,
        ),
      ),
    );
    if (!mounted) return;
    await _load();
  }

  Future<void> _handleDirectAdd(PackageInputResolution resolution) async {
    if (resolution.providerId == 'github') {
      final gh = githubOwnerRepoFromResolution(resolution);
      await Navigator.of(context).push<void>(
        HistoryPageRoute<void>(
          builder: (_) => ForgeAutogenPage(
            getter: _getter,
            forge: AutogenForge.github,
            initialOwner: gh?.$1 ?? '',
            initialRepository: gh?.$2 ?? '',
          ),
        ),
      );
      if (mounted) await _load();
      return;
    }
    if (resolution.providerId == 'gitlab') {
      final parsed = parseAutogenUrl(_query);
      await Navigator.of(context).push<void>(
        HistoryPageRoute<void>(
          builder: (_) => ForgeAutogenPage(
            getter: _getter,
            forge: AutogenForge.gitlab,
            initialOwner: parsed?.owner ?? '',
            initialRepository: parsed?.repository ?? '',
            initialHost: parsed?.host,
          ),
        ),
      );
      if (mounted) await _load();
      return;
    }
    final pkgId = resolution.packageId;
    if (pkgId != null && _config != null) {
      await trackPackageInWorld(_config!, pkgId);
      if (!mounted) return;
      ShellScope.maybeRead(context)?.reloadSnapshot();
      await _load();
    }
  }

  Future<void> _openDetail(RepositoryPackageEntry entry) async {
    AppSummary? known;
    final shell = ShellScope.of(context);
    try {
      final snapshot = await shell.snapshot;
      for (final app in snapshot.apps) {
        if (app.id == entry.packageId &&
            app.repositoryId == entry.repositoryId) {
          known = app;
          break;
        }
      }
    } catch (_) {
      known = null;
    }
    if (!mounted) return;
    await PackageDetailPage.open(
      context,
      known ??
          AppSummary(
            id: entry.packageId,
            name: entry.displayName,
            installedVersion: null,
            latestVersion: null,
            hasFreeNetworkWarning: false,
            repositoryId: entry.repositoryId,
            platforms: entry.platforms,
          ),
      selectedRepository: entry.repositoryId,
    );
  }

  List<String> _categories(List<RepositoryPackageEntry> packages) {
    final present = <String>{
      'github',
      'gitlab',
      for (final p in packages) p.category,
    };
    final known = kDiscoverCategoryOrder.toSet();
    return <String>[
      for (final c in kDiscoverCategoryOrder)
        if (present.contains(c)) c,
      ...(present.difference(known).toList()..sort()),
    ];
  }

  void _selectCategory(String? category) {
    setState(() => _category = category);
    if (category == 'github' || category == 'gitlab') {
      if (!_starredByProvider.containsKey(category)) {
        _loadStarred(category!);
      }
    }
  }

  String _formatStars(int stars) {
    if (stars >= 1000) {
      return '${(stars / 1000).toStringAsFixed(1)}k';
    }
    return '$stars';
  }

  void _reloadDiscover() {
    _load();
    _loadSourcePlatforms();
    if (_category == 'github' || _category == 'gitlab') {
      _loadStarred(_category!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Very small round screens keep the filter and Sources actions in the bar
    // and move reloading into the filter menu.
    final compactActions = MediaQuery.sizeOf(context).width < 208;
    return Scaffold(
      key: AppKeys.discoverRoute,
      appBar: PageAppBar(
        title: Text(l10n.discoverAppsAction),
        actions: <Widget>[
          if (!compactActions)
            IconButton(
              key: AppKeys.discoverReload,
              tooltip: l10n.discoverReload,
              icon: const Icon(Icons.refresh),
              onPressed: _loading ? null : _reloadDiscover,
            ),
          PopupMenuButton<String>(
            key: const ValueKey<String>('discover.platform_filter'),
            tooltip: l10n.discoverPlatformFilter,
            icon: const Icon(Icons.filter_list),
            initialValue: _platformFilter,
            onSelected: (value) {
              if (value == '_reload') {
                _reloadDiscover();
              } else {
                _changePlatformFilter(value);
              }
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              CheckedPopupMenuItem<String>(
                key: const ValueKey<String>('discover.platform.all'),
                value: 'all',
                checked: _platformFilter == 'all',
                child: Text(l10n.discoverAllPlatforms),
              ),
              for (final platform in kSourcePlatforms)
                CheckedPopupMenuItem<String>(
                  key: ValueKey<String>('discover.platform.$platform'),
                  value: platform,
                  checked: _platformFilter == platform,
                  child: Text(sourcePlatformLabel(platform)),
                ),
              if (compactActions) ...<PopupMenuEntry<String>>[
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: '_reload',
                  enabled: !_loading,
                  child: Text(l10n.discoverReload),
                ),
              ],
            ],
          ),
          IconButton(
            key: AppKeys.openSources,
            tooltip: l10n.sourcesManagementTooltip,
            icon: const Icon(Icons.source_outlined),
            onPressed: () => AppShell.openSources(context),
          ),
        ],
      ),
      body: SafeSystemInsets(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_loading && _catalog == null && _error == null) {
      return const StateView.loading();
    }
    if (_error != null) {
      return StateView(
        icon: Icons.cloud_off,
        title: l10n.discoverLoadFailed,
        body: describeRawErrorText(_error!, l10n),
        action: FilledButton.tonal(
          onPressed: _loading ? null : _load,
          child: Text(l10n.retry),
        ),
      );
    }

    final catalog =
        _catalog ??
        const RepositoryCatalog(
          repositories: <RepositoryCatalogRepository>[],
          packages: <RepositoryPackageEntry>[],
        );
    final platformPackages = catalog.packages
        .where(_entryMatches)
        .toList(growable: false);
    final categories = _categories(
      platformPackages,
    ).where(_sourceMatches).toList(growable: false);
    final q = _query.trim().toLowerCase();
    final resolved = guessPackageInput(_query);
    final directResolution =
        resolved != null &&
            _sourceMatches(resolved.providerId) &&
            (resolved.packageId == null ||
                _entryMatches(
                  RepositoryPackageEntry(
                    repositoryId: '',
                    packageId: resolved.packageId!,
                    displayName: '',
                  ),
                ))
        ? resolved
        : null;

    final filteredCatalog = platformPackages
        .where((entry) {
          if (_category != null && entry.category != _category) return false;
          if (_category == null &&
              _sourceGroup != null &&
              classifySourceGroup(entry.category) != _sourceGroup) {
            return false;
          }
          if (q.isEmpty) return true;
          return entry.displayName.toLowerCase().contains(q) ||
              entry.packageId.toLowerCase().contains(q) ||
              entry.repositoryId.toLowerCase().contains(q);
        })
        .toList(growable: false);

    return ReadableWidth(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: <Widget>[
          // Search or paste URL bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              key: AppKeys.discoverSearch,
              controller: _search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.discoverSearchOrPasteHint,
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),

          // Direct URL / coordinate add card when pasted
          if (directResolution != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                key: AppKeys.discoverDirectAddCard,
                color: scheme.primaryContainer,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.link,
                            size: 18,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              directResolution.providerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        directResolution.packageId ?? _query.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FilledButton(
                          onPressed: () => _handleDirectAdd(directResolution),
                          child: Text(l10n.discoverDirectAddAction),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Source / Store chips
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                FilterChip(
                  key: AppKeys.discoverFilter('all'),
                  selected: _category == null && _sourceGroup == null,
                  label: Text(l10n.filterAll),
                  onSelected: (_) {
                    setState(() => _sourceGroup = null);
                    _selectCategory(null);
                  },
                ),
                FilterChip(
                  key: AppKeys.discoverGroupAppStores,
                  selected:
                      _category == null && _sourceGroup == SourceGroup.appStore,
                  label: Text(l10n.sourceGroupAppStores),
                  onSelected: (_) {
                    setState(() {
                      _sourceGroup = _sourceGroup == SourceGroup.appStore
                          ? null
                          : SourceGroup.appStore;
                    });
                    _selectCategory(null);
                  },
                ),
                FilterChip(
                  key: AppKeys.discoverGroupCodeHosting,
                  selected:
                      _category == null &&
                      _sourceGroup == SourceGroup.codeHosting,
                  label: Text(l10n.sourceGroupCodeHosting),
                  onSelected: (_) {
                    setState(() {
                      _sourceGroup = _sourceGroup == SourceGroup.codeHosting
                          ? null
                          : SourceGroup.codeHosting;
                    });
                    _selectCategory(null);
                  },
                ),
                for (final cat in categories.where(
                  (c) =>
                      _sourceGroup == null ||
                      classifySourceGroup(c) == _sourceGroup,
                ))
                  FilterChip(
                    key: AppKeys.discoverFilter(cat),
                    selected: _category == cat,
                    label: Text(discoverCategoryLabel(cat, l10n)),
                    onSelected: (_) =>
                        _selectCategory(_category == cat ? null : cat),
                  ),
                if (_getter is GetterRpcClient)
                  ActionChip(
                    key: const Key('discover_system_packages'),
                    avatar: const Icon(Icons.inventory_2_outlined, size: 18),
                    label: Text(l10n.syspkgTitle),
                    onPressed: () {
                      final getter = _getter;
                      if (getter is! GetterRpcClient) return;
                      Navigator.of(context).push<void>(
                        HistoryPageRoute<void>(
                          builder: (_) => SystemPackagesPage(
                            client: SystemPackagesRpcClient(
                              getter as GetterRpcClient,
                            ),
                            initialManager: SystemPackageManager.tryParse(
                              _category,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (_getter is GetterRpcClient &&
                    !kIsWeb &&
                    defaultTargetPlatform == TargetPlatform.linux)
                  ActionChip(
                    key: const Key('discover_appimages'),
                    avatar: const Icon(Icons.apps_outlined, size: 18),
                    label: Text(l10n.appimageTitle),
                    onPressed: () {
                      final getter = _getter;
                      if (getter is! GetterRpcClient) return;
                      Navigator.of(context).push<void>(
                        HistoryPageRoute<void>(
                          builder: (_) => AppImagePage(
                            client: AppImageRpcClient(
                              getter as GetterRpcClient,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (_getter.supportsInstalledAutogen)
                  ActionChip(
                    avatar: const Icon(Icons.phone_android, size: 18),
                    label: Text(l10n.discoverScanInstalledApps),
                    onPressed: () {
                      Navigator.of(context).push<void>(
                        HistoryPageRoute<void>(
                          builder: (_) =>
                              InstalledAutogenScanPage(getter: _getter),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),

          if (_syncError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                key: AppKeys.discoverSyncError,
                color: scheme.errorContainer,
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _syncError!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ),
            ),

          // Official Lua repository preset card
          if (_official != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Card(
                key: AppKeys.discoverOfficialCard,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              l10n.discoverOfficialTitle,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.discoverOfficialBody,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      if (_official!.configured)
                        Chip(
                          key: AppKeys.discoverOfficialConfigured,
                          avatar: Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: scheme.primary,
                          ),
                          label: Text(l10n.discoverTrackedBadge),
                        )
                      else
                        FilledButton.tonal(
                          key: AppKeys.discoverOfficialAdd,
                          onPressed: _addingOfficial ? null : _addOfficial,
                          child: _addingOfficial
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.discoverOfficialAdd),
                        ),
                    ],
                  ),
                ),
              ),
            ),

          if (catalog.repositories.isNotEmpty ||
              catalog.invalidPackages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _RepositoryStatusCard(
                repositories: catalog.repositories,
                invalid: catalog.invalidPackages,
              ),
            ),

          // GitHub / GitLab PAT Account & Starred Repositories section
          if ((_category == 'github' || _category == 'gitlab') &&
              _sourceMatches(_category!))
            _buildStarredSection(context, _category!),

          // Repository catalog packages
          if (filteredCatalog.isNotEmpty) ...<Widget>[
            for (final entry in filteredCatalog)
              _buildCatalogTile(context, entry),
          ] else if (_category != 'github' &&
              _category != 'gitlab') ...<Widget>[
            Padding(
              padding: const EdgeInsets.all(32),
              child: StateView(
                key: AppKeys.discoverEmpty,
                icon: Icons.travel_explore_outlined,
                title: l10n.libraryEmpty,
                body: l10n.discoverOfficialBody,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStarredSection(BuildContext context, String providerId) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final providerName = discoverCategoryLabel(providerId, l10n);
    final loading = _loadingStarred.contains(providerId);
    final result = _starredByProvider[providerId];
    final items =
        _starredItemsByProvider[providerId] ?? const <StarredRepoItem>[];
    final error = _starredErrorByProvider[providerId];

    if (loading && result == null) {
      return const Padding(
        key: AppKeys.discoverStarredSection,
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null) {
      return Padding(
        key: AppKeys.discoverStarredSection,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(error, style: TextStyle(color: scheme.error)),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: () => _loadStarred(providerId),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (result == null || result.needsAuth) {
      final rejected =
          result?.authReason == 'unauthorized' ||
          result?.authReason == 'forbidden';
      return Padding(
        key: AppKeys.discoverStarredSection,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Card(
          color: scheme.surfaceContainerHigh,
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.star_outline, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.discoverBindPatTitle(providerName),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  rejected
                      ? l10n.discoverBindPatRejectedBody(providerName)
                      : l10n.discoverBindPatBody,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: rejected ? scheme.error : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: AppKeys.discoverBindPatButton,
                  onPressed: () => _bindPat(providerId),
                  icon: const Icon(Icons.key_outlined, size: 18),
                  label: Text(l10n.discoverBindPatButton),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final q = _query.trim().toLowerCase();
    final visibleItems = q.isEmpty
        ? items
        : items
              .where(
                (i) =>
                    i.fullName.toLowerCase().contains(q) ||
                    (i.description?.toLowerCase().contains(q) ?? false),
              )
              .toList(growable: false);

    return Column(
      key: AppKeys.discoverStarredSection,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(Icons.star, size: 18, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    '$providerName · ${l10n.discoverStarredTitle}',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  OutlinedButton.icon(
                    key: AppKeys.discoverCheckScopesButton,
                    onPressed: () => showTokenScopesDialog(
                      context,
                      providerId: providerId,
                      host: providerId == 'gitlab' ? _gitlabHost : null,
                      clientOverride: widget.discoverClient,
                    ),
                    icon: const Icon(Icons.verified_user_outlined, size: 16),
                    label: Text(l10n.tokenScopesCheckButton),
                  ),
                  TextButton(
                    onPressed: () => _bindPat(providerId),
                    child: Text(l10n.discoverChangePatButton),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (visibleItems.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Text(
              l10n.discoverStarredEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final item in visibleItems)
            _buildStarredTile(context, providerId, item),
        if (result.hasMore)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Center(
              child: OutlinedButton(
                onPressed: loading
                    ? null
                    : () => _loadStarred(providerId, loadMore: true),
                child: loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.discoverStarredLoadMore),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStarredTile(
    BuildContext context,
    String providerId,
    StarredRepoItem item,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final added = _isStarredTracked(item);

    return ListTile(
      key: AppKeys.discoverStarredRow(item.fullName),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              item.fullName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (item.isPrivate) ...<Widget>[
            const SizedBox(width: 4),
            Icon(Icons.lock_outline, size: 14, color: scheme.onSurfaceVariant),
          ],
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (item.description != null && item.description!.isNotEmpty)
            Text(
              item.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 10,
            children: <Widget>[
              Text(
                '★ ${_formatStars(item.stars)}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (item.language != null)
                Text(
                  item.language!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
      trailing: added
          ? FilledButton.tonal(
              key: AppKeys.discoverStarredAdd(item.fullName),
              onPressed: null,
              child: Text(l10n.discoverStarredAdded),
            )
          : FilledButton.tonal(
              key: AppKeys.discoverStarredAdd(item.fullName),
              onPressed: () => _addStarredRepo(providerId, item),
              child: Text(l10n.discoverStarredAdd),
            ),
    );
  }

  Widget _buildCatalogTile(BuildContext context, RepositoryPackageEntry entry) {
    final l10n = AppLocalizations.of(context);
    final trackedRepo = _tracked[entry.packageId];
    final isTrackedHere =
        _tracked.containsKey(entry.packageId) &&
        (trackedRepo == null || trackedRepo == entry.repositoryId);
    final busy = _busy.contains(entry.packageId);

    return ListTile(
      key: AppKeys.discoverRow(entry.repositoryId, entry.packageId),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              entry.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isTrackedHere) ...<Widget>[
            const SizedBox(width: 8),
            Chip(
              key: AppKeys.discoverTrackedBadge(entry.packageId),
              visualDensity: VisualDensity.compact,
              label: Text(l10n.discoverTrackedBadge),
            ),
          ],
        ],
      ),
      subtitle: Text(
        '${discoverCategoryLabel(entry.category, l10n)} · ${entry.packageId}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: _config == null
          ? null
          : isTrackedHere
          ? OutlinedButton(
              key: AppKeys.discoverTrackToggle(entry.packageId),
              onPressed: busy ? null : () => _toggleTrack(entry),
              child: Text(l10n.discoverStarredAdded),
            )
          : FilledButton.tonal(
              key: AppKeys.discoverTrackToggle(entry.packageId),
              onPressed: busy ? null : () => _toggleTrack(entry),
              child: Text(l10n.discoverStarredAdd),
            ),
      onTap: () => _openDetail(entry),
    );
  }
}

class _RepositoryStatusCard extends StatelessWidget {
  const _RepositoryStatusCard({
    required this.repositories,
    required this.invalid,
  });

  final List<RepositoryCatalogRepository> repositories;
  final List<RepositoryInvalidPackage> invalid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      key: AppKeys.discoverRepoStatus,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        GroupedCard(
          children: <Widget>[
            for (final repo in repositories)
              ListTile(
                key: AppKeys.discoverRepoStatusRow(repo.id),
                leading: Icon(
                  repo.error != null
                      ? Icons.error_outline
                      : repo.synced
                      ? Icons.folder_outlined
                      : Icons.cloud_off_outlined,
                  color: repo.error != null ? scheme.error : null,
                ),
                title: Text(repo.id),
                subtitle: Text(
                  <String>[
                    if ((repo.checkedOutBranch ?? repo.syncGitBranch) != null)
                      'branch ${repo.checkedOutBranch ?? repo.syncGitBranch}',
                    if (!repo.synced) 'not synced',
                    if (repo.error != null)
                      describeRawErrorText(repo.error!, l10n),
                  ].join(' · '),
                ),
              ),
            if (invalid.isNotEmpty)
              ListTile(
                key: AppKeys.discoverInvalidPackages,
                leading: Icon(Icons.warning_amber_rounded, color: scheme.error),
                title: Text(l10n.discoverInvalidPackages(invalid.length)),
                subtitle: Text(
                  invalid.map((e) => e.path).join(', '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
