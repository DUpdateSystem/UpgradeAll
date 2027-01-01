import 'system_packages_rpc.dart';
import '../getter_adapter.dart' show packagePlatforms;
import '../native_getter_adapter.dart';
import 'getter_config_rpc.dart';
import 'getter_rpc.dart';

/// Official Lua package repository (D3): `DUpdateSystem/UpgradeAll-rules`,
/// `packages/` tree on branch `lua-packages-v1`.
abstract final class OfficialLuaRepository {
  static const String alias = 'upgradeall-official';
  static const String syncUri =
      'https://github.com/DUpdateSystem/UpgradeAll-rules.git';
  static const String branch = 'lua-packages-v1';

  /// Lua packages live under `packages/` on `lua-packages-v1`; getter
  /// `b4b77df9` reads `<location>/<packages-subdir>` as the package root.
  static const String packagesSubdir = 'packages';
  static const String reposConfPath = 'etc/portage/repos.conf';
  static const String reposConfMemberPath =
      'etc/portage/repos.conf/upgradeall-official.conf';

  static final RegExp _officialUri = RegExp(
    r'DUpdateSystem/UpgradeAll-rules(\.git)?/?$',
    caseSensitive: false,
  );

  /// Alias of the repository whose `sync-uri` is UpgradeAll-rules, if any.
  static String? configuredAlias(String reposConfText) {
    String? section;
    for (final raw in reposConfText.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('#')) continue;
      final header = RegExp(r'^\[([^\]]+)\]$').firstMatch(line);
      if (header != null) {
        section = header.group(1);
        continue;
      }
      final uri = RegExp(r'^sync-uri\s*=\s*(\S+)').firstMatch(line);
      if (uri != null &&
          section != null &&
          _officialUri.hasMatch(uri.group(1)!)) {
        return section;
      }
    }
    return null;
  }

  static bool hasSection(String reposConfText, String alias) => RegExp(
    '^\\s*\\[${RegExp.escape(alias)}\\]\\s*\$',
    multiLine: true,
  ).hasMatch(reposConfText);

  /// Value of [key] in section [alias], or `null` when unset.
  static String? _sectionValue(String reposConfText, String alias, String key) {
    var inSection = false;
    final pattern = RegExp('^${RegExp.escape(key)}${r'\s*=\s*(\S+)'}');
    for (final raw in reposConfText.split('\n')) {
      final line = raw.trim();
      if (line.startsWith('#')) continue;
      final header = RegExp(r'^\[([^\]]+)\]$').firstMatch(line);
      if (header != null) {
        inSection = header.group(1) == alias;
        continue;
      }
      if (!inSection) continue;
      final match = pattern.firstMatch(line);
      if (match != null) return match.group(1);
    }
    return null;
  }

  /// `sync-git-branch` of section [alias], or `null` when unset.
  static String? sectionBranch(String reposConfText, String alias) =>
      _sectionValue(reposConfText, alias, 'sync-git-branch');

  /// `packages-subdir` of section [alias], or `null` when unset.
  static String? sectionPackagesSubdir(String reposConfText, String alias) =>
      _sectionValue(reposConfText, alias, 'packages-subdir');

  /// Returns [reposConfText] with [line] added at the end of section [alias].
  static String _insertIntoSection(
    String reposConfText,
    String alias,
    String line,
  ) {
    final lines = reposConfText.split('\n');
    final out = <String>[];
    var inSection = false;
    var inserted = false;
    void insert() {
      if (inSection && !inserted) {
        // Insert after the last non-blank line of the section.
        var at = out.length;
        while (at > 0 && out[at - 1].trim().isEmpty) {
          at--;
        }
        out.insert(at, line);
        inserted = true;
      }
    }

    for (final raw in lines) {
      final header = RegExp(r'^\s*\[([^\]]+)\]\s*$').firstMatch(raw);
      if (header != null) {
        insert();
        inSection = header.group(1) == alias;
      }
      out.add(raw);
    }
    insert();
    return out.join('\n');
  }

  /// Returns [reposConfText] with `sync-git-branch = lua-packages-v1` added to
  /// section [alias] when that section does not set a branch yet. Sections
  /// that already pin any branch are left untouched.
  static String ensureSectionBranch(String reposConfText, String alias) {
    if (sectionBranch(reposConfText, alias) != null) return reposConfText;
    return _insertIntoSection(
      reposConfText,
      alias,
      'sync-git-branch = $branch',
    );
  }

  /// Returns [reposConfText] with `packages-subdir = packages` added to
  /// section [alias] when that section does not set `packages-subdir` yet.
  /// Sections that already set any `packages-subdir` are left untouched.
  static String ensureSectionPackagesSubdir(
    String reposConfText,
    String alias,
  ) {
    if (sectionPackagesSubdir(reposConfText, alias) != null) {
      return reposConfText;
    }
    return _insertIntoSection(
      reposConfText,
      alias,
      'packages-subdir = $packagesSubdir',
    );
  }

  /// Adds the official `sync-git-branch` and `packages-subdir` defaults to
  /// section [alias] where they are missing.
  static String ensureSectionDefaults(String reposConfText, String alias) =>
      ensureSectionPackagesSubdir(
        ensureSectionBranch(reposConfText, alias),
        alias,
      );

  /// True when section [alias] lacks the official branch or packages subdir.
  static bool sectionNeedsDefaults(String reposConfText, String alias) =>
      sectionBranch(reposConfText, alias) == null ||
      sectionPackagesSubdir(reposConfText, alias) == null;

  static String sectionText(String alias) =>
      '[$alias]\n'
      'sync-type = git\n'
      'sync-uri = $syncUri\n'
      'sync-git-branch = $branch\n'
      'packages-subdir = $packagesSubdir\n'
      'auto-sync = yes\n';
}

