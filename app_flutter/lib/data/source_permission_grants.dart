// ignore_for_file: prefer_initializing_formals

/// Source and script permission grants backed by getter's `permissions.*`
/// JSON-RPC (`etc/permissions`).
///
/// Built-in sources start with nothing granted (ADR-0015). When bound to a
/// [GetterRpcClient], getter's `etc/permissions` text file is the sole
/// authority — there is no second local cache in SharedPreferences or files.
/// Widget tests using non-RPC fakes (such as `DemoGetterAdapter`) can leave
/// [rpcClient] unset to use an isolated in-memory test store.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'getter_rpc.dart';
import 'proposed_getter_api.dart';

/// Script permission id getter validates on package metadata.
abstract final class SourcePermissionIds {
  static const network = 'allow_free_network';
  static const requiredPrefix = 'getter.permission_required:';
}

/// Extracts missing permission ids from a getter `permission_required`
/// diagnostic or exception string, or returns null when absent.
List<String>? parsePermissionRequiredIds(String? text) {
  if (text == null) return null;
  final start = text.indexOf(SourcePermissionIds.requiredPrefix);
  if (start < 0) return null;
  final rest = text.substring(
    start + SourcePermissionIds.requiredPrefix.length,
  );
  final end = rest.indexOf(RegExp(r'''[\s"')]'''));
  final raw = end < 0 ? rest : rest.substring(0, end);
  final ids = raw
      .split(',')
      .map((id) => id.trim())
      .where((id) => id.isNotEmpty)
      .toList(growable: false);
  return ids;
}

/// One permission entry returned by getter's `permissions.list` RPC.
class PermissionStatusRecord {
  const PermissionStatusRecord({
    required this.id,
    required this.requested,
    required this.granted,
    required this.subjects,
  });

  final String id;
  final bool requested;
  final bool granted;
  final List<String> subjects;

  factory PermissionStatusRecord.fromJson(Map<String, Object?> json) {
    final rawSubjects = json['subjects'];
    final subjects = rawSubjects is List
        ? rawSubjects.whereType<String>().toList(growable: false)
        : const <String>[];
    return PermissionStatusRecord(
      id: json['id'] as String? ?? '',
      requested: json['requested'] as bool? ?? false,
      granted: json['granted'] as bool? ?? false,
      subjects: subjects,
    );
  }
}

/// Permission request summary for one source (built-in or extra).
class SourcePermissionProfile {
  const SourcePermissionProfile({
    required this.id,
    required this.name,
    required this.builtin,
    required this.requested,
  });

  final String id;
  final String name;

  /// Shipped with getter (GitHub, F-Droid, etc.). Still not pre-granted.
  final bool builtin;

  /// Permission ids this source asks for. Order is display order.
  final List<String> requested;

  bool get requestsNetwork =>
      requested.contains(SourcePermissionIds.network) ||
      requested.any((id) => id.startsWith('network:host:'));

  List<String> pending(SourcePermissionGrantStore store) => <String>[
    for (final id in requested)
      if (!store.isSourceGranted(id: id, sourceId: this.id)) id,
  ];

  static SourcePermissionProfile fromProvider(ProviderSummary provider) {
    return SourcePermissionProfile(
      id: provider.id,
      name: provider.name,
      builtin: provider.kind == 'builtin',
      requested: <String>[
        if (provider.requiresNetwork) SourcePermissionIds.network,
      ],
    );
  }
}

/// One line in the confirmation sheet. [packageId] set means a package
/// install permission; otherwise the grant is for the whole source.
class PendingGrant {
  const PendingGrant({
    required this.sectionId,
    required this.sectionTitle,
    required this.permissionId,
    this.packageId,
  });

  final String sectionId;
  final String sectionTitle;
  final String permissionId;
  final String? packageId;

  String get dedupeKey => '$sectionId|$permissionId|${packageId ?? ''}';
}

