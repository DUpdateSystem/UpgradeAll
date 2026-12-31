/// JSON-RPC client for direct-database Linux, AppMan, Nix, and FreeBSD packages.
library;

import 'getter_rpc.dart';

const List<String> kSystemPackagePlatforms = <String>[
  'android',
  'linux',
  'windows',
  'macos',
  'freebsd',
];

enum SystemPackageManager {
  apt('apt', 'APT / dpkg', <String>['linux']),
  apk('apk', 'APK (Alpine)', <String>['linux']),
  rpm('rpm', 'RPM / DNF / YUM / Zypper', <String>['linux']),
  emerge('emerge', 'Portage (emerge)', <String>['linux']),
  pacman('pacman', 'pacman', <String>['linux']),
  aur('aur', 'AUR', <String>['linux']),
  xbps('xbps', 'XBPS', <String>['linux']),
  flatpak('flatpak', 'Flatpak', <String>['linux']),
  snap('snap', 'Snap', <String>['linux']),
  nix('nix', 'Nix', <String>['linux', 'macos']),
  appman('appman', 'AppMan / AM', <String>['linux']),
  freebsdPkg('freebsd_pkg', 'FreeBSD pkg', <String>['freebsd']),
  freebsdPorts('freebsd_ports', 'FreeBSD Ports', <String>['freebsd']);

  const SystemPackageManager(this.id, this.label, this.platforms);

  final String id;
  final String label;
  final List<String> platforms;

  static SystemPackageManager? tryParse(Object? raw) {
    if (raw is! String) return null;
    final normalized = switch (raw.trim().toLowerCase()) {
      'dpkg' => 'apt',
      'dnf' || 'yum' || 'zypper' => 'rpm',
      'portage' => 'emerge',
      'am' => 'appman',
      final value => value,
    };
    for (final manager in values) {
      if (manager.id == normalized) return manager;
    }
    return null;
  }

  static SystemPackageManager parse(Object? raw) =>
      tryParse(raw) ??
      (throw FormatException('Unknown system package manager', raw));
}

Map<String, Object?> _map(Object? value) {
  if (value is Map) return value.cast<String, Object?>();
  throw const FormatException('Expected a system package object');
}

List<Object?> _list(Object? value) {
  if (value is List) return value;
  throw const FormatException('Expected a system package list');
}

class SystemPackageManagerInfo {
  const SystemPackageManagerInfo({
    required this.manager,
    required this.platforms,
    required this.available,
    this.dbPaths = const <String>[],
    this.activeFrontend,
  });

  final SystemPackageManager manager;
  final List<String> platforms;
  final bool available;
  final List<String> dbPaths;
  final String? activeFrontend;

  factory SystemPackageManagerInfo.fromJson(Map<String, Object?> json) {
    final manager = SystemPackageManager.parse(
      json['provider_id'] ?? json['manager'],
    );
    final platforms = (json['platforms'] as List<Object?>?)
        ?.whereType<String>()
        .toList();
    return SystemPackageManagerInfo(
      manager: manager,
      platforms: platforms == null || platforms.isEmpty
          ? manager.platforms
          : List<String>.unmodifiable(platforms),
      available: json['available'] == true,
      dbPaths: List<String>.unmodifiable(
        (json['db_paths'] as List<Object?>?)?.whereType<String>() ??
            const <String>[],
      ),
      activeFrontend: json['active_frontend'] as String?,
    );
  }
}

class SystemPackage {
  const SystemPackage({
    required this.manager,
    required this.name,
    required this.version,
    this.candidateVersion,
    this.description,
    this.origin,
    this.scope = 'system',
    this.updateAvailable = false,
    this.installed = true,
  });

  final SystemPackageManager manager;
  final String name;
  final String version;
  final String? candidateVersion;
  final String? description;
  final String? origin;
  final String scope;
  final bool updateAvailable;
  final bool installed;

  String get upgradeTarget =>
      manager == SystemPackageManager.freebsdPorts &&
          origin != null &&
          origin!.isNotEmpty
      ? origin!
      : name;

  bool get canUpgrade =>
      updateAvailable &&
      (manager != SystemPackageManager.freebsdPorts ||
          (origin != null && origin!.isNotEmpty));

  factory SystemPackage.fromJson(Map<String, Object?> json) => SystemPackage(
    manager: SystemPackageManager.parse(json['manager']),
    name: json['name'] as String,
    version: json['version'] as String,
    candidateVersion: json['candidate_version'] as String?,
    description: json['description'] as String?,
    origin: json['origin'] as String?,
    scope: json['install_scope'] == 'user' ? 'user' : 'system',
    updateAvailable: json['update_available'] == true,
    installed: json['installed'] != false,
  );
}

