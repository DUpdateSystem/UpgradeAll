import 'dart:io';

import 'package:xdg_directories/xdg_directories.dart' as xdg;

/// Application id shared by the desktop builds and the macOS bundle.
const String upgradeAllAppId = 'net.xzos.upgradeall';

/// Platform whose storage layout applies to cache and user-data paths.
enum DesktopOs { linux, windows, macos, other }

DesktopOs currentDesktopOs() {
  if (Platform.isLinux || Platform.operatingSystem == 'freebsd') {
    return DesktopOs.linux;
  }
  if (Platform.isWindows) return DesktopOs.windows;
  if (Platform.isMacOS) return DesktopOs.macos;
  return DesktopOs.other;
}

String _trimTrailingSeparators(String path) {
  var value = path;
  while (value.length > 1 && (value.endsWith('/') || value.endsWith('\\'))) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

String _join(DesktopOs os, String base, String child) {
  final separator = os == DesktopOs.windows ? '\\' : '/';
  return '${_trimTrailingSeparators(base)}$separator$child';
}

/// Resolved per-user storage locations of UpgradeAll on desktop.
class DesktopStoragePaths {
  const DesktopStoragePaths({
    required this.os,
    required this.getterDir,
    required this.cacheDirs,
    required this.userDataEntries,
  });

  /// Resolves the paths for [os] from [environment]. When [environment] is
  /// null the process environment (and, on Linux, the XDG helpers) is used.
  factory DesktopStoragePaths.resolve({
    DesktopOs? os,
    Map<String, String>? environment,
  }) {
    final platform = os ?? currentDesktopOs();
    final env = environment ?? Platform.environment;
    final homeDir = env['HOME'] ?? env['USERPROFILE'] ?? '';
    switch (platform) {
      case DesktopOs.windows:
        final local =
            env['LOCALAPPDATA'] ??
            env['APPDATA'] ??
            (homeDir.isEmpty ? Directory.current.path : homeDir);
        final roaming = env['APPDATA'] ?? local;
        final localApp = _join(platform, local, upgradeAllAppId);
        final roamingApp = _join(platform, roaming, upgradeAllAppId);
        return DesktopStoragePaths(
          os: platform,
          getterDir: _join(platform, localApp, 'getter'),
          cacheDirs: <String>[
            _join(platform, localApp, 'cache'),
            _join(platform, local, 'UpgradeAll\\cache'),
          ],
          userDataEntries: <String>[
            localApp,
            if (roamingApp.toLowerCase() != localApp.toLowerCase()) roamingApp,
          ],
        );
      case DesktopOs.macos:
        final library = _join(platform, homeDir, 'Library');
        final support = _join(
          platform,
          _join(platform, library, 'Application Support'),
          upgradeAllAppId,
        );
        final caches = _join(platform, library, 'Caches');
        final preferences = _join(platform, library, 'Preferences');
        return DesktopStoragePaths(
          os: platform,
          getterDir: _join(platform, support, 'getter'),
          cacheDirs: <String>[
            _join(platform, caches, upgradeAllAppId),
            _join(platform, support, 'cache'),
          ],
          userDataEntries: <String>[
            support,
            _join(platform, caches, upgradeAllAppId),
            _join(platform, preferences, '$upgradeAllAppId.plist'),
          ],
        );
      case DesktopOs.linux:
      case DesktopOs.other:
        String xdgPath(String name, String fallback, String Function() live) {
          final value = env[name]?.trim() ?? '';
          if (value.isNotEmpty) return value;
          if (environment == null) return live();
          return _join(platform, homeDir, fallback);
        }

        final data = xdgPath(
          'XDG_DATA_HOME',
          '.local/share',
          () => xdg.dataHome.path,
        );
        final config = xdgPath(
          'XDG_CONFIG_HOME',
          '.config',
          () => xdg.configHome.path,
        );
        final cache = xdgPath(
          'XDG_CACHE_HOME',
          '.cache',
          () => xdg.cacheHome.path,
        );
        return DesktopStoragePaths(
          os: platform,
          getterDir: _join(
            platform,
            _join(platform, data, upgradeAllAppId),
            'getter',
          ),
          cacheDirs: <String>[
            _join(platform, cache, upgradeAllAppId),
            _join(platform, cache, 'upgradeall'),
          ],
          userDataEntries: <String>[
            _join(platform, data, upgradeAllAppId),
            _join(platform, data, 'upgradeall'),
            _join(platform, config, upgradeAllAppId),
            _join(platform, config, 'upgradeall'),
            _join(platform, cache, upgradeAllAppId),
            _join(platform, cache, 'upgradeall'),
          ],
        );
    }
  }

  final DesktopOs os;

  /// getter data directory (`main.db`, `cache.db`, `var/cache`, ...).
  final String getterDir;

  /// Platform cache directories that belong to UpgradeAll.
  final List<String> cacheDirs;

  /// Files and directories that hold UpgradeAll's user data (settings,
  /// tracked apps, sources, caches). Removed only when the user opts in.
  final List<String> userDataEntries;
}

/// Total size in bytes of regular files under [path]. Missing paths are 0.
/// Symbolic links are not followed.
Future<int> pathSizeBytes(String path) async {
  final type = await FileSystemEntity.type(path, followLinks: false);
  if (type == FileSystemEntityType.file) {
    try {
      return await File(path).length();
    } on FileSystemException {
      return 0;
    }
  }
  if (type != FileSystemEntityType.directory) return 0;
  var total = 0;
  try {
    await for (final entity in Directory(
      path,
    ).list(recursive: true, followLinks: false)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } on FileSystemException {
          // Vanished while measuring.
        }
      }
    }
  } on FileSystemException {
    // Unreadable directory.
  }
  return total;
}