/// Human-readable permission name. Raw ids (`network:host:*`, `source:*` …)
/// are turned into plain sentences so ordinary users can understand them.
String permissionDisplayName(String permissionId, AppLocalizations l10n) {
  if (permissionId == SourcePermissionIds.network) {
    return l10n.freeNetworkPermission;
  }
  if (permissionId.startsWith('network:host:')) {
    return l10n.permissionConnectHost(
      permissionId.substring('network:host:'.length),
    );
  }
  if (permissionId.startsWith('source:')) {
    final sourceId = permissionId.substring('source:'.length);
    return l10n.permissionUseSource(sourceDisplayName(sourceId));
  }
  if (permissionId.startsWith('install:')) {
    return l10n.permissionInstallPackage(
      permissionId.substring('install:'.length),
    );
  }
  if (permissionId == 'hook:postsync') return l10n.permissionHookPostsync;
  if (permissionId == 'hook:repo-postsync') {
    return l10n.permissionHookRepoPostsync;
  }
  if (permissionId.startsWith('bridge:')) {
    return l10n.permissionBridge(permissionId.substring('bridge:'.length));
  }
  return permissionId;
}

/// Brand name of a built-in source, or [sourceId] when it is not built in.
String sourceDisplayName(String sourceId) =>
    _builtinSourceDisplayNames[sourceId] ?? sourceId;

const Map<String, String> _builtinSourceDisplayNames = <String, String>{
  'github': 'GitHub',
  'github:accelerator': 'GitHub (Accelerator)',
  'gitlab': 'GitLab',
  'gitlab-commit': 'GitLab (Commit)',
  'codeberg': 'Codeberg',
  'gitea': 'Gitea / Forgejo',
  'git': 'Git (Tags)',
  'fdroid': 'F-Droid',
  'fdroid:izzyondroid': 'IzzyOnDroid',
  'lsposed': 'LSPosed',
  'coolapk': 'CoolApk',
};

/// Permission grant store.
///
/// When bound to a [GetterRpcClient] (either via the constructor or discovered
/// in [ensureCatalog]), every read and mutation goes through getter's
/// `permissions.list`, `permissions.grant`, `permissions.revoke`, and
/// `permissions.grantAllPending` RPC methods so `etc/permissions` is the sole
/// authority. Without an RPC client, operates purely in memory for tests and
/// pure-Dart demos. Never starts pre-granted, including for built-in sources.
class SourcePermissionGrantStore extends ChangeNotifier {
  SourcePermissionGrantStore({GetterRpcClient? rpcClient})
    : _rpcClient = rpcClient;

  GetterRpcClient? _rpcClient;
  final List<SourcePermissionProfile> _profiles = <SourcePermissionProfile>[];
  final List<PermissionStatusRecord> _statuses = <PermissionStatusRecord>[];
  final List<String> _pendingIds = <String>[];
  final Set<String> _grantedIds = <String>{};
  final Set<String> _sourceGrants = <String>{};
  final Set<String> _packageGrants = <String>{};
  final Map<String, String> _providerNames = <String, String>{};
  String? _permissionsFilePath;
  Future<void>? _catalogLoad;

  /// True when backed by getter's `permissions.*` JSON-RPC.
  bool get hasRpc => _rpcClient != null;

  /// Path to getter's authoritative `etc/permissions` file, when reported by
  /// `permissions.list`.
  String? get permissionsFilePath => _permissionsFilePath;

  List<PermissionStatusRecord> get statuses =>
      List<PermissionStatusRecord>.unmodifiable(_statuses);

  List<String> get pendingIds => List<String>.unmodifiable(_pendingIds);

  Set<String> get grantedIds => Set<String>.unmodifiable(_grantedIds);

  /// Permissions that are not attached to any source: script-level /
  /// package-level / hook permissions such as `allow_free_network`.
  ///
  /// getter reports `allow_free_network` with `script:<package>:<file>`
  /// subjects, which [_applyPermissionListJson] skips when grouping by source,
  /// so these must be listed separately or they can never be granted from the
  /// UI. `allow_free_network` is always included here, even when a source also
  /// requests it. Without RPC, falls back to `allow_free_network` requested by
  /// any in-memory profile.
  List<PermissionStatusRecord> get globalPermissions {
    final out = <PermissionStatusRecord>[];
    final seen = <String>{};
    for (final record in _statuses) {
      if (!record.requested && !record.granted) continue;
      final global =
          record.id == SourcePermissionIds.network ||
          record.id.startsWith('install:') ||
          record.id.startsWith('hook:') ||
          record.subjects.isEmpty ||
          record.subjects.every(_isPackageOrHookSubject);
      if (global && seen.add(record.id)) out.add(record);
    }
    if (!hasRpc) {
      final requested = _profiles.any(
        (profile) => profile.requested.contains(SourcePermissionIds.network),
      );
      if (requested && seen.add(SourcePermissionIds.network)) {
        final granted = _sourceGrants.any(
          (key) => key.endsWith('|${SourcePermissionIds.network}'),
        );
        out.add(
          PermissionStatusRecord(
            id: SourcePermissionIds.network,
            requested: true,
            granted: granted,
            subjects: const <String>[],
          ),
        );
      }
    }
    // Pending first, then by id, so items waiting for approval are on top.
    out.sort((a, b) {
      final ap = a.granted ? 1 : 0;
      final bp = b.granted ? 1 : 0;
      if (ap != bp) return ap - bp;
      if (a.id == SourcePermissionIds.network) return -1;
      if (b.id == SourcePermissionIds.network) return 1;
      return a.id.compareTo(b.id);
    });
    return out;
  }

