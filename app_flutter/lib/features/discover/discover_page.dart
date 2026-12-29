import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../data/repository_catalog.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/package_platform.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/ui_labels.dart';
import '../../shared/page_layout.dart';
import '../../shared/window_size.dart';
import '../../shared/widgets.dart';
import '../autogen/autogen_skipped_tile.dart';
import '../config/config_widgets.dart';
import '../package_detail/package_detail_page.dart';

/// Fixed chip order; chips for other categories found in repositories follow.
const List<String> kDiscoverCategoryOrder = <String>[
  'github',
  'google_play',
  'coolapk',
  'fdroid',
  'izzyondroid',
  'gitlab',
  'magisk',
  'lsposed',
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
      _ => category,
    };

/// Opens the Discover / Browse packages screen.
Future<void> openDiscoverPage(
  BuildContext context, {
  String initialQuery = '',
  String? initialCategory,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => DiscoverPage(
        initialQuery: initialQuery,
        initialCategory: initialCategory,
      ),
    ),
  );
}

/// Discover / Browse packages (legacy `DiscoverActivity`): lists packages in
/// configured repositories, with live search, provider chips, one-tap
/// Track / Untrack against `world`, and the official Lua repository preset.
class DiscoverPage extends StatefulWidget {
  const DiscoverPage({
    super.key,
    this.catalogSource,
    this.initialQuery = '',
    this.initialCategory,
  });

  final String initialQuery;
  final String? initialCategory;

