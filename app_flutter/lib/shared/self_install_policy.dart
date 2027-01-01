import 'dart:io';

import 'package:xdg_directories/xdg_directories.dart' as xdg;

import '../data/appimage_rpc.dart';
import '../data/getter_rpc.dart';
import '../getter_adapter.dart';
import 'self_tracking.dart';

/// Environment variable that turns off installing or overwriting UpgradeAll
/// itself, for copies managed by an external package manager.
const String disableSelfInstallEnvironmentVariable =
    'UPGRADEALL_DISABLE_SELF_INSTALL';

/// True when [disableSelfInstallEnvironmentVariable] is `1`, `true` or `yes`
/// (case-insensitive, surrounding whitespace ignored).
bool parseDisableSelfInstall(String? value) {
  final normalized = value?.trim().toLowerCase() ?? '';
  return normalized == '1' || normalized == 'true' || normalized == 'yes';
}

/// Test override for [selfInstallDisabledByEnvironment].
bool? debugSelfInstallDisabledOverride;

/// Whether self-install and self-overwrite are disabled for this process.
bool get selfInstallDisabledByEnvironment =>
    debugSelfInstallDisabledOverride ??
    parseDisableSelfInstall(
      Platform.environment[disableSelfInstallEnvironmentVariable],
    );

String _stripTrailingSeparators(String path) {
  var value = path;
  while (value.length > 1 && (value.endsWith('/') || value.endsWith('\\'))) {
    value = value.substring(0, value.length - 1);
  }
  return value;
}

/// Canonical form of [path]: absolute, with symbolic links resolved when the
/// path exists (otherwise the deepest existing ancestor is resolved), and
/// case-folded on Windows.
String canonicalSelfPath(String path, {bool? windows}) {
  final isWindows = windows ?? Platform.isWindows;
  var value = path.trim();
  if (value.isEmpty) return '';
  if (value.startsWith('file://')) {
    try {
      value = Uri.parse(value).toFilePath(windows: isWindows);
    } on FormatException {
      // Keep the original text.
    } on UnsupportedError {
      // Keep the original text.
    }
  }
  value = _stripTrailingSeparators(value);
  String resolved;
  try {
    resolved = File(value).resolveSymbolicLinksSync();
  } on FileSystemException {
    try {
      resolved = Link(value).resolveSymbolicLinksSync();
    } on FileSystemException {
      resolved = _resolveExistingAncestor(value);
    }
  }
  resolved = _stripTrailingSeparators(resolved);
  if (isWindows) {
    resolved = resolved.replaceAll('/', '\\').toLowerCase();
    if (resolved.startsWith('\\\\?\\')) {
      resolved = resolved.substring(4);
    }
  }
  return resolved;
}

String _resolveExistingAncestor(String path) {
  final absolute = File(path).absolute.path;
  final separator = Platform.pathSeparator;
  final parts = absolute.split(RegExp(r'[\\/]'));
  for (var end = parts.length - 1; end > 0; end--) {
    final ancestor = parts.sublist(0, end).join(separator);
    if (ancestor.isEmpty) break;
    try {
      final real = Directory(ancestor).resolveSymbolicLinksSync();
      final rest = parts.sublist(end).join(separator);
      return '${_stripTrailingSeparators(real)}$separator$rest';
    } on FileSystemException {
      continue;
    }
  }
  return absolute;
}

/// True when [a] and [b] name the same file or directory after resolving
/// symbolic links (and ignoring case on Windows).
bool sameCanonicalPath(String a, String b, {bool? windows}) {
  final left = canonicalSelfPath(a, windows: windows);
  final right = canonicalSelfPath(b, windows: windows);
  return left.isNotEmpty && left == right;
}

