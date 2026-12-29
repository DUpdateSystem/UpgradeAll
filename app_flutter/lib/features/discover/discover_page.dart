import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../data/repository_catalog.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/ui_labels.dart';
import '../../shared/package_display.dart';
import '../../shared/window_size.dart';
import '../../shared/widgets.dart';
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
  Set<String> _tracked = <String>{};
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
      var tracked = <String>{};
      if (getter is GetterRpcClient) {
        try {
          tracked = await listTrackedPackageIds(getter as GetterRpcClient);
        } catch (_) {
          tracked = <String>{};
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
    final wasTracked = _tracked.contains(id);
    setState(() => _busy.add(id));
    try {
      if (wasTracked) {
        await untrackPackageFromWorld(config, id);
      } else {
        await trackPackageInWorld(config, id);
      }
      if (!mounted) return;
      setState(() {
        if (wasTracked) {
          _tracked.remove(id);
        } else {
          _tracked.add(id);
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
        if (app.id == entry.packageId) {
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
          ),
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
      appBar: AppBar(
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
      );
    }
    final catalog = _catalog;
    final packages = catalog?.packages ?? const <RepositoryPackageEntry>[];
    final categories = _categories(packages);
    final visible = packages
        .where(
          (p) =>
              p.matches(_query) &&
              (_category == null || p.category == _category),
        )
        .toList(growable: false);
    final officialConfigured = _official?.configured ?? false;

    return ReadableWidth(
      child: Column(
        children: <Widget>[
          _OfficialRepositoryCard(
            configured: officialConfigured,
            alias: _official?.alias,
            busy: _addingOfficial,
            available: _config != null,
            onAdd: _addOfficial,
          ),
          if (_syncError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                key: AppKeys.discoverSyncError,
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    _syncError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ),
          if (catalog != null && catalog.repositories.isNotEmpty)
            _RepositoryStatusList(repositories: catalog.repositories),
          if (catalog != null && catalog.invalidPackages.isNotEmpty)
            _InvalidPackagesNotice(invalid: catalog.invalidPackages),
          if (catalog == null)
            Expanded(
              child: StateView(
                key: AppKeys.discoverUnavailable,
                icon: Icons.travel_explore,
                title: l10n.discoverUnavailableTitle,
                body: l10n.discoverUnavailableBody,
              ),
            )
          else if (packages.isEmpty)
            Expanded(
              child: StateView(
                key: AppKeys.discoverEmpty,
                icon: Icons.inventory_2_outlined,
                title: l10n.discoverEmptyTitle,
                body: officialConfigured
                    ? l10n.discoverEmptyConfiguredBody
                    : l10n.discoverEmptyBody,
              ),
            )
          else ...<Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchBar(
                key: AppKeys.discoverSearch,
                controller: _search,
                hintText: l10n.discoverSearchHint,
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll<double>(0),
                trailing: <Widget>[
                  if (_query.isNotEmpty)
                    IconButton(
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
                  for (final c in categories)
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
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.discoverResultCount(visible.length, packages.length),
                  key: AppKeys.discoverResultCount,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? StateView(
                      key: AppKeys.discoverNoMatches,
                      icon: Icons.search_off,
                      title: l10n.discoverNoMatches,
                    )
                  : ListView.builder(
                      key: AppKeys.discoverList,
                      padding: const EdgeInsets.only(bottom: 32),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final entry = visible[index];
                        final tracked = _tracked.contains(entry.packageId);
                        return _DiscoverPackageTile(
                          entry: entry,
                          tracked: tracked,
                          busy: _busy.contains(entry.packageId),
                          canEdit: _config != null,
                          onToggle: () => _toggleTrack(entry),
                          onOpen: tracked ? () => _openDetail(entry) : null,
                        );
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OfficialRepositoryCard extends StatelessWidget {
  const _OfficialRepositoryCard({
    required this.configured,
    required this.alias,
    required this.busy,
    required this.available,
    required this.onAdd,
  });

  final bool configured;
  final String? alias;
  final bool busy;
  final bool available;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Card(
        key: AppKeys.discoverOfficialCard,
        color: scheme.secondaryContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(Icons.cloud_download_outlined),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.discoverOfficialTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (configured)
                    StatusBadge(
                      key: AppKeys.discoverOfficialConfigured,
                      label: l10n.discoverOfficialConfigured,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                configured
                    ? l10n.discoverOfficialConfiguredBody(alias ?? '')
                    : l10n.discoverOfficialBody,
              ),
              const SizedBox(height: 4),
              Text(
                '${OfficialLuaRepository.syncUri} · '
                '${OfficialLuaRepository.branch}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontFamily: 'monospace',
                ),
              ),
              if (available) ...<Widget>[
                const SizedBox(height: 12),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.tonalIcon(
                    key: AppKeys.discoverOfficialAdd,
                    onPressed: busy ? null : onAdd,
                    icon: busy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(configured ? Icons.sync : Icons.add),
                    label: Text(
                      configured
                          ? l10n.discoverOfficialSync
                          : l10n.discoverOfficialAdd,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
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
    final theme = Theme.of(context);
    return ListTile(
      key: AppKeys.discoverRow(entry.repositoryId, entry.packageId),
      leading: CircleAvatar(
        child: Icon(
          entry.isMagiskModule ? Icons.extension_outlined : Icons.android,
        ),
      ),
      title: Text(entry.displayName),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            entry.packageId,
            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: <Widget>[
              StatusBadge(
                label: discoverCategoryLabel(entry.category, l10n),
                tone: StatusTone.neutral,
              ),
              StatusBadge(
                label: repositoryDisplayName(entry.repositoryId, l10n),
                tone: StatusTone.neutral,
              ),
              if (tracked)
                StatusBadge(
                  key: AppKeys.discoverTrackedBadge(entry.packageId),
                  label: l10n.discoverTrackedBadge,
                ),
            ],
          ),
        ],
      ),
      isThreeLine: true,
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

class _RepositoryStatusList extends StatelessWidget {
  const _RepositoryStatusList({required this.repositories});

  final List<RepositoryCatalogRepository> repositories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(
        key: AppKeys.discoverRepoStatus,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final repo in repositories)
            Padding(
              key: AppKeys.discoverRepoStatusRow(repo.id),
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    repo.error != null
                        ? Icons.error_outline
                        : repo.synced
                        ? Icons.folder_outlined
                        : Icons.cloud_off_outlined,
                    size: 18,
                    color: repo.error != null
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          <String>[
                            const <String>{
                                  'local',
                                  'official',
                                  'autogen',
                                }.contains(repo.id)
                                ? repositoryDisplayName(repo.id, l10n)
                                : repo.id,
                            repo.synced
                                ? l10n.discoverRepoSynced
                                : l10n.discoverRepoNotSynced,
                            if (repo.checkedOutBranch != null)
                              l10n.discoverRepoBranch(repo.checkedOutBranch!)
                            else if (repo.syncGitBranch != null)
                              l10n.discoverRepoBranch(repo.syncGitBranch!),
                            l10n.discoverRepoPackageCount(repo.packageCount),
                          ].join(' · '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (repo.branchMismatch)
                          Text(
                            l10n.discoverRepoBranchMismatch(
                              repo.checkedOutBranch!,
                              repo.syncGitBranch!,
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        if (repo.error != null)
                          Text(
                            stripInternalErrorPrefixes(repo.error!),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InvalidPackagesNotice extends StatelessWidget {
  const _InvalidPackagesNotice({required this.invalid});

  final List<RepositoryInvalidPackage> invalid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: ExpansionTile(
        key: AppKeys.discoverInvalidPackages,
        leading: Icon(Icons.warning_amber_outlined, color: scheme.error),
        title: Text(l10n.discoverInvalidPackages(invalid.length)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: <Widget>[
          for (final item in invalid)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${item.packageId ?? item.path}\n${l10n.discoverInvalidReason}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