class OfficialRepositoryStatus {
  const OfficialRepositoryStatus({required this.configured, this.alias});

  final bool configured;
  final String? alias;
}

class OfficialRepositoryAddResult {
  const OfficialRepositoryAddResult({
    required this.alias,
    required this.alreadyConfigured,
    required this.sync,
  });

  final String alias;
  final bool alreadyConfigured;
  final RepoSyncReport sync;
}

class _ReposConfState {
  const _ReposConfState({
    required this.text,
    required this.isDirectory,
    required this.members,
    this.file,
  });

  final String text;
  final bool isDirectory;
  final List<String> members;
  final FileReadResult? file;
}

/// Reads and writes `etc/portage/repos.conf` through getter's real
/// `config.classify`, `file.read` and `file.write`, then runs `repo.sync`.
class OfficialRepositoryPreset {
  const OfficialRepositoryPreset(this.client);

  final GetterConfigRpcClient client;

  Future<_ReposConfState> _read() async {
    final classified = await client.configClassify();
    const root = OfficialLuaRepository.reposConfPath;
    final members = <String>[
      for (final file in classified.files)
        if (file.path.startsWith('$root/') && file.exists && !file.isDirectory)
          file.path,
    ]..sort();
    final rootEntry = classified.findByPath(root);
    final isDirectory =
        (rootEntry?.isDirectory ?? false) ||
        members.isNotEmpty ||
        classified.directories.containsKey(root);
    if (isDirectory) {
      final texts = <String>[];
      for (final member in members) {
        final read = await client.fileRead(member);
        if (read.exists) texts.add(read.bytes);
      }
      return _ReposConfState(
        text: texts.join('\n'),
        isDirectory: true,
        members: members,
      );
    }
    final read = await client.fileRead(root);
    return _ReposConfState(
      text: read.exists ? read.bytes : '',
      isDirectory: false,
      members: const <String>[],
      file: read,
    );
  }

  Future<OfficialRepositoryStatus> status() async {
    final state = await _read();
    final alias = OfficialLuaRepository.configuredAlias(state.text);
    return OfficialRepositoryStatus(configured: alias != null, alias: alias);
  }