class SystemPackageResult {
  const SystemPackageResult({
    required this.ok,
    this.escalatedWith = 'none',
    this.stdout = '',
    this.stderr = '',
    this.exitCode,
  });

  final bool ok;
  final String escalatedWith;
  final String stdout;
  final String stderr;
  final int? exitCode;

  factory SystemPackageResult.fromJson(Map<String, Object?> json) =>
      SystemPackageResult(
        ok: json['ok'] == true,
        escalatedWith: json['escalated_with'] as String? ?? 'none',
        stdout: json['stdout'] as String? ?? '',
        stderr: json['stderr'] as String? ?? '',
        exitCode: (json['exit_code'] as num?)?.toInt(),
      );
}

/// Infers supported platforms from explicit package tags or a known package id.
List<String> systemPackagePlatforms(String packageId, List<String> explicit) {
  if (explicit.isNotEmpty) return explicit;
  final parts = packageId.toLowerCase().split('/');
  if (parts.length < 2) return const <String>[];
  final manager = SystemPackageManager.tryParse(parts.first);
  if (manager != null) return manager.platforms;
  if (parts.length >= 3 &&
      (parts.first == 'linux' || parts.first == 'freebsd')) {
    final nested = SystemPackageManager.tryParse(parts[1]);
    if (nested != null) return nested.platforms;
  }
  if (kSystemPackagePlatforms.contains(parts.first)) {
    return <String>[parts.first];
  }
  return const <String>[];
}

class SystemPackagesRpcClient {
  const SystemPackagesRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<List<SystemPackageManagerInfo>> managers() async {
    final result = await _rpc.jsonRpcMap('syspkg.managers');
    return <SystemPackageManagerInfo>[
      for (final item in _list(result['managers']))
        if (SystemPackageManager.tryParse(
              _map(item)['provider_id'] ?? _map(item)['manager'],
            ) !=
            null)
          SystemPackageManagerInfo.fromJson(_map(item)),
    ];
  }

  Future<List<SystemPackage>> installed(
    SystemPackageManager manager, {
    bool checkUpdates = true,
  }) async {
    final result = await _rpc.jsonRpcMap('syspkg.installed', <String, Object?>{
      'manager': manager.id,
      'check_updates': checkUpdates,
    });
    return <SystemPackage>[
      for (final item in _list(result['packages']))
        SystemPackage.fromJson(_map(item)),
    ];
  }

  Map<String, Object?> _params(
    SystemPackageManager manager,
    String package,
    String? scope,
  ) => <String, Object?>{
    'manager': manager.id,
    'package': package.trim(),
    'scope': ?scope,
  };

  Future<List<String>> plan(
    SystemPackageManager manager,
    String package, {
    required bool upgrade,
    String? scope,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'syspkg.plan_command',
      <String, Object?>{
        ..._params(manager, package, scope),
        'action': upgrade ? 'upgrade' : 'install',
      },
    );
    final command = _map(result['command']);
    return <String>[
      command['program'] as String,
      ..._list(command['args']).cast<String>(),
    ];
  }

  Future<List<String>> planRefresh(SystemPackageManager manager) async {
    final result = await _rpc.jsonRpcMap(
      'syspkg.plan_command',
      <String, Object?>{'manager': manager.id, 'action': 'refresh'},
    );
    final command = _map(result['command']);
    return <String>[
      command['program'] as String,
      ..._list(command['args']).cast<String>(),
    ];
  }

  Future<SystemPackageResult> refresh(SystemPackageManager manager) async {
    final result = await _rpc.jsonRpcMap('syspkg.refresh', <String, Object?>{
      'manager': manager.id,
    });
    return SystemPackageResult.fromJson(result);
  }

  Future<List<SystemPackage>> search(
    SystemPackageManager manager,
    String query, {
    int limit = 100,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const <SystemPackage>[];
    final result = await _rpc.jsonRpcMap('syspkg.search', <String, Object?>{
      'manager': manager.id,
      'query': trimmed,
      'limit': limit,
    });
    return <SystemPackage>[
      for (final item in _list(result['packages']))
        SystemPackage.fromJson(_map(item)),
    ];
  }

  Future<SystemPackageResult> execute(
    SystemPackageManager manager,
    String package, {
    required bool upgrade,
    String? scope,
  }) async {
    final result = await _rpc.jsonRpcMap(
      upgrade ? 'syspkg.upgrade' : 'syspkg.install',
      _params(manager, package, scope),
    );
    return SystemPackageResult.fromJson(result);
  }
}
