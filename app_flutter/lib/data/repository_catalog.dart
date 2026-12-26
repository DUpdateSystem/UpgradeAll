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

  static String sectionText(String alias) =>
      '[$alias]\n'
      'sync-type = git\n'
      'sync-uri = $syncUri\n'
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

  /// Adds the official repository when it is not configured yet, then syncs it
  /// with `repo.sync`.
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
  });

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
      );
}

class RepositoryCatalogRepository {
  const RepositoryCatalogRepository({
    required this.id,
    required this.synced,
    required this.packageCount,
  });

  final String id;
  final bool synced;
  final int packageCount;

  factory RepositoryCatalogRepository.fromJson(Map<String, Object?> json) =>
      RepositoryCatalogRepository(
        id: json['id'] as String? ?? '',
        synced: json['synced'] as bool? ?? false,
        packageCount: (json['package_count'] as num?)?.toInt() ?? 0,
      );
}

class RepositoryCatalog {
  const RepositoryCatalog({required this.repositories, required this.packages});

  final List<RepositoryCatalogRepository> repositories;
  final List<RepositoryPackageEntry> packages;

  bool get hasPackages => packages.isNotEmpty;
}

/// Source of repository package listings.
///
/// On Android this is backed by the bridge read operation
/// `repository_package_list`, which walks each configured repository with
/// getter's own `RepositoryPackageDirectoryLayout` loader. Getter `98b8aeec`
/// exposes no `package.list`-style JSON-RPC method.
abstract interface class RepositoryCatalogSource {
  Future<RepositoryCatalog> listRepositoryPackages();
}

RepositoryCatalogSource? repositoryCatalogSourceFor(Object getter) {
  if (getter is RepositoryCatalogSource) {
    return getter;
  }
  if (getter is MethodChannelGetterAdapter) {
    return _BridgeRepositoryCatalog(getter);
  }
  return null;
}

class _BridgeRepositoryCatalog implements RepositoryCatalogSource {
  const _BridgeRepositoryCatalog(this.adapter);

  final MethodChannelGetterAdapter adapter;

  @override
  Future<RepositoryCatalog> listRepositoryPackages() async {
    final data = await adapter.invokeReadOperation('repository_package_list');
    return parseRepositoryCatalog(data);
  }
}

RepositoryCatalog parseRepositoryCatalog(Map<String, Object?> data) {
  List<Map<String, Object?>> maps(Object? raw) => raw is List
      ? <Map<String, Object?>>[
          for (final item in raw)
            if (item is Map) item.cast<String, Object?>(),
        ]
      : const <Map<String, Object?>>[];
  return RepositoryCatalog(
    repositories: maps(
      data['repositories'],
    ).map(RepositoryCatalogRepository.fromJson).toList(growable: false),
    packages: maps(
      data['packages'],
    ).map(RepositoryPackageEntry.fromJson).toList(growable: false),
  );
}

/// Tracked package ids from getter `world.list`.
Future<Set<String>> listTrackedPackageIds(GetterRpcClient rpc) async {
  final result = await rpc.jsonRpcMap('world.list');
  final entries = result['entries'];
  return <String>{
    if (entries is List)
      for (final entry in entries)
        if (entry is Map && entry['package_id'] is String)
          entry['package_id'] as String,
  };
}

/// Adds [packageId] to `world` with `atom.add` (fresh `base_hash` from
/// `config.list_entries`).
Future<void> trackPackageInWorld(
  GetterConfigRpcClient client,
  String packageId,
) async {
  final entries = await client.configListEntries('world');
  await client.atomAdd(
    file: 'world',
    atom: packageId,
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
