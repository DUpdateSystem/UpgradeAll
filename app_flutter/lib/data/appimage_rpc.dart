/// JSON-RPC client for the Linux `appimage` local source in getter.
///
/// getter reads type-2 AppImage metadata (version, name, architecture, embedded
/// update information) without mounting or running the file, tracks AppImage
/// paths, binds each one to any source, and updates by replacing the file.
library;

import 'getter_rpc.dart';

Map<String, Object?> _map(Object? value) {
  if (value is Map) return value.cast<String, Object?>();
  return const <String, Object?>{};
}

List<Map<String, Object?>> _maps(Object? value) => value is List
    ? <Map<String, Object?>>[
        for (final item in value)
          if (item is Map) item.cast<String, Object?>(),
      ]
    : const <Map<String, Object?>>[];

String? _str(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

/// A source bound to a tracked AppImage. Mirrors getter's `binding` object.
class AppImageBinding {
  const AppImageBinding(this.json);

  final Map<String, Object?> json;

  String get kind => _str(json['kind']) ?? '';

  /// Short human-readable description, e.g. `GitHub owner/repo`.
  String describe() {
    switch (kind) {
      case 'github':
      case 'gitlab':
      case 'gitea':
        return '${kind == 'github'
            ? 'GitHub'
            : kind == 'gitlab'
            ? 'GitLab'
            : 'Gitea'} ${json['owner']}/${json['repo']}';
      case 'package':
        final repo = _str(json['repository_id']);
        return repo == null
            ? '${json['package_id']}'
            : '$repo: ${json['package_id']}';
      case 'url':
        return '${json['url']}';
      default:
        return kind;
    }
  }

  static AppImageBinding? tryFrom(Object? value) =>
      value is Map ? AppImageBinding(value.cast<String, Object?>()) : null;
}

/// An AppImage file as reported by getter.
class AppImageEntry {
  const AppImageEntry({
    required this.path,
    required this.fileName,
    this.name,
    this.version,
    this.versionSource,
    this.architecture,
    this.binding,
    this.suggestedBinding,
    this.tracked = false,
    this.available = true,
    this.error,
    this.updateInformation,
  });

  final String path;
  final String fileName;
  final String? name;
  final String? version;
  final String? versionSource;
  final String? architecture;
  final AppImageBinding? binding;
  final AppImageBinding? suggestedBinding;
  final bool tracked;
  final bool available;
  final String? error;
  final String? updateInformation;

  String get displayName => name ?? fileName;

  factory AppImageEntry.fromJson(Map<String, Object?> json) {
    final path = _str(json['path']) ?? '';
    final upd = json['update_information'];
    return AppImageEntry(
      path: path,
      fileName: _str(json['file_name']) ?? path.split('/').last,
      name: _str(json['name']),
      version: _str(json['version']),
      versionSource: _str(json['version_source']),
      architecture: _str(json['architecture']),
      binding: AppImageBinding.tryFrom(json['binding']),
      suggestedBinding: AppImageBinding.tryFrom(json['suggested_binding']),
      tracked: json['tracked'] == true,
      available: json['available'] != false,
      error: _str(json['error']),
      updateInformation: upd is Map ? _str(upd['raw']) : null,
    );
  }
}

/// Result of checking or updating one tracked AppImage.
class AppImageCheckResult {
  const AppImageCheckResult({
    required this.path,
    required this.status,
    this.currentVersion,
    this.latestVersion,
    this.updated = false,
    this.reason,
    this.message,
    this.error,
    this.directoryWritable = true,
  });

  final String path;
  final String status;
  final String? currentVersion;
  final String? latestVersion;
  final bool updated;
  final String? reason;
  final String? message;
  final String? error;
  final bool directoryWritable;

  bool get updateAvailable => status == 'update_available';

  factory AppImageCheckResult.fromJson(Map<String, Object?> json) =>
      AppImageCheckResult(
        path: _str(json['path']) ?? '',
        status: _str(json['status']) ?? 'error',
        currentVersion: _str(json['current_version']),
        latestVersion: _str(json['latest_version']),
        updated: json['updated'] == true,
        reason: _str(json['reason']),
        message: _str(json['message']),
        error: _str(json['error']),
        directoryWritable: json['directory_writable'] != false,
      );
}

class AppImageScanResult {
  const AppImageScanResult({required this.dirs, required this.appimages});

  final List<String> dirs;
  final List<AppImageEntry> appimages;
}

class AppImageRpcClient {
  const AppImageRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<AppImageEntry> inspect(String path) async => AppImageEntry.fromJson(
    await _rpc.jsonRpcMap('appimage.inspect', <String, Object?>{'path': path}),
  );

  Future<AppImageScanResult> scan({List<String>? dirs}) async {
    final result = await _rpc.jsonRpcMap('appimage.scan', <String, Object?>{
      'dirs': ?dirs,
    });
    return AppImageScanResult(
      dirs: <String>[
        for (final d in (result['dirs'] as List<Object?>? ?? const <Object?>[]))
          if (d is String) d,
      ],
      appimages: <AppImageEntry>[
        for (final item in _maps(result['appimages']))
          AppImageEntry.fromJson(item),
      ],
    );
  }

  Future<List<AppImageEntry>> list() async {
    final result = await _rpc.jsonRpcMap('appimage.list');
    return <AppImageEntry>[
      for (final item in _maps(result['appimages']))
        AppImageEntry.fromJson(item),
    ];
  }

  Future<AppImageEntry> add(String path, {AppImageBinding? binding}) async {
    final result = await _rpc.jsonRpcMap('appimage.add', <String, Object?>{
      'path': path,
      if (binding != null) 'binding': binding.json,
    });
    return AppImageEntry.fromJson(_map(result['appimage']));
  }

  Future<void> remove(String path) async {
    await _rpc.jsonRpcMap('appimage.remove', <String, Object?>{'path': path});
  }

  Future<AppImageEntry> bind(String path, AppImageBinding? binding) async {
    final result = await _rpc.jsonRpcMap('appimage.bind', <String, Object?>{
      'path': path,
      'binding': binding?.json,
    });
    return AppImageEntry.fromJson(_map(result['appimage']));
  }

  Future<List<AppImageCheckResult>> check({String? path}) async {
    final result = await _rpc.jsonRpcMap('appimage.check', <String, Object?>{
      'path': ?path,
    });
    return <AppImageCheckResult>[
      for (final item in _maps(result['results']))
        AppImageCheckResult.fromJson(item),
    ];
  }

  Future<List<AppImageCheckResult>> update({
    String? path,
    bool force = false,
  }) async {
    final result = await _rpc.jsonRpcMap('appimage.update', <String, Object?>{
      'path': ?path,
      'force': force,
    });
    return <AppImageCheckResult>[
      for (final item in _maps(result['results']))
        AppImageCheckResult.fromJson(item),
    ];
  }
}