  static String _append(String existing, String addition) {
    if (existing.trim().isEmpty) return addition;
    return '${existing.trimRight()}\n\n$addition';
  }

  Future<void> _pinBranch(_ReposConfState state, String alias) async {
    final paths = state.isDirectory
        ? state.members
        : <String>[OfficialLuaRepository.reposConfPath];
    for (final path in paths) {
      final current = await client.fileRead(path);
      if (!current.exists ||
          OfficialLuaRepository.configuredAlias(current.bytes) != alias) {
        continue;
      }
      final updated = OfficialLuaRepository.ensureSectionDefaults(
        current.bytes,
        alias,
      );
      if (updated != current.bytes) {
        await client.fileWrite(
          path: path,
          bytes: updated,
          baseHash: current.baseHash,
        );
      }
      return;
    }
  }

  /// Adds the official repository when it is not configured yet, then syncs it
  /// with `repo.sync`. An official section that predates `sync-git-branch` or
  /// `packages-subdir` gets `sync-git-branch = lua-packages-v1` and/or
  /// `packages-subdir = packages` added before syncing.
  Future<OfficialRepositoryAddResult> addAndSync() async {
    final state = await _read();
    final existing = OfficialLuaRepository.configuredAlias(state.text);
    var alias = existing ?? OfficialLuaRepository.alias;
    if (existing == null) {
      if (state.isDirectory) {
        var path = OfficialLuaRepository.reposConfMemberPath;
        var current = await client.fileRead(path);
        if (current.exists &&
            OfficialLuaRepository.hasSection(current.bytes, alias)) {
          path = 'etc/portage/repos.conf/upgradeall-official-preset.conf';
          current = await client.fileRead(path);
        }
        await client.fileWrite(
          path: path,
          bytes: _append(
            current.exists ? current.bytes : '',
            OfficialLuaRepository.sectionText(alias),
          ),
          baseHash: current.baseHash,
        );
      } else {
        final current =
            state.file ??
            await client.fileRead(OfficialLuaRepository.reposConfPath);
        if (OfficialLuaRepository.hasSection(current.bytes, alias)) {
          // Same alias already used for a different URI: pick a free alias.
          var n = 2;
          while (OfficialLuaRepository.hasSection(current.bytes, '$alias-$n')) {
            n++;
          }
          alias = '$alias-$n';
        }
        await client.fileWrite(
          path: OfficialLuaRepository.reposConfPath,
          bytes: _append(
            current.exists ? current.bytes : '',
            OfficialLuaRepository.sectionText(alias),
          ),
          baseHash: current.baseHash,
        );
      }
    } else if (OfficialLuaRepository.sectionNeedsDefaults(state.text, alias)) {
      // Configured before `sync-git-branch` / `packages-subdir` existed: pin
      // lua-packages-v1 so repo.sync stops checking out the default branch
      // (`master`), and read packages from `packages/` so getter's loader and
      // `repo.packages` find the official `packages/<kind>/...` layout.
      await _pinBranch(state, alias);
    }
    final sync = await client.repoSync(repos: <String>[alias]);
    return OfficialRepositoryAddResult(
      alias: alias,
      alreadyConfigured: existing != null,
      sync: sync,
    );
  }
}

/// One package directory found in a configured repository.
class RepositoryPackageEntry {
  const RepositoryPackageEntry({
    required this.repositoryId,
    required this.packageId,
    required this.displayName,
    this.type,
    this.platforms = const [],
  });

  final List<String> platforms;

  final String repositoryId;
  final String packageId;
  final String displayName;
  final String? type;

  bool get isMagiskModule =>
      type == 'magisk:module' || packageId.split('/').contains('magisk');