  /// Every permission id still waiting for approval, including script-level
  /// permissions that no source profile lists.
  Set<String> get allPendingPermissionIds {
    final ids = <String>{};
    if (hasRpc) {
      ids.addAll(_pendingIds);
      for (final record in _statuses) {
        if (record.requested && !record.granted) ids.add(record.id);
      }
      return ids;
    }
    for (final profile in _profiles) {
      ids.addAll(profile.pending(this));
    }
    return ids;
  }

  /// Every permission id that is currently granted.
  Set<String> get allGrantedPermissionIds {
    if (hasRpc) return <String>{..._grantedIds};
    return <String>{
      for (final key in _sourceGrants) key.split('|').last,
      for (final key in _packageGrants) key.split('|').last,
    };
  }

  bool isPermissionGranted(String permissionId) => hasRpc
      ? _grantedIds.contains(permissionId)
      : _sourceGrants.any((key) => key.endsWith('|$permissionId')) ||
            _packageGrants.any((key) => key.endsWith('|$permissionId'));

  /// Confirmation lines for every pending permission, script-level included.
  List<PendingGrant> pendingAllGrants() {
    final lines = pendingForProfiles(_profiles);
    final covered = <String>{for (final line in lines) line.permissionId};
    for (final id in allPendingPermissionIds.toList()..sort()) {
      if (covered.add(id)) {
        lines.add(
          PendingGrant(sectionId: id, sectionTitle: '', permissionId: id),
        );
      }
    }
    return lines;
  }

  /// Every ungranted permission needed by [packageId], collected into one
  /// deduplicated list for a single ADR-0015 confirmation sheet.
  List<PendingGrant> pendingGrantsForPackage({
    required String packageId,
    required String packageName,
    bool hasFreeNetworkWarning = false,
    Iterable<String> diagnosticMessages = const <String>[],
    Iterable<String> extraRequiredIds = const <String>[],
    Iterable<String> sourceIds = const <String>[],
  }) {
    final ids = <String>[];
    void addId(String id) {
      final trimmed = id.trim();
      if (trimmed.isEmpty) return;
      if (isPermissionGranted(trimmed)) return;
      if (!ids.contains(trimmed)) ids.add(trimmed);
    }

    for (final message in diagnosticMessages) {
      final parsed = parsePermissionRequiredIds(message);
      if (parsed != null) {
        for (final id in parsed) {
          addId(id);
        }
      }
    }
    for (final id in extraRequiredIds) {
      addId(id);
    }
    if (hasFreeNetworkWarning) {
      addId(SourcePermissionIds.network);
    }

    // Match permissions attached to this package in permissions.list subjects.
    final scriptPrefix = 'script:$packageId:';
    final packageSubject = 'package:$packageId';
    for (final record in _statuses) {
      if (record.granted || !record.requested) continue;
      final matchesSubject = record.subjects.any(
        (s) => s == packageSubject || s.startsWith(scriptPrefix),
      );
      if (matchesSubject) addId(record.id);
    }

    // Match source profiles referenced explicitly or by package id segments
    // (e.g. android/github/2dust/v2rayNG/... -> github).
    final matchedSources = <String>{
      for (final s in sourceIds) s.toLowerCase(),
    };
    for (final segment in packageId.toLowerCase().split('/')) {
      if (segment.isEmpty) continue;
      matchedSources.add(segment);
      if (segment == 'f-droid') matchedSources.add('fdroid');
      if (segment == 'google-play') matchedSources.add('google_play');
    }
    for (final profile in _profiles) {
      final profileId = profile.id.toLowerCase();
      if (matchedSources.contains(profileId)) {
        for (final id in profile.pending(this)) {
          addId(id);
        }
      }
    }

    return <PendingGrant>[
      for (final id in ids)
        PendingGrant(
          sectionId: packageId,
          sectionTitle: packageName,
          permissionId: id,
        ),
    ];
  }