/// Paths of the UpgradeAll copy this process is running from.
///
/// - Linux AppImage: `$APPIMAGE`.
/// - Windows: the running executable and its directory.
/// - macOS: the running executable and its `.app` bundle.
///
/// Empty when this process is not a self-updating desktop copy (for example
/// Android, web, or a Linux build that is not an AppImage).
List<String> runningSelfPaths({
  bool? isLinux,
  bool? isWindows,
  bool? isMacOS,
  Map<String, String>? environment,
  String? executablePath,
}) {
  final env = environment ?? Platform.environment;
  final linux = isLinux ?? Platform.isLinux;
  final windows = isWindows ?? Platform.isWindows;
  final macos = isMacOS ?? Platform.isMacOS;
  if (linux) {
    final appImage = env['APPIMAGE']?.trim() ?? '';
    return appImage.isEmpty ? const <String>[] : <String>[appImage];
  }
  final exe = (executablePath ?? Platform.resolvedExecutable).trim();
  if (exe.isEmpty) return const <String>[];
  if (windows) {
    final normalized = exe.replaceAll('/', '\\');
    final index = normalized.lastIndexOf('\\');
    final dir = index <= 0 ? normalized : normalized.substring(0, index);
    return <String>[exe, if (dir.isNotEmpty) dir];
  }
  if (macos) {
    final paths = <String>[exe];
    var dir = File(exe).parent;
    for (var i = 0; i < 3; i++) {
      if (dir.path.toLowerCase().endsWith('.app')) {
        paths.add(dir.path);
        break;
      }
      dir = dir.parent;
    }
    return paths;
  }
  return const <String>[];
}

/// Test override for [runningSelfPaths].
List<String> Function()? debugRunningSelfPathsOverride;

List<String> currentRunningSelfPaths() =>
    (debugRunningSelfPathsOverride ?? runningSelfPaths)();

/// True when [targetPath] resolves to the copy of UpgradeAll this process is
/// running from. The decision only compares paths, never names or ids.
bool isRunningSelfPath(String? targetPath, {List<String>? runningPaths}) {
  final target = targetPath?.trim() ?? '';
  if (target.isEmpty) return false;
  final running = runningPaths ?? currentRunningSelfPaths();
  for (final path in running) {
    if (sameCanonicalPath(target, path)) return true;
  }
  return false;
}

/// True when self-install/self-overwrite of [targetPath] is blocked.
bool selfOverwriteBlocked(String? targetPath, {List<String>? runningPaths}) =>
    selfInstallDisabledByEnvironment &&
    isRunningSelfPath(targetPath, runningPaths: runningPaths);

/// True when any of [targetPaths] is the running copy and the environment
/// disables self-install.
bool selfOverwriteBlockedForAny(Iterable<String?> targetPaths) =>
    selfInstallDisabledByEnvironment && targetPaths.any(isRunningSelfPath);

/// Package ids whose tracked AppImage file is the running copy.
///
/// An AppImage bound to a package (`binding.kind == "package"`) makes that
/// package update the AppImage file, so the package targets that path.
Set<String> packageIdsBoundToRunningSelf(
  Iterable<AppImageEntry> entries, {
  List<String>? runningPaths,
}) {
  final ids = <String>{};
  for (final entry in entries) {
    final binding = entry.binding;
    if (binding == null || binding.kind != 'package') continue;
    final id = binding.json['package_id'];
    if (id is! String || id.trim().isEmpty) continue;
    if (isRunningSelfPath(entry.path, runningPaths: runningPaths)) {
      ids.add(id.trim());
    }
  }
  return ids;
}

/// Thrown when an install or overwrite of the running UpgradeAll is refused
/// because `UPGRADEALL_DISABLE_SELF_INSTALL` is set.
class SelfInstallDisabledException implements Exception {
  const SelfInstallDisabledException(this.targetPath);

  final String targetPath;

  @override
  String toString() =>
      'Self-install is disabled by '
      '$disableSelfInstallEnvironmentVariable ($targetPath)';
}

const String _appId = 'net.xzos.upgradeall';

/// getter data directory of the desktop builds (same as LinuxGetterAdapter).
String defaultDesktopGetterDirectory() {
  if (Platform.isWindows) {
    final base =
        Platform.environment['LOCALAPPDATA'] ??
        Platform.environment['APPDATA'] ??
        Directory.current.path;
    return '$base\\\$_appId\\getter';
  }
  return '${xdg.dataHome.path}/$_appId/getter';
}