  /// Provider / category used by the Discover filter chips.
  String get category {
    if (isMagiskModule) return 'magisk';
    final parts = packageId.split('/');
    if (parts.isNotEmpty && parts.first == 'lsposed') return 'lsposed';
    if (parts.length >= 2 && parts.first == 'generic') {
      if (parts.length >= 4 && (parts[1] == 'github' || parts[1] == 'gitlab')) {
        return parts[1];
      }
      if (packageId == 'generic/nodejs') return 'nodejs';
    }
    if (parts.length >= 3 &&
        (parts.first == 'linux' || parts.first == 'freebsd')) {
      final manager = SystemPackageManager.tryParse(parts[1]);
      if (manager != null) return manager.id;
    }
    if (parts.length >= 2) {
      final manager = SystemPackageManager.tryParse(parts.first);
      if (manager != null) return manager.id;
    }
    if (parts.length >= 2 && parts.first == 'android') {
      return switch (parts[1]) {
        'github' => 'github',
        'gitlab' => 'gitlab',
        'f-droid' || 'fdroid' => 'fdroid',
        'izzyondroid' => 'izzyondroid',
        'google-play' || 'google_play' => 'google_play',
        'coolapk' => 'coolapk',
        'lsposed' => 'lsposed',
        _ => parts[1],
      };
    }
    return parts.length > 1 ? parts.first : 'other';
  }

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return packageId.toLowerCase().contains(q) ||
        displayName.toLowerCase().contains(q) ||
        platforms.any((tag) => tag.contains(q)) ||
        category.toLowerCase().contains(q) ||
        repositoryId.toLowerCase().contains(q);
  }

  factory RepositoryPackageEntry.fromJson(Map<String, Object?> json) =>
      RepositoryPackageEntry(
        repositoryId: json['repository_id'] as String? ?? '',
        packageId: json['package_id'] as String? ?? '',
        displayName:
            json['display_name'] as String? ??
            json['package_id'] as String? ??
            '',
        type: json['type'] as String?,
        platforms: packagePlatforms(json),
      );
}

class RepositoryCatalogRepository {
  const RepositoryCatalogRepository({
    required this.id,
    required this.synced,
    required this.packageCount,
    this.location,
    this.syncGitBranch,
    this.checkedOutBranch,
    this.packagesSubdir,
    this.revision,
    this.error,
  });

  final String id;
  final bool synced;
  final int packageCount;
  final String? location;

  /// `sync-git-branch` configured in `repos.conf`, if any.
  final String? syncGitBranch;

  /// Branch currently checked out in the git work tree, if any.
  final String? checkedOutBranch;

  /// `packages-subdir` configured in `repos.conf`, if any (getter `b4b77df9`
  /// scans `<location>/<packages-subdir>` for packages).
  final String? packagesSubdir;
  final String? revision;
  final String? error;

  /// True when a branch is configured and the checkout is on another branch.
  bool get branchMismatch =>
      synced &&
      syncGitBranch != null &&
      checkedOutBranch != null &&
      syncGitBranch != checkedOutBranch;

  RepositoryCatalogRepository copyWith({int? packageCount}) =>
      RepositoryCatalogRepository(
        id: id,
        synced: synced,
        packageCount: packageCount ?? this.packageCount,
        location: location,
        syncGitBranch: syncGitBranch,
        checkedOutBranch: checkedOutBranch,
        packagesSubdir: packagesSubdir,
        revision: revision,
        error: error,
      );

  /// Parses one `repo.packages` `repos[]` entry.
  factory RepositoryCatalogRepository.fromJson(Map<String, Object?> json) =>
      RepositoryCatalogRepository(
        id: json['repo'] as String? ?? json['id'] as String? ?? '',
        synced: json['synced'] as bool? ?? false,
        packageCount: (json['package_count'] as num?)?.toInt() ?? 0,
        location: json['location'] as String?,
        syncGitBranch: json['sync_git_branch'] as String?,
        checkedOutBranch: json['checked_out_branch'] as String?,
        packagesSubdir: json['packages_subdir'] as String?,
        revision: json['revision'] as String?,
        error: json['error'] as String?,
      );
}