/// Deletes [path] (file or directory). Returns false when it could not be
/// removed. Missing paths count as removed.
Future<bool> deletePathIfExists(String path) async {
  try {
    final type = await FileSystemEntity.type(path, followLinks: false);
    switch (type) {
      case FileSystemEntityType.notFound:
        return true;
      case FileSystemEntityType.directory:
        await Directory(path).delete(recursive: true);
      default:
        await File(path).delete();
    }
    return true;
  } on FileSystemException {
    return false;
  }
}

/// getter HTTP/API cache database inside the getter data directory.
const String getterCacheDbName = 'cache.db';

/// Downloaded package caches inside the getter data directory.
const List<String> getterDownloadCacheDirs = <String>[
  'var/cache/distfiles',
  'downloads',
];

/// Other getter cache directories (for example the installed-app inventory
/// snapshot), relative to the getter data directory.
const List<String> getterOtherCacheDirs = <String>['var/cache/getter'];

String _child(String base, String relative) {
  final separator = Platform.pathSeparator;
  return '${_trimTrailingSeparators(base)}$separator'
      '${relative.replaceAll('/', separator)}';
}

/// Size of getter's caches: the HTTP/API cache database (plus its journal)
/// and downloaded packages.
Future<int> getterCacheSizeBytes(String getterDir) async {
  var total = 0;
  for (final name in <String>[
    getterCacheDbName,
    '$getterCacheDbName-wal',
    '$getterCacheDbName-journal',
  ]) {
    total += await pathSizeBytes(_child(getterDir, name));
  }
  for (final dir in <String>[
    ...getterDownloadCacheDirs,
    ...getterOtherCacheDirs,
  ]) {
    total += await pathSizeBytes(_child(getterDir, dir));
  }
  return total;
}

Future<bool> _sqlite3Available() async {
  try {
    final result = await Process.run('sqlite3', <String>['--version']);
    return result.exitCode == 0;
  } on ProcessException {
    return false;
  }
}

/// Empties getter's HTTP/API cache database.
///
/// Uses the `sqlite3` command when available so the file stays valid for a
/// running getter. Otherwise the database file is deleted; getter recreates
/// its cache schema on the next open. `main.db`, which holds tracked apps,
/// settings and sources, is never touched.
Future<void> clearGetterApiCache(String getterDir) async {
  final db = _child(getterDir, getterCacheDbName);
  if (!await File(db).exists()) return;
  if (await _sqlite3Available()) {
    final result = await Process.run('sqlite3', <String>[
      db,
      'PRAGMA busy_timeout=5000; DELETE FROM provider_responses; '
          'DELETE FROM evaluated_packages; VACUUM;',
    ]);
    if (result.exitCode == 0) return;
  }
  if (await deletePathIfExists(db)) {
    for (final suffix in <String>['-wal', '-shm', '-journal']) {
      await deletePathIfExists('$db$suffix');
    }
  }
}

/// Removes downloaded packages that are not used by an active task.
///
/// Downloads are stored per task (`<distfiles>/<task-id>/`). Entries whose
/// name is in [protectedTaskIds] are kept, and so are entries modified within
/// [recentGrace], which may belong to a download that just started.
Future<void> clearGetterDownloads(
  String getterDir, {
  Set<String> protectedTaskIds = const <String>{},
  Duration recentGrace = const Duration(minutes: 2),
  DateTime? now,
}) async {
  final current = now ?? DateTime.now();
  for (final relative in getterDownloadCacheDirs) {
    final dir = Directory(_child(getterDir, relative));
    if (!await dir.exists()) continue;
    List<FileSystemEntity> entries;
    try {
      entries = await dir.list(followLinks: false).toList();
    } on FileSystemException {
      continue;
    }
    for (final entry in entries) {
      final name = entry.path.split(Platform.pathSeparator).last;
      if (protectedTaskIds.contains(name)) continue;
      try {
        final modified = (await entry.stat()).modified;
        if (current.difference(modified) < recentGrace) continue;
      } on FileSystemException {
        continue;
      }
      await deletePathIfExists(entry.path);
    }
  }
  for (final relative in getterOtherCacheDirs) {
    await deletePathIfExists(_child(getterDir, relative));
  }
}

/// Formats [bytes] as a short human-readable size.
String formatByteSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  const units = <String>['KB', 'MB', 'GB', 'TB'];
  var value = bytes / 1024;
  var unit = 0;
  while (value >= 1024 && unit < units.length - 1) {
    value /= 1024;
    unit++;
  }
  final text = value >= 100
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
  return '$text ${units[unit]}';
}