  /// Test override for the repository package listing.
  final RepositoryCatalogSource? catalogSource;

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> {
  RepositoryCatalog? _catalog;
  Map<String, String?> _tracked = {};
  OfficialRepositoryStatus? _official;
  bool _loading = true;
  bool _started = false;
  bool _addingOfficial = false;
  String? _error;
  String? _syncError;
  String _query = '';
  String? _category;
  final Set<String> _busy = <String>{};
  final TextEditingController _search = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _query = widget.initialQuery;
      _search.text = widget.initialQuery;
      _category = widget.initialCategory;
      _load();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  GetterAdapter get _getter => AppServices.of(context).getter;

  GetterConfigRpcClient? get _config => configRpcClientFor(_getter);

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final getter = _getter;
    final source = widget.catalogSource ?? repositoryCatalogSourceFor(getter);
    final config = configRpcClientFor(getter);
    try {
      RepositoryCatalog? catalog;
      if (source != null) {
        catalog = await source.listRepositoryPackages();
      }
      var tracked = <String, String?>{};
      if (getter is GetterRpcClient) {
        try {
          tracked = await listTrackedRepositories(getter as GetterRpcClient);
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

  Future<void> _addOfficial() async {
    final config = _config;
    if (config == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _addingOfficial = true;
      _syncError = null;
    });
    String? syncError;
    String? alias;
    var reportedSynced = false;
    try {
      final result = await OfficialRepositoryPreset(config).addAndSync();
      if (!mounted) return;
      alias = result.alias;
      final problems = result.sync.repoResults.where(_syncEntryFailed).toList();
      final matched = result.sync.repoResults
          .where((r) => r.repo == result.alias)
          .toList();
      reportedSynced = matched.any((r) => r.status == RepoSyncStatus.synced);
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
      } else if (!reportedSynced) {
        // No explicit failure, but this repository was not reported synced.
        // Confirmed against the catalog after reload below.
        syncError = null;
      }
      final message =
          syncError ??
          (result.alreadyConfigured
              ? l10n.discoverOfficialSynced(result.alias)
              : l10n.discoverOfficialAdded(result.alias));
      if (syncError != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(syncError)));
        ShellScope.maybeRead(context)?.reloadSnapshot();
      } else if (reportedSynced) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (error) {
      if (!mounted) return;
      syncError = describeUserFacingError(error, l10n);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(syncError)));
    } finally {
      if (mounted) setState(() => _addingOfficial = false);
    }
    if (mounted) {
      ShellScope.maybeRead(context)?.reloadSnapshot();
      await _load();
    }
    if (!mounted) return;
    if (syncError == null && alias != null && !reportedSynced) {
      final repos =
          _catalog?.repositories ?? const <RepositoryCatalogRepository>[];
      RepositoryCatalogRepository? target;
      for (final repo in repos) {
        if (repo.id == alias) target = repo;
      }
      if (target == null || !target.synced) {
        syncError = l10n.discoverSyncFailedBanner(
          alias,
          l10n.discoverSyncFailedUnknown,
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(syncError)));
      }
    }
    if (syncError != null && mounted) {
      setState(() => _syncError = syncError);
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
    final present = packages.map((p) => p.category).toSet();
    final known = kDiscoverCategoryOrder.toSet();
    return <String>[
      for (final c in kDiscoverCategoryOrder)
        if (present.contains(c)) c,
      ...(present.difference(known).toList()..sort()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.discoverRoute,
      appBar: PageAppBar(
        title: Text(l10n.discoverTitle),
        actions: <Widget>[
          IconButton(
            key: AppKeys.discoverReload,
            tooltip: l10n.discoverReload,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: SafeSystemInsets(child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
    final catalog = _catalog;
    final packages = catalog?.packages ?? const <RepositoryPackageEntry>[];
    final repositories =
        catalog?.repositories ?? const <RepositoryCatalogRepository>[];
    final invalid =
        catalog?.invalidPackages ?? const <RepositoryInvalidPackage>[];
    final visible = packages
        .where(
          (p) =>
              p.matches(_query) &&
              (_category == null || p.category == _category),
        )
        .toList(growable: false);
    final official = _official;
    final officialConfigured = official?.configured ?? false;

    final sources = _SourcesSection(
      repositories: repositories,
      invalid: invalid,
      officialAlias: officialConfigured ? official?.alias ?? '' : null,
      busy: _addingOfficial,
      onSyncOfficial: _config == null ? null : _addOfficial,
    );
    // Healthy sources are background information; anything the user may need
    // to act on goes above the apps.
    final sourcesFirst =
        packages.isEmpty ||
        invalid.isNotEmpty ||
        repositories.any(
          (r) => r.error != null || r.branchMismatch || !r.synced,
        );

    final notices = <Widget>[
      if (_syncError != null)
        NoticeCard(
          key: AppKeys.discoverSyncError,
          tone: StatusTone.error,
          icon: Icons.error_outline,
          title: _syncError!,
        ),
      if (!officialConfigured)
        NoticeCard(
          key: AppKeys.discoverOfficialCard,
          tone: StatusTone.primary,
          icon: Icons.cloud_download_outlined,
          title: l10n.discoverOfficialTitle,
          body: l10n.discoverOfficialBody,
          action: _config == null
              ? null
              : FilledButton.icon(
                  key: AppKeys.discoverOfficialAdd,
                  onPressed: _addingOfficial ? null : _addOfficial,
                  icon: _addingOfficial
                      ? const _ButtonSpinner()
                      : const Icon(Icons.add),
                  label: Text(l10n.discoverOfficialAdd),
                ),
        ),
    ];

    return ReadableWidth(
      child: Column(
        children: <Widget>[
          if (packages.isNotEmpty) ..._searchHeader(context, packages),
          Expanded(
            child: CustomScrollView(
              key: AppKeys.discoverList,
              slivers: <Widget>[
                SliverList.list(
                  children: <Widget>[
                    for (final notice in notices)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: notice,
                      ),
                    if (sourcesFirst) sources,
                    if (packages.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Text(
                          l10n.discoverResultCount(
                            visible.length,
                            packages.length,
                          ),
                          key: AppKeys.discoverResultCount,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ),
                    if (catalog == null)
                      StateView(
                        key: AppKeys.discoverUnavailable,
                        icon: Icons.travel_explore,
                        title: l10n.discoverUnavailableTitle,
                        body: l10n.discoverUnavailableBody,
                      )
                    else if (packages.isEmpty)
                      StateView(
                        key: AppKeys.discoverEmpty,
                        icon: Icons.inventory_2_outlined,
                        title: l10n.discoverEmptyTitle,
                        body: officialConfigured
                            ? l10n.discoverEmptyConfiguredBody
                            : l10n.discoverEmptyBody,
                      )
                    else if (visible.isEmpty)
                      StateView(
                        key: AppKeys.discoverNoMatches,
                        icon: Icons.search_off,
                        title: l10n.discoverNoMatches,
                      ),
                  ],
                ),
                SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final entry = visible[index];
                    final selected = _tracked[entry.packageId];
                    final here =
                        selected == null || selected == entry.repositoryId;
                    final tracked =
                        here && _tracked.containsKey(entry.packageId);
                    return GroupedListItem(
                      first: index == 0,
                      last: index == visible.length - 1,
                      dividerIndent: 72,
                      child: _DiscoverPackageTile(
                        entry: entry,
                        tracked: tracked,
                        busy: _busy.contains(entry.packageId),
                        canEdit: here && _config != null,
                        onToggle: () => _toggleTrack(entry),
                        onOpen: tracked ? () => _openDetail(entry) : null,
                      ),
                    );
                  },
                ),
                if (!sourcesFirst) SliverToBoxAdapter(child: sources),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _searchHeader(
    BuildContext context,
    List<RepositoryPackageEntry> packages,
  ) {
    final l10n = AppLocalizations.of(context);
    return <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: SearchBar(
          key: AppKeys.discoverSearch,
          controller: _search,
          hintText: l10n.discoverSearchHint,
          leading: const Icon(Icons.search),
          elevation: const WidgetStatePropertyAll<double>(0),
          trailing: <Widget>[
            if (_query.isNotEmpty)
              IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() {
                  _search.clear();
                  _query = '';
                }),
              ),
          ],
          onChanged: (value) => setState(() => _query = value),
        ),
      ),
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                key: AppKeys.discoverFilter('all'),
                label: Text(l10n.filterAll),
                selected: _category == null,
                showCheckmark: false,
                onSelected: (_) => setState(() => _category = null),
              ),
            ),
            for (final c in _categories(packages))
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  key: AppKeys.discoverFilter(c),
                  label: Text(discoverCategoryLabel(c, l10n)),
                  selected: _category == c,
                  showCheckmark: false,
                  onSelected: (selected) =>
                      setState(() => _category = selected ? c : null),
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

class _ButtonSpinner extends StatelessWidget {
  const _ButtonSpinner();

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 16,
    height: 16,
    child: CircularProgressIndicator(strokeWidth: 2),
  );
}

class _DiscoverPackageTile extends StatelessWidget {
  const _DiscoverPackageTile({
    required this.entry,
    required this.tracked,
    required this.busy,
    required this.canEdit,
    required this.onToggle,
    required this.onOpen,
  });

  final RepositoryPackageEntry entry;
  final bool tracked;
  final bool busy;
  final bool canEdit;
  final VoidCallback onToggle;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Tells apart apps that share a name.
    final shortId = entry.packageId.split('/').last;
    return ListTile(
      key: AppKeys.discoverRow(entry.repositoryId, entry.packageId),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: narrowWindow(context)
          ? null
          : PackageAvatar(name: entry.displayName),
      title: Text(entry.displayName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            <String>[
              discoverCategoryLabel(entry.category, l10n),
              autogenRepositoryLabel(entry.repositoryId, l10n),
              for (final tag in entry.platforms) platformTagLabel(tag, l10n),
            ].join(' · '),
          ),
          if (shortId != entry.displayName)
            Text(shortId, style: Theme.of(context).textTheme.bodySmall),
          if (tracked)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: StatusBadge(
                key: AppKeys.discoverTrackedBadge(entry.packageId),
                label: l10n.discoverTrackedBadge,
                tone: StatusTone.primary,
              ),
            ),
        ],
      ),
      trailing: busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : tracked
          ? OutlinedButton(
              key: AppKeys.discoverTrackToggle(entry.packageId),
              onPressed: canEdit ? onToggle : null,
              child: Text(l10n.discoverUntrack),
            )
          : FilledButton.tonal(
              key: AppKeys.discoverTrackToggle(entry.packageId),
              onPressed: canEdit ? onToggle : null,
              child: Text(l10n.discoverTrack),
            ),
      onTap: onOpen,
    );
  }
}

/// Where the listed apps come from: one row per source, plus entries that
/// could not be read.
class _SourcesSection extends StatelessWidget {
  const _SourcesSection({
    required this.repositories,
    required this.invalid,
    required this.officialAlias,
    required this.busy,
    required this.onSyncOfficial,
  });

  final List<RepositoryCatalogRepository> repositories;
  final List<RepositoryInvalidPackage> invalid;

  /// Alias of the configured official source, or null when it is not set up.
  final String? officialAlias;
  final bool busy;
  final VoidCallback? onSyncOfficial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final alias = officialAlias;
    final officialListed = repositories.any((r) => r.id == alias);
    if (repositories.isEmpty && invalid.isEmpty && alias == null) {
      return const SizedBox.shrink();
    }
    return Column(
      key: AppKeys.discoverRepoStatus,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(l10n.navSources),
        GroupedCard(
          children: <Widget>[
            if (alias != null && !officialListed)
              ListTile(
                key: AppKeys.discoverOfficialCard,
                leading: const Icon(Icons.folder_outlined),
                title: Text(l10n.discoverOfficialTitle),
                subtitle: Text(
                  key: AppKeys.discoverOfficialConfigured,
                  l10n.discoverOfficialConfigured,
                ),
                trailing: _syncButton(l10n),
              ),
            for (final repo in repositories)
              _repositoryRow(context, repo, official: repo.id == alias),
            if (invalid.isNotEmpty) _invalidRow(context),
          ],
        ),
      ],
    );
  }

  Widget _syncButton(AppLocalizations l10n) => TextButton.icon(
    key: AppKeys.discoverOfficialAdd,
    onPressed: busy ? null : onSyncOfficial,
    icon: busy ? const _ButtonSpinner() : const Icon(Icons.sync),
    label: Text(l10n.discoverOfficialSync),
  );

  Widget _repositoryRow(
    BuildContext context,
    RepositoryCatalogRepository repo, {
    required bool official,
  }) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final branch = repo.checkedOutBranch ?? repo.syncGitBranch;
    return ListTile(
      key: AppKeys.discoverRepoStatusRow(repo.id),
      leading: Icon(
        repo.error != null
            ? Icons.error_outline
            : repo.synced
            ? Icons.folder_outlined
            : Icons.cloud_off_outlined,
        color: repo.error != null ? scheme.error : null,
      ),
      title: Text(
        official
            ? l10n.discoverOfficialTitle
            : autogenRepositoryLabel(repo.id, l10n),
        key: official ? AppKeys.discoverOfficialConfigured : null,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            <String>[
              repo.synced
                  ? l10n.discoverRepoSynced
                  : l10n.discoverRepoNotSynced,
              if (branch != null) l10n.discoverRepoBranch(branch),
              l10n.discoverRepoPackageCount(repo.packageCount),
            ].join(' · '),
          ),
          if (repo.branchMismatch)
            Text(
              l10n.discoverRepoBranchMismatch(
                repo.checkedOutBranch!,
                repo.syncGitBranch!,
              ),
              style: TextStyle(color: scheme.error),
            ),
          if (repo.error != null)
            Text(
              describeRawErrorText(repo.error!, l10n),
              style: TextStyle(color: scheme.error),
            ),
        ],
      ),
      trailing: official && onSyncOfficial != null ? _syncButton(l10n) : null,
    );
  }

  Widget _invalidRow(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ExpansionTile(
      key: AppKeys.discoverInvalidPackages,
      leading: Icon(
        Icons.warning_amber_outlined,
        color: theme.colorScheme.error,
      ),
      title: Text(l10n.discoverInvalidPackages(invalid.length)),
      shape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(56, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.discoverInvalidReason),
        for (final item in invalid)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              item.packageId ?? item.path,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
          ),
      ],
    );
  }
}
