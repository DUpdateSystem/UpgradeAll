/// JSON-RPC 2.0 client for direct-database platform package managers and
/// installed-app version detectors (`platform.packages.*`).
///
/// Mirrors `getter-operations::platform_packages` 1:1.
/// Version checks and database reads are always rootless and never open any
/// network port; install/upgrade attempts unprivileged execution first and
/// escalates via standard OS mechanisms only when permission is denied.
library;

import 'getter_rpc.dart';

/// Built-in direct-DB platform package / installed-app providers.
enum PlatformPackageProvider {
  windowsApps('windows_apps', <String>['windows']),
  winget('winget', <String>['windows']),
  scoop('scoop', <String>['windows']),
  chocolatey('chocolatey', <String>['windows']),
  msys2('msys2', <String>['windows']),
  macosApps('macos_apps', <String>['macos']),
  homebrew('homebrew', <String>['linux', 'macos']);

  const PlatformPackageProvider(this.wire, this.platforms);

  final String wire;
  final List<String> platforms;

  static PlatformPackageProvider fromWire(Object? raw) => switch (raw) {
    'windows_apps' => PlatformPackageProvider.windowsApps,
    'winget' => PlatformPackageProvider.winget,
    'scoop' => PlatformPackageProvider.scoop,
    'chocolatey' || 'choco' => PlatformPackageProvider.chocolatey,
    'msys2' => PlatformPackageProvider.msys2,
    'macos_apps' => PlatformPackageProvider.macosApps,
    'homebrew' || 'brew' => PlatformPackageProvider.homebrew,
    _ => throw FormatException('Unknown platform package provider: $raw'),
  };
}

/// Locally installed package or application read directly from its local DB.
class InstalledPlatformPackage {
  const InstalledPlatformPackage({
    required this.provider,
    required this.id,
    required this.name,
    required this.version,
    this.architecture,
    this.homepage,
    this.installPath,
    this.metadata = const <String, String>{},
  });

  final PlatformPackageProvider provider;
  final String id;
  final String name;
  final String version;
  final String? architecture;
  final String? homepage;
  final String? installPath;
  final Map<String, String> metadata;

  factory InstalledPlatformPackage.fromJson(Map<String, Object?> json) {
    final rawMeta = json['metadata'];
    final meta = rawMeta is Map
        ? rawMeta.map(
            (Object? k, Object? v) => MapEntry(k.toString(), v?.toString() ?? ''),
          )
        : const <String, String>{};
    return InstalledPlatformPackage(
      provider: PlatformPackageProvider.fromWire(json['provider']),
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      version: (json['version'] as String?) ?? '',
      architecture: json['architecture'] as String?,
      homepage: json['homepage'] as String?,
      installPath: json['install_path'] as String?,
      metadata: Map<String, String>.unmodifiable(meta),
    );
  }
}

/// Upstream package candidate returned by `platform.packages.check`.
class PlatformPackageCandidate {
  const PlatformPackageCandidate({
    required this.provider,
    required this.id,
    required this.name,
    required this.version,
    this.downloadUrl,
    this.sha256,
    this.homepage,
    this.description,
    this.metadata = const <String, String>{},
  });

  final PlatformPackageProvider provider;
  final String id;
  final String name;
  final String version;
  final String? downloadUrl;
  final String? sha256;
  final String? homepage;
  final String? description;
  final Map<String, String> metadata;

  factory PlatformPackageCandidate.fromJson(Map<String, Object?> json) {
    final rawMeta = json['metadata'];
    final meta = rawMeta is Map
        ? rawMeta.map(
            (Object? k, Object? v) => MapEntry(k.toString(), v?.toString() ?? ''),
          )
        : const <String, String>{};
    return PlatformPackageCandidate(
      provider: PlatformPackageProvider.fromWire(json['provider']),
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      version: (json['version'] as String?) ?? '',
      downloadUrl: json['download_url'] as String?,
      sha256: json['sha256'] as String?,
      homepage: json['homepage'] as String?,
      description: json['description'] as String?,
      metadata: Map<String, String>.unmodifiable(meta),
    );
  }
}

/// Result of a rootless-first / escalated package install or upgrade.
class PlatformEscalatedExecution {
  const PlatformEscalatedExecution({
    required this.status,
    required this.stdout,
    required this.stderr,
    required this.method,
    required this.escalated,
  });

  final int status;
  final String stdout;
  final String stderr;
  final String method;
  final bool escalated;

  bool get succeeded => status == 0;

  factory PlatformEscalatedExecution.fromJson(Map<String, Object?> json) {
    return PlatformEscalatedExecution(
      status: (json['status'] as num?)?.toInt() ?? -1,
      stdout: (json['stdout'] as String?) ?? '',
      stderr: (json['stderr'] as String?) ?? '',
      method: (json['method'] as String?) ?? 'direct',
      escalated: json['escalated'] == true,
    );
  }
}

class PlatformPackagesRpcClient {
  const PlatformPackagesRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<List<InstalledPlatformPackage>> listInstalled(
    PlatformPackageProvider provider, {
    String? root,
  }) async {
    final params = <String, Object?>{'provider': provider.wire};
    if (root != null && root.isNotEmpty) {
      params['root'] = root;
    }
    final map = await _rpc.jsonRpcMap('platform.packages.list', params);
    final raw = (map['packages'] as List<Object?>?) ?? const <Object?>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((m) => InstalledPlatformPackage.fromJson(m.cast<String, Object?>()))
        .toList(growable: false);
  }

  Future<List<PlatformPackageCandidate>> checkCandidates(
    PlatformPackageProvider provider,
    String packageId, {
    String? root,
    String? apiBaseUrl,
    bool? cask,
  }) async {
    final params = <String, Object?>{
      'provider': provider.wire,
      'package_id': packageId.trim(),
    };
    if (root != null && root.isNotEmpty) params['root'] = root;
    if (apiBaseUrl != null && apiBaseUrl.isNotEmpty) {
      params['api_base_url'] = apiBaseUrl;
    }
    if (cask != null) params['cask'] = cask;
    final map = await _rpc.jsonRpcMap('platform.packages.check', params);
    final raw = (map['candidates'] as List<Object?>?) ?? const <Object?>[];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map((m) => PlatformPackageCandidate.fromJson(m.cast<String, Object?>()))
        .toList(growable: false);
  }

  Future<PlatformEscalatedExecution> install(
    PlatformPackageProvider provider,
    String packageId, {
    bool cask = false,
  }) =>
      _runAction('platform.packages.install', provider, packageId, cask: cask);

  Future<PlatformEscalatedExecution> upgrade(
    PlatformPackageProvider provider,
    String packageId, {
    bool cask = false,
  }) =>
      _runAction('platform.packages.upgrade', provider, packageId, cask: cask);

  Future<PlatformEscalatedExecution> _runAction(
    String method,
    PlatformPackageProvider provider,
    String packageId, {
    required bool cask,
  }) async {
    final map = await _rpc.jsonRpcMap(method, <String, Object?>{
      'provider': provider.wire,
      'package_id': packageId.trim(),
      if (cask) 'cask': true,
    });
    final exec = map['execution'];
    if (exec is! Map) {
      throw const FormatException('Missing execution payload in RPC response');
    }
    return PlatformEscalatedExecution.fromJson(exec.cast<String, Object?>());
  }
}