  /// Grants one permission id (source, script, install or hook).
  Future<void> grantPermission(String permissionId) => apply(<PendingGrant>[
    PendingGrant(
      sectionId: permissionId,
      sectionTitle: '',
      permissionId: permissionId,
    ),
  ]);

  List<SourcePermissionProfile> get profiles =>
      List<SourcePermissionProfile>.unmodifiable(_profiles);

  List<SourcePermissionProfile> get builtinProfiles =>
      <SourcePermissionProfile>[
        for (final profile in _profiles)
          if (profile.builtin) profile,
      ];

  bool get hasPending => hasRpc
      ? _pendingIds.isNotEmpty
      : profiles.any((profile) => profile.pending(this).isNotEmpty);

  bool get builtinHasPending =>
      builtinProfiles.any((profile) => profile.pending(this).isNotEmpty);

  SourcePermissionProfile? profileFor(String sourceId) {
    for (final profile in _profiles) {
      if (profile.id == sourceId) return profile;
    }
    return null;
  }

  bool isSourceGranted({required String sourceId, required String id}) => hasRpc
      ? _grantedIds.contains(id)
      : _sourceGrants.contains(_sourceKey(sourceId, id));

  bool isPackageGranted({required String packageId, required String id}) =>
      hasRpc
      ? _grantedIds.contains(id)
      : _packageGrants.contains(_packageKey(packageId, id));