/// Test override for [defaultDesktopGetterDirectory].
String? debugGetterDirectoryOverride;

bool _tracksUpgradeAllReleases(String lua) =>
    lua.contains('github_releases') &&
    RegExp(r'''owner\s*=\s*["']DUpdateSystem["']''').hasMatch(lua) &&
    RegExp(r'''repo\s*=\s*["']UpgradeAll["']''').hasMatch(lua);

/// Package ids in getter's `local` repository whose rule tracks UpgradeAll's
/// own releases, whatever the package directory (and so the id) was renamed
/// to, e.g. `generic/upgradeall-sys`.
Future<Set<String>> localSelfReleasePackageIds({
  String? getterDirectory,
}) async {
  final root = Directory(
    '${getterDirectory ?? debugGetterDirectoryOverride ?? defaultDesktopGetterDirectory()}/repo/local',
  );
  final ids = <String>{};
  try {
    if (!await root.exists()) return ids;
    await for (final entity in root.list(recursive: true, followLinks: true)) {
      if (entity is! File || !entity.path.endsWith('.lua')) continue;
      String lua;
      try {
        lua = await entity.readAsString();
      } on FileSystemException {
        continue;
      }
      if (!_tracksUpgradeAllReleases(lua)) continue;
      final relative = entity.parent.path
          .substring(root.path.length)
          .replaceAll('\\', '/')
          .replaceAll(RegExp(r'^/+'), '');
      if (relative.isNotEmpty) ids.add(relative);
    }
  } on FileSystemException {
    // Unreadable repository: nothing to add.
  }
  return ids;
}

/// Resolves which library packages update the running copy of UpgradeAll.
class SelfPackageResolver {
  SelfPackageResolver({
    this.listAppImages,
    this.localSelfPackages,
    this.runningPaths,
  });

  final Future<List<AppImageEntry>> Function()? listAppImages;
  final Future<Set<String>> Function()? localSelfPackages;
  final List<String>? runningPaths;

  /// True when updating [packageId] would install or overwrite the running
  /// copy. The built-in self entry and renamed copies of its rule download
  /// UpgradeAll itself, which replaces the running path; an AppImage bound to
  /// the package targets that AppImage file.
  Future<bool> packageTargetsSelf(String packageId) async {
    final running = runningPaths ?? currentRunningSelfPaths();
    if (running.isEmpty) return false;
    final id = packageId.trim();
    if (id == selfTrackingPackageId) return true;
    try {
      final local = await (localSelfPackages ?? localSelfReleasePackageIds)();
      if (local.contains(id)) return true;
    } catch (_) {
      // Ignore scan failures.
    }
    final list = listAppImages;
    if (list != null) {
      try {
        final bound = packageIdsBoundToRunningSelf(
          await list(),
          runningPaths: running,
        );
        if (bound.contains(id)) return true;
      } catch (_) {
        // Ignore listing failures.
      }
    }
    return false;
  }

  /// True when the update/install button for [packageId] must be disabled.
  Future<bool> packageSelfActionDisabled(String packageId) async =>
      selfInstallDisabledByEnvironment && await packageTargetsSelf(packageId);
}

/// True when starting an update of [packageId] must be refused because it
/// would install or overwrite the running copy and
/// `UPGRADEALL_DISABLE_SELF_INSTALL` is set.
Future<bool> packageSelfActionBlocked(
  GetterAdapter getter,
  String packageId,
) async {
  if (!selfInstallDisabledByEnvironment) return false;
  final GetterRpcClient? rpc = getter is GetterRpcClient
      ? getter as GetterRpcClient
      : null;
  final resolver = SelfPackageResolver(
    listAppImages: rpc == null ? null : () => AppImageRpcClient(rpc).list(),
  );
  return resolver.packageTargetsSelf(packageId);
}