/// One `repo.packages` `invalid_packages[]` diagnostic.
class RepositoryInvalidPackage {
  const RepositoryInvalidPackage({
    required this.repositoryId,
    required this.path,
    required this.reason,
    this.packageId,
  });

  final String repositoryId;
  final String path;
  final String reason;
  final String? packageId;

  /// True when the package sits under the official `packages/` tree, which
  /// getter's loader reads as package kind `packages`.
  bool get isPackagesTree => path == 'packages' || path.startsWith('packages/');

  factory RepositoryInvalidPackage.fromJson(Map<String, Object?> json) =>
      RepositoryInvalidPackage(
        repositoryId: json['repo'] as String? ?? '',
        path: json['path'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        packageId: json['id'] as String?,
      );
}

class RepositoryCatalog {
  const RepositoryCatalog({
    required this.repositories,
    required this.packages,
    this.invalidPackages = const <RepositoryInvalidPackage>[],
  });

  final List<RepositoryCatalogRepository> repositories;
  final List<RepositoryPackageEntry> packages;
  final List<RepositoryInvalidPackage> invalidPackages;

  bool get hasPackages => packages.isNotEmpty;
}

/// Source of repository package listings.
///
/// Backed by getter's cross-platform read-only `repo.packages` JSON-RPC
/// method (getter `35f504d8`), available on Android and remote devices.
abstract interface class RepositoryCatalogSource {
  Future<RepositoryCatalog> listRepositoryPackages();
}

RepositoryCatalogSource? repositoryCatalogSourceFor(Object getter) {
  if (getter is RepositoryCatalogSource) {
    return getter;
  }
  if (getter is GetterRpcClient) {
    return RpcRepositoryCatalog(
      getter,
      nestedPackagesFallback: getter is NativeGetterAdapter
          ? () async => parseRepositoryCatalog(
              await getter.invokeReadOperation('repository_package_list'),
            )
          : null,
    );
  }
  return null;
}

/// Lists repository packages with getter `repo.packages`.
///
/// getter `35f504d8` discovers packages from the checkout root, so the
/// official `lua-packages-v1` layout (`packages/<kind>/...`) comes back as
/// invalid packages (`unsupported package kind 'packages'`). The Android
/// bridge read operation `repository_package_list` reads that `packages/`
/// tree as the package root, so on Android it fills in repositories whose
/// `repo.packages` result is empty while reporting such diagnostics.
class RpcRepositoryCatalog implements RepositoryCatalogSource {
  const RpcRepositoryCatalog(this.rpc, {this.nestedPackagesFallback});

  final GetterRpcClient rpc;
  final Future<RepositoryCatalog> Function()? nestedPackagesFallback;