  /// Loads permission state once. If [getter] implements [GetterRpcClient]
  /// (and no RPC client was injected), binds it and queries
  /// `permissions.list`.
  Future<void> ensureCatalog(dynamic getter) {
    if (_catalogLoad != null) return _catalogLoad!;
    final load = _loadCatalog(getter);
    _catalogLoad = load.catchError((Object error, StackTrace stackTrace) {
      _catalogLoad = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
    return _catalogLoad!;
  }

  Future<void> _loadCatalog(dynamic getter) async {
    if (_rpcClient == null && getter is GetterRpcClient) {
      _rpcClient = getter;
    }
    if (getter is ProviderCatalogSource) {
      final providers = await getter.listProviders();
      _providerNames
        ..clear()
        ..addEntries(providers.map((p) => MapEntry(p.id, p.name)));
      if (!hasRpc) {
        _profiles
          ..clear()
          ..addAll(providers.map(SourcePermissionProfile.fromProvider));
      }
    }
    if (hasRpc) {
      await refresh();
      return;
    }
    if (_profiles.isEmpty) {
      _profiles.addAll(const <SourcePermissionProfile>[
        SourcePermissionProfile(
          id: 'github',
          name: 'GitHub',
          builtin: true,
          requested: <String>[SourcePermissionIds.network],
        ),
        SourcePermissionProfile(
          id: 'fdroid',
          name: 'F-Droid',
          builtin: true,
          requested: <String>[SourcePermissionIds.network],
        ),
      ]);
    }
    notifyListeners();
  }

  /// Re-reads `permissions.list` from getter and replaces cached state.
  Future<void> refresh() async {
    final rpc = _rpcClient;
    if (rpc == null) {
      notifyListeners();
      return;
    }
    final result = await rpc.jsonRpcMap('permissions.list');
    _applyPermissionListJson(result);
  }

  void _applyPermissionListJson(Map<String, Object?> result) {
    final rawPermissions = result['permissions'];
    final records = rawPermissions is List
        ? rawPermissions
              .whereType<Map>()
              .map(
                (entry) => PermissionStatusRecord.fromJson(
                  entry.cast<String, Object?>(),
                ),
              )
              .toList(growable: false)
        : const <PermissionStatusRecord>[];
    final rawPending = result['pending'];
    final pending = rawPending is List
        ? rawPending.whereType<String>().toList(growable: false)
        : const <String>[];
    final path = result['path'];

    _statuses
      ..clear()
      ..addAll(records);
    _pendingIds
      ..clear()
      ..addAll(pending);
    _grantedIds
      ..clear()
      ..addAll(records.where((r) => r.granted).map((r) => r.id));
    if (path is String) _permissionsFilePath = path;

    final bySource = <String, List<String>>{};
    final builtinSources = <String>{};
    for (final record in records) {
      if (record.id.startsWith('source:')) {
        builtinSources.add(record.id.substring('source:'.length));
      }
      for (final subject in record.subjects) {
        if (_isPackageOrHookSubject(subject)) continue;
        final list = bySource.putIfAbsent(subject, () => <String>[]);
        if (!list.contains(record.id)) list.add(record.id);
      }
    }
    final sourceIds = bySource.keys.toList()..sort();
    _profiles
      ..clear()
      ..addAll(
        sourceIds.map((sourceId) {
          final requested = bySource[sourceId]!;
          final builtin =
              builtinSources.contains(sourceId) ||
              _builtinSourceDisplayNames.containsKey(sourceId);
          final name =
              _providerNames[sourceId] ??
              _builtinSourceDisplayNames[sourceId] ??
              sourceId;
          return SourcePermissionProfile(
            id: sourceId,
            name: name,
            builtin: builtin,
            requested: requested,
          );
        }),
      );
    notifyListeners();
  }

  static bool _isPackageOrHookSubject(String subject) =>
      subject.startsWith('script:') ||
      subject.startsWith('postsync.d/') ||
      subject.startsWith('repo.postsync.d/') ||
      subject.contains('/');

  List<PendingGrant> pendingForProfiles(
    Iterable<SourcePermissionProfile> selected,
  ) {
    final lines = <PendingGrant>[];
    final seen = <String>{};
    for (final profile in selected) {
      for (final id in profile.pending(this)) {
        final line = PendingGrant(
          sectionId: profile.id,
          sectionTitle: profile.name,
          permissionId: id,
        );
        if (seen.add(line.dedupeKey)) lines.add(line);
      }
    }
    return lines;
  }

  /// Grants every listed permission through `permissions.grant` (when bound to
  /// getter RPC) and refreshes state from `permissions.list`.
  Future<void> apply(Iterable<PendingGrant> lines) async {
    final rpc = _rpcClient;
    if (rpc != null) {
      final ids = <String>{for (final line in lines) line.permissionId};
      if (ids.isEmpty) return;
      try {
        for (final id in ids) {
          await rpc.jsonRpcMap('permissions.grant', <String, Object?>{
            'id': id,
          });
        }
      } finally {
        await refresh();
      }
      return;
    }
    var changed = false;
    for (final line in lines) {
      final key = line.packageId == null
          ? _sourceKey(line.sectionId, line.permissionId)
          : _packageKey(line.packageId!, line.permissionId);
      final target = line.packageId == null ? _sourceGrants : _packageGrants;
      changed = target.add(key) || changed;
    }
    if (changed) notifyListeners();
  }

  /// Grants every currently pending permission via
  /// `permissions.grantAllPending`.
  Future<void> grantAllPending() async {
    final rpc = _rpcClient;
    if (rpc != null) {
      final result = await rpc.jsonRpcMap('permissions.grantAllPending');
      _applyPermissionListJson(result);
      return;
    }
    await apply(pendingForProfiles(_profiles));
  }

  /// Revokes a single source permission via `permissions.revoke`.
  Future<void> revokeSource({
    required String sourceId,
    required String permissionId,
  }) async {
    final rpc = _rpcClient;
    if (rpc != null) {
      try {
        await rpc.jsonRpcMap('permissions.revoke', <String, Object?>{
          'id': permissionId,
        });
      } finally {
        await refresh();
      }
      return;
    }
    if (_sourceGrants.remove(_sourceKey(sourceId, permissionId))) {
      notifyListeners();
    }
  }

  /// Revokes a single permission id (source, script, install, or hook).
  Future<void> revokePermission(String permissionId) async {
    final rpc = _rpcClient;
    if (rpc != null) {
      try {
        await rpc.jsonRpcMap('permissions.revoke', <String, Object?>{
          'id': permissionId,
        });
      } finally {
        await refresh();
      }
      return;
    }
    var changed = false;
    final suffix = '|$permissionId';
    final beforeSource = _sourceGrants.length;
    _sourceGrants.removeWhere((key) => key.endsWith(suffix));
    changed = _sourceGrants.length != beforeSource || changed;
    final beforePkg = _packageGrants.length;
    _packageGrants.removeWhere((key) => key.endsWith(suffix));
    changed = _packageGrants.length != beforePkg || changed;
    if (changed) notifyListeners();
  }

  static String _sourceKey(String sourceId, String permissionId) =>
      '$sourceId|$permissionId';

  static String _packageKey(String packageId, String permissionId) =>
      '$packageId|$permissionId';
}
