import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/app_shell.dart';
import '../../data/proposed_getter_api.dart';
import '../../app/navigation_history.dart';
import '../../app/services.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../data/appimage_rpc.dart';
import '../../data/system_packages_rpc.dart';
import '../../data/provider_discover_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../data/repository_catalog.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/source_category.dart';
import '../../shared/source_platform.dart';
import '../../shared/page_layout.dart';
import '../../shared/reorderable_section.dart';
import '../../shared/ui_labels.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../add_package/add_package_page.dart';
import '../autogen/autogen_url_parser.dart';
import '../autogen/forge_autogen_page.dart';
import '../autogen/installed_autogen_scan_page.dart';
import '../package_detail/package_detail_page.dart';
import '../sources/appimage_page.dart';
import '../sources/system_packages_page.dart' show systemPackageManagerLabel;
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
      if (_category != null) {
        _sourceGroup =
            classifySourceGroup(_category!) == SourceGroup.codeHosting
            ? SourceGroup.codeHosting
            : SourceGroup.appStore;
        if (_category != 'github' && _category != 'gitlab') {
          _expandedStores.add(_category!);
        }
      }
      if (_category != null && !_sourceMatches(_category!)) {
        _category = null;
      }
      _load();
      _loadSourcePlatforms();
      _loadPatStates();
      _loadAddedManagers();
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

  String _formatStars(int stars) {
    if (stars >= 1000) {
      return '${(stars / 1000).toStringAsFixed(1)}k';
    }
    return '$stars';
  }

  void _reloadDiscover() {
    _load();
    _loadSourcePlatforms();
    _loadAddedManagers();
    _loadPatStates();
    _managerPackages.clear();
    _managerQuery.clear();
    for (final id in const <String>['github', 'gitlab']) {
      if (_starredByProvider.containsKey(id)) _loadStarred(id);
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

  // ---- Discover source groups -------------------------------------------

  /// Official app source row id inside the app-store list.
  static const String _officialStoreId = 'official';

  final Set<String> _expandedStores = <String>{};
  final Map<String, bool> _forgeExpandedOverride = <String, bool>{};
  final Map<String, bool> _patSet = <String, bool>{
    'github': false,
    'gitlab': false,
  };
  final Map<String, String?> _patAccount = <String, String?>{};
  List<SystemPackageManager> _addedManagers = const <SystemPackageManager>[];
  final Map<String, List<SystemPackage>> _managerPackages =
      <String, List<SystemPackage>>{};
  final Set<String> _loadingManagers = <String>{};
  final Map<String, String> _managerQuery = <String, String>{};

  AppSettings? get _settings {
    final scope = context.getInheritedWidgetOfExactType<AppSettingsScope>();
    return scope?.notifier;
  }

  static String _secretRef(String providerId) =>
      providerId == 'gitlab' ? 'gitlab.private_token' : 'github.pat';

  Future<void> _loadPatStates() async {
    final setup = providerSetupRpcClientFor(_getter);
    if (setup == null) return;
    for (final providerId in const <String>['github', 'gitlab']) {
      bool set = false;
      try {
        final status = await setup.status(providerId);
        set = status.secretRefs.any(
          (ref) => ref.secretRef == _secretRef(providerId) && ref.present,
        );
      } catch (_) {
        continue;
      }
      String? account;
      if (set) {
        try {
          final inspection = await _discoverClient?.inspectToken(
            providerId: providerId,
            host: providerId == 'gitlab' ? _gitlabHost : null,
          );
          account = inspection?.accountLabel ?? inspection?.tokenName;
        } catch (_) {
          account = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _patSet[providerId] = set;
        _patAccount[providerId] = account;
      });
      if (set && !_starredByProvider.containsKey(providerId)) {
        unawaited(_loadStarred(providerId));
      }
    }
  }

  Future<void> _loadAddedManagers() async {
    final getter = _getter;
    if (getter is! GetterRpcClient) return;
    try {
      final managers = await SystemPackagesRpcClient(
        getter as GetterRpcClient,
      ).managers();
      if (!mounted) return;
      setState(() {
        _addedManagers = <SystemPackageManager>[
          for (final info in managers)
            if (info.available) info.manager,
        ];
      });
    } catch (_) {
      // Backends without system package managers simply list none.
    }
  }

  Future<void> _loadManagerPackages(
    SystemPackageManager manager, {
    String query = '',
  }) async {
    final getter = _getter;
    if (getter is! GetterRpcClient) return;
    final id = manager.id;
    if (_loadingManagers.contains(id)) return;
    setState(() => _loadingManagers.add(id));
    try {
      final client = SystemPackagesRpcClient(getter as GetterRpcClient);
      final installed = await client.installed(manager);
      final needle = query.trim().toLowerCase();
      final packages = needle.isEmpty
          ? installed
          : installed
                .where(
                  (p) =>
                      p.name.toLowerCase().contains(needle) ||
                      (p.description?.toLowerCase().contains(needle) ?? false),
                )
                .toList(growable: false);
      if (!mounted) return;
      setState(() {
        _managerPackages[id] = packages;
        _managerQuery[id] = query.trim();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _managerPackages[id] = const <SystemPackage>[];
        _managerQuery[id] = query.trim();
      });
    } finally {
      if (mounted) setState(() => _loadingManagers.remove(id));
    }
  }

  Future<void> _removePat(String providerId) async {
    final setup = providerSetupRpcClientFor(_getter);
    if (setup == null) return;
    try {
      await setup.deleteSecret(providerId, _secretRef(providerId));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
      return;
    }
    _starredByProvider.remove(providerId);
    _starredItemsByProvider.remove(providerId);
    await _loadPatStates();
  }

  bool _isSystemManager(String category) =>
      SystemPackageManager.tryParse(category) != null;

  String? get _officialAlias => _official?.configured == true
      ? (_official!.alias ?? 'upgradeall-official')
      : null;

  bool _isOfficialPackage(RepositoryPackageEntry entry) {
    final alias = _officialAlias;
    return entry.repositoryId == 'upgradeall-official' ||
        (alias != null && entry.repositoryId == alias);
  }

  bool _packageMatchesQuery(RepositoryPackageEntry entry, String q) {
    if (q.isEmpty) return true;
    return entry.displayName.toLowerCase().contains(q) ||
        entry.packageId.toLowerCase().contains(q) ||
        entry.repositoryId.toLowerCase().contains(q);
  }

  /// App-store rows: the official source, every app-store category that has
  /// packages, and system package managers detected on this device.
  List<String> _appStoreIds(List<RepositoryPackageEntry> packages) {
    final ids = <String>[_officialStoreId];
    final categories = <String>{
      for (final p in packages)
        if (!_isOfficialPackage(p) &&
            !_isSystemManager(p.category) &&
            classifySourceGroup(p.category) == SourceGroup.appStore)
          p.category,
    };
    final known = kDiscoverCategoryOrder.toSet();
    ids.addAll(<String>[
      for (final c in kDiscoverCategoryOrder)
        if (categories.contains(c) && _sourceMatches(c)) c,
      ...(categories.difference(known).where(_sourceMatches).toList()..sort()),
    ]);
    final managers = <String>{
      for (final manager in _addedManagers) manager.id,
      // Package managers that already publish packages into a repository.
      for (final p in packages)
        if (!_isOfficialPackage(p) && _isSystemManager(p.category)) p.category,
    };
    for (final id in managers) {
      if (!ids.contains(id) && _sourceMatches(id)) ids.add(id);
    }
    return applySavedOrder(ids, _settings?.discoverOrder('appStores'));
  }

  List<String> _codeHostingIds(List<RepositoryPackageEntry> packages) {
    final ids = <String>[
      for (final id in const <String>['github', 'gitlab'])
        if (_sourceMatches(id)) id,
    ];
    final others = <String>{
      for (final p in packages)
        if (!_isOfficialPackage(p) &&
            p.category != 'github' &&
            p.category != 'gitlab' &&
            classifySourceGroup(p.category) == SourceGroup.codeHosting)
          p.category,
    }.toList()..sort();
    ids.addAll(others.where(_sourceMatches));
    final saved = _settings?.discoverOrder('codeHosting');
    if (saved != null && saved.isNotEmpty) return applySavedOrder(ids, saved);
    final github = _patSet['github'] ?? false;
    final gitlab = _patSet['gitlab'] ?? false;
    if (github != gitlab && ids.contains('github') && ids.contains('gitlab')) {
      final configured = github ? 'github' : 'gitlab';
      return <String>[configured, ...ids.where((id) => id != configured)];
    }
    return ids;
  }

  List<String> _groupIds() => applySavedOrder(const <String>[
    'appStores',
    'codeHosting',
  ], _settings?.discoverOrder('groups'));

  void _saveOrder(String list, List<String> order) {
    final previous = _settings?.discoverOrder(list) ?? const <String>[];
    _settings?.setDiscoverOrder(list, <String>[
      ...order,
      for (final id in previous)
        if (!order.contains(id)) id,
    ]);
    setState(() {});
  }

  bool _forgeExpanded(String providerId) {
    final override = _forgeExpandedOverride[providerId];
    if (override != null) return override;
    if (providerId != 'github' && providerId != 'gitlab') return false;
    final github = _patSet['github'] ?? false;
    final gitlab = _patSet['gitlab'] ?? false;
    if (github != gitlab) return _patSet[providerId] ?? false;
    return true;
  }

  void _toggleStore(String id) {
    setState(() {
      if (!_expandedStores.remove(id)) _expandedStores.add(id);
    });
    final manager = SystemPackageManager.tryParse(id);
    if (manager != null &&
        _expandedStores.contains(id) &&
        !_managerPackages.containsKey(id)) {
      _loadManagerPackages(manager);
    }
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
                          setState(() {
                            _query = '';
                            _expandedStores.clear();
                          });
                        },
                      ),
              ),
              onChanged: (value) => setState(() {
                if (value.trim().isEmpty) _expandedStores.clear();
                _query = value;
              }),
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

          // Source group chips: All / App stores / Code hosting
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: <Widget>[
                FilterChip(
                  key: AppKeys.discoverFilter('all'),
                  selected: _sourceGroup == null,
                  label: Text(l10n.filterAll),
                  onSelected: (_) => setState(() => _sourceGroup = null),
                ),
                FilterChip(
                  key: AppKeys.discoverGroupAppStores,
                  selected: _sourceGroup == SourceGroup.appStore,
                  label: Text(l10n.sourceGroupAppStores),
                  onSelected: (_) => setState(() {
                    _sourceGroup = _sourceGroup == SourceGroup.appStore
                        ? null
                        : SourceGroup.appStore;
                  }),
                ),
                FilterChip(
                  key: AppKeys.discoverGroupCodeHosting,
                  selected: _sourceGroup == SourceGroup.codeHosting,
                  label: Text(l10n.sourceGroupCodeHosting),
                  onSelected: (_) => setState(() {
                    _sourceGroup = _sourceGroup == SourceGroup.codeHosting
                        ? null
                        : SourceGroup.codeHosting;
                  }),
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

          ..._buildSourceGroups(context, platformPackages, q),

          if (catalog.repositories.isNotEmpty ||
              catalog.invalidPackages.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
              child: _RepositoryStatusCard(
                repositories: catalog.repositories,
                invalid: catalog.invalidPackages,
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildSourceGroups(
    BuildContext context,
    List<RepositoryPackageEntry> packages,
    String q,
  ) {
    final l10n = AppLocalizations.of(context);
    final searching = q.isNotEmpty;
    final stores = _appStoreIds(packages);
    final forges = _codeHostingIds(packages);

    List<RepositoryPackageEntry> storePackages(String id) {
      if (id == _officialStoreId) {
        return packages
            .where((p) => _isOfficialPackage(p) && _packageMatchesQuery(p, q))
            .toList(growable: false);
      }
      return packages
          .where(
            (p) =>
                !_isOfficialPackage(p) &&
                p.category == id &&
                _packageMatchesQuery(p, q),
          )
          .toList(growable: false);
    }

    final visibleStores = searching
        ? stores.where((id) {
            if (_isSystemManager(id)) return true;
            return storePackages(id).isNotEmpty;
          }).toList()
        : stores;

    Widget storeRow(String id) {
      final manager = SystemPackageManager.tryParse(id);
      final expanded = searching || _expandedStores.contains(id);
      final entries = manager == null
          ? storePackages(id)
          : const <RepositoryPackageEntry>[];
      final title = id == _officialStoreId
          ? l10n.discoverOfficialTitle
          : discoverCategoryLabel(id, l10n);
      return _SourceRow(
        key: AppKeys.discoverStoreRow(id),
        icon: id == _officialStoreId
            ? Icons.verified_outlined
            : manager != null
            ? Icons.inventory_2_outlined
            : Icons.storefront_outlined,
        title: title,
        subtitle: id == _officialStoreId ? l10n.discoverOfficialBody : null,
        expanded: expanded,
        onToggle: searching ? null : () => _toggleStore(id),
        trailing: id == _officialStoreId && _official != null
            ? (_official!.configured
                  ? Chip(
                      key: AppKeys.discoverOfficialConfigured,
                      avatar: Icon(
                        Icons.check_circle_outline,
                        size: 16,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      label: Text(l10n.discoverOfficialConfigured),
                    )
                  : FilledButton.tonal(
                      key: AppKeys.discoverOfficialAdd,
                      onPressed: _addingOfficial ? null : _addOfficial,
                      child: _addingOfficial
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.discoverOfficialAdd),
                    ))
            : null,
        children: !expanded
            ? const <Widget>[]
            : manager != null
            ? <Widget>[
                for (final entry in storePackages(id))
                  _buildCatalogTile(context, entry),
                ..._managerChildren(context, manager, q),
              ]
            : <Widget>[
                for (final entry in entries) _buildCatalogTile(context, entry),
                if (entries.isEmpty)
                  ListTile(
                    dense: true,
                    title: Text(
                      id == _officialStoreId && _official?.configured != true
                          ? l10n.discoverOfficialBody
                          : l10n.discoverStoreEmpty,
                    ),
                  ),
              ],
      );
    }

    List<RepositoryPackageEntry> forgePackages(String id) => packages
        .where(
          (p) =>
              !_isOfficialPackage(p) &&
              p.category == id &&
              _packageMatchesQuery(p, q),
        )
        .toList(growable: false);

    Widget forgeRow(String id) {
      final matches = forgePackages(id);
      final expanded = _forgeExpanded(id) || (searching && matches.isNotEmpty);
      return _SourceRow(
        key: AppKeys.discoverForgeRow(id),
        icon: Icons.code,
        title: discoverCategoryLabel(id, l10n),
        expanded: expanded,
        onToggle: () => setState(() {
          _forgeExpandedOverride[id] = !expanded;
        }),
        children: !expanded
            ? const <Widget>[]
            : <Widget>[
                if (id == 'github' || id == 'gitlab')
                  _buildPatPanel(context, id)
                else
                  for (final entry in matches)
                    _buildCatalogTile(context, entry),
                if (id == 'github' || id == 'gitlab')
                  for (final entry in matches)
                    _buildCatalogTile(context, entry),
              ],
      );
    }

    Widget group(String groupId, Widget Function(Widget child) dragHandle) {
      final isStores = groupId == 'appStores';
      final ids = isStores ? visibleStores : forges;
      final header = dragHandle(
        ColoredBox(
          color: Colors.transparent,
          child: SizedBox(
            width: double.infinity,
            child: SectionHeader(
              isStores
                  ? l10n.sourceGroupAppStores
                  : l10n.sourceGroupCodeHosting,
              key: AppKeys.discoverGroupHeader(groupId),
            ),
          ),
        ),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          if (ids.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.discoverStoreEmpty, textAlign: TextAlign.center),
            )
          else
            ReorderableSection(
              key: ValueKey<String>('discover.list.$groupId'),
              ids: ids,
              onReorder: (order) {
                // Keep hidden ids in the saved order too.
                final all = isStores ? stores : forges;
                _saveOrder(groupId, <String>[
                  ...order,
                  ...all.where((id) => !order.contains(id)),
                ]);
              },
              itemBuilder: (context, id, index, handle) =>
                  isStores ? storeRow(id) : forgeRow(id),
            ),
        ],
      );
    }

    final showStores = _sourceGroup != SourceGroup.codeHosting;
    final showForges = _sourceGroup != SourceGroup.appStore;
    if (_sourceGroup == null) {
      final groups = _groupIds();
      return <Widget>[
        ReorderableSection(
          key: const ValueKey<String>('discover.list.groups'),
          ids: groups,
          dragHandleOnly: true,
          onReorder: (order) => _saveOrder('groups', order),
          itemBuilder: (context, id, index, handle) => group(id, handle),
        ),
      ];
    }
    return <Widget>[
      if (showStores) group('appStores', (child) => child),
      if (showForges) group('codeHosting', (child) => child),
    ];
  }

  List<Widget> _managerChildren(
    BuildContext context,
    SystemPackageManager manager,
    String q,
  ) {
    final l10n = AppLocalizations.of(context);
    final id = manager.id;
    if (_managerQuery[id] != q.trim() && !_loadingManagers.contains(id)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadManagerPackages(manager, query: q);
      });
    }
    final packages = _managerPackages[id];
    if (packages == null || _loadingManagers.contains(id)) {
      return const <Widget>[
        Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (packages.isEmpty) {
      return <Widget>[
        ListTile(dense: true, title: Text(l10n.discoverStoreEmpty)),
      ];
    }
    return <Widget>[
      for (final pkg in packages.take(100))
        ListTile(
          dense: true,
          title: Text(pkg.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            pkg.description ?? pkg.version,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
    ];
  }

  Widget _buildPatPanel(BuildContext context, String providerId) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = discoverCategoryLabel(providerId, l10n);
    final set = _patSet[providerId] ?? false;
    if (!set) {
      return Padding(
        key: AppKeys.discoverPatPanel(providerId),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.discoverBindPatBody,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: AppKeys.discoverBindPatFor(providerId),
              onPressed: () async {
                await _bindPat(providerId);
                await _loadPatStates();
              },
              icon: const Icon(Icons.key_outlined, size: 18),
              label: Text(l10n.discoverBindPatButton),
            ),
          ],
        ),
      );
    }
    final account = _patAccount[providerId];
    return Column(
      key: AppKeys.discoverPatPanel(providerId),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ListTile(
          leading: Icon(Icons.key, color: scheme.primary),
          title: Text(l10n.discoverPatSet(name)),
          subtitle: Text(account == null ? '••••••••' : '$account · ••••••••'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Wrap(
            spacing: 8,
            children: <Widget>[
              OutlinedButton.icon(
                key: AppKeys.discoverCheckScopesFor(providerId),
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
                key: AppKeys.discoverChangePatFor(providerId),
                onPressed: () async {
                  await _bindPat(providerId);
                  await _loadPatStates();
                },
                child: Text(l10n.discoverChangePatButton),
              ),
              TextButton(
                key: AppKeys.discoverRemovePatFor(providerId),
                onPressed: () => _removePat(providerId),
                child: Text(l10n.discoverRemovePatButton),
              ),
            ],
          ),
        ),
        _buildStarredSection(context, providerId),
      ],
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

    if (result == null) return const SizedBox.shrink();
    if (result.needsAuth) {
      final rejected =
          result.authReason == 'unauthorized' ||
          result.authReason == 'forbidden';
      if (!rejected) return const SizedBox.shrink();
      return Padding(
        key: AppKeys.discoverStarredSection,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Text(
          l10n.discoverBindPatRejectedBody(providerName),
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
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

/// One collapsible source row (app store, code host) on Discover.
class _SourceRow extends StatelessWidget {
  const _SourceRow({
    super.key,
    required this.icon,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.children,
    this.subtitle,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool expanded;
  final VoidCallback? onToggle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              subtitle: subtitle == null
                  ? null
                  : Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (trailing != null) ...<Widget>[
                    trailing!,
                    const SizedBox(width: 4),
                  ],
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
              onTap: onToggle,
            ),
            if (expanded) ...children,
          ],
        ),
      ),
    );
  }
}