  @override
  Future<RepositoryCatalog> listRepositoryPackages() async {
    final catalog = parseRepoPackages(await rpc.jsonRpcMap('repo.packages'));
    final fallback = nestedPackagesFallback;
    if (fallback == null) return catalog;
    final listed = catalog.packages.map((p) => p.repositoryId).toSet();
    final nestedRepos = <String>{
      for (final invalid in catalog.invalidPackages)
        if (invalid.isPackagesTree && !listed.contains(invalid.repositoryId))
          invalid.repositoryId,
    };
    if (nestedRepos.isEmpty) return catalog;
    final RepositoryCatalog bridge;
    try {
      bridge = await fallback();
    } catch (_) {
      return catalog;
    }
    final added = bridge.packages
        .where((p) => nestedRepos.contains(p.repositoryId))
        .toList(growable: false);
    if (added.isEmpty) return catalog;
    final counts = <String, int>{};
    for (final p in added) {
      counts[p.repositoryId] = (counts[p.repositoryId] ?? 0) + 1;
    }
    return RepositoryCatalog(
      repositories: <RepositoryCatalogRepository>[
        for (final repo in catalog.repositories)
          counts.containsKey(repo.id)
              ? repo.copyWith(packageCount: counts[repo.id])
              : repo,
      ],
      packages: <RepositoryPackageEntry>[...catalog.packages, ...added],
      invalidPackages: catalog.invalidPackages
          .where(
            (invalid) =>
                !(invalid.isPackagesTree &&
                    counts.containsKey(invalid.repositoryId)),
          )
          .toList(growable: false),
    );
  }
}

List<Map<String, Object?>> _maps(Object? raw) => raw is List
    ? <Map<String, Object?>>[
        for (final item in raw)
          if (item is Map) item.cast<String, Object?>(),
      ]
    : const <Map<String, Object?>>[];

/// Parses a getter `repo.packages` result.
RepositoryCatalog parseRepoPackages(Map<String, Object?> data) {
  return RepositoryCatalog(
    repositories: _maps(
      data['repos'],
    ).map(RepositoryCatalogRepository.fromJson).toList(growable: false),
    packages: <RepositoryPackageEntry>[
      for (final json in _maps(data['packages']))
        RepositoryPackageEntry(
          repositoryId: json['repo'] as String? ?? '',
          packageId: json['id'] as String? ?? '',
          displayName:
              json['display_name'] as String? ?? json['id'] as String? ?? '',
          type: json['type'] as String?,
          platforms: packagePlatforms(json),
        ),
    ],
    invalidPackages: _maps(
      data['invalid_packages'],
    ).map(RepositoryInvalidPackage.fromJson).toList(growable: false),
  );
}

/// Parses the Android bridge `repository_package_list` payload.
RepositoryCatalog parseRepositoryCatalog(Map<String, Object?> data) {
  return RepositoryCatalog(
    repositories: <RepositoryCatalogRepository>[
      for (final json in _maps(data['repositories']))
        RepositoryCatalogRepository(
          id: json['id'] as String? ?? '',
          synced: json['synced'] as bool? ?? false,
          packageCount: (json['package_count'] as num?)?.toInt() ?? 0,
        ),
    ],
    packages: _maps(
      data['packages'],
    ).map(RepositoryPackageEntry.fromJson).toList(growable: false),
  );
}

/// Tracked package ids from getter `world.list`.
Future<Set<String>> listTrackedPackageIds(GetterRpcClient rpc) async =>
    (await listTrackedRepositories(rpc)).keys.toSet();

/// Keep the source selected by getter, including an unresolved explicit binding.
Future<Map<String, String?>> listTrackedRepositories(
  GetterRpcClient rpc,
) async {
  final result = await rpc.jsonRpcMap('world.list');
  final entries = result['entries'];
  final tracked = <String, String?>{};
  if (entries is List) {
    for (final entry in entries) {
      if (entry is Map && entry['package_id'] is String) {
        tracked.putIfAbsent(
          entry['package_id'] as String,
          () =>
              (entry['repository'] ?? entry['resolved_repository']) as String?,
        );
      }
    }
  }
  return tracked;
}

/// Adds [packageId] to `world` with `atom.add` (fresh `base_hash` from
/// `config.list_entries`).
Future<void> trackPackageInWorld(
  GetterConfigRpcClient client,
  String packageId, {
  String? repositoryId,
}) async {
  final entries = await client.configListEntries('world');
  await client.atomAdd(
    file: 'world',
    atom: repositoryId == null ? packageId : '$packageId::$repositoryId',
    baseHash: entries.baseHash,
  );
}

/// Removes every `world` entry for [packageId] with `atom.remove`.
Future<void> untrackPackageFromWorld(
  GetterConfigRpcClient client,
  String packageId,
) async {
  final entries = await client.configListEntries('world');
  final matches =
      entries.entries
          .where((e) => !e.isSetInclude && e.packageId == packageId)
          .toList()
        ..sort((a, b) => b.line.compareTo(a.line));
  var hash = entries.baseHash;
  for (final entry in matches) {
    final result = await client.atomRemove(
      file: 'world',
      atom: entry.atom ?? packageId,
      line: entry.line,
      baseHash: hash,
    );
    hash = result.baseHash;
  }
}
