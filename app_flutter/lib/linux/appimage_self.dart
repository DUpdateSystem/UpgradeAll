import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:xdg_directories/xdg_directories.dart' as xdg;

import '../shared/self_install_policy.dart';
import '../shared/self_tracking.dart';

/// Desktop application id; also the desktop-file and icon basename.
const String appImageDesktopId = 'net.xzos.upgradeall';

/// getter package id of the built-in self-tracking entry.
const String appImageSelfPackageId = selfTrackingPackageId;

const String _iconFileName = '$appImageDesktopId.png';
const String _iconSize = '192x192';

/// AppImage architecture name used in release asset names.
String appImageArchName([Abi? abi]) {
  final current = abi ?? Abi.current();
  return switch (current) {
    Abi.linuxX64 => 'x86_64',
    Abi.linuxArm64 => 'aarch64',
    _ => current.toString().replaceFirst('linux_', ''),
  };
}

/// Release asset tracked for self-updates on [arch].
String appImageAssetName(String arch) => 'UpgradeAll-$arch.AppImage';

String _normalize(String path) {
  try {
    return File(path).resolveSymbolicLinksSync();
  } on FileSystemException {
    return File(path).absolute.path;
  }
}

bool sameFilePath(String a, String b) => _normalize(a) == _normalize(b);

/// Paths of the per-user installation under the XDG data directory.
class AppImageInstallPaths {
  const AppImageInstallPaths({required this.dataHome, required this.arch});

  /// Resolves `$XDG_DATA_HOME` (default `~/.local/share`) via xdg_directories.
  factory AppImageInstallPaths.resolve({String? arch, Directory? dataHome}) {
    return AppImageInstallPaths(
      dataHome: (dataHome ?? xdg.dataHome).path,
      arch: arch ?? appImageArchName(),
    );
  }

  final String dataHome;
  final String arch;

  String get installedAppImage =>
      '$dataHome/upgradeall/${appImageAssetName(arch)}';

  String get desktopEntry =>
      '$dataHome/applications/$appImageDesktopId.desktop';

  String get icon => '$dataHome/icons/hicolor/$_iconSize/apps/$_iconFileName';

  bool get isInstalled => File(installedAppImage).existsSync();
}

/// The AppImage this process was launched from.
class RunningAppImage {
  const RunningAppImage({required this.path, required this.paths});

  /// Detects a Linux AppImage launch through `$APPIMAGE`.
  ///
  /// Returns null off Linux, when `$APPIMAGE` is unset or empty, or when it
  /// does not point at an existing file.
  static RunningAppImage? detect({
    bool? isLinux,
    Map<String, String>? environment,
    AppImageInstallPaths? paths,
  }) {
    if (!(isLinux ?? Platform.isLinux)) return null;
    final env = environment ?? Platform.environment;
    final appImage = env['APPIMAGE']?.trim() ?? '';
    if (appImage.isEmpty || !File(appImage).existsSync()) return null;
    return RunningAppImage(
      path: File(appImage).absolute.path,
      paths: paths ?? AppImageInstallPaths.resolve(),
    );
  }

  final String path;
  final AppImageInstallPaths paths;

  /// True when this process runs the installed copy.
  bool get isInstalledCopy => sameFilePath(path, paths.installedAppImage);

  /// The file self-updates replace: always the AppImage this process is
  /// running from (`$APPIMAGE`), never another installed copy elsewhere.
  String get updateTarget => path;
}

/// Quotes one argument for a desktop-entry `Exec=`/`TryExec=` value.
String quoteDesktopExecArgument(String value) {
  final escaped = value
      .replaceAll('\\', '\\\\')
      .replaceAll('"', '\\"')
      .replaceAll('`', '\\`')
      .replaceAll(r'$', r'\$')
      .replaceAll('%', '%%');
  return '"$escaped"';
}

/// Desktop entry that launches the installed AppImage.
String buildInstalledDesktopEntry(String installedPath) {
  final exec = quoteDesktopExecArgument(installedPath);
  return '[Desktop Entry]\n'
      'Type=Application\n'
      'Name=UpgradeAll\n'
      'Exec=$exec\n'
      'TryExec=$exec\n'
      'Icon=$appImageDesktopId\n'
      'Categories=Utility;\n'
      'Terminal=false\n';
}

typedef ProcessRunner =
    Future<ProcessResult> Function(
      String executable,
      List<String> arguments, {
      String? workingDirectory,
    });

Future<ProcessResult> _runProcess(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
}) => Process.run(executable, arguments, workingDirectory: workingDirectory);

Future<void> _makeExecutable(String path) async {
  final result = await Process.run('chmod', <String>['755', path]);
  if (result.exitCode != 0) {
    throw FileSystemException('chmod failed: ${result.stderr}', path);
  }
}

Future<void> _writeFileAtomically(String path, String contents) async {
  final file = File(path);
  await file.parent.create(recursive: true);
  final temp = File('$path.$pid.tmp');
  await temp.writeAsString(contents, flush: true);
  await temp.rename(path);
}

/// Result of installing the running AppImage for the current user.
class AppImageInstallResult {
  const AppImageInstallResult({
    required this.installedPath,
    this.iconInstalled = true,
  });

  final String installedPath;
  final bool iconInstalled;
}

/// Copies the running AppImage into the XDG data directory and registers the
/// desktop entry and icon. Never moves or deletes the original file and never
/// asks for elevated privileges.
Future<AppImageInstallResult> installRunningAppImage(
  RunningAppImage running, {
  ProcessRunner runProcess = _runProcess,
}) async {
  if (selfInstallDisabledByEnvironment) {
    throw SelfInstallDisabledException(running.path);
  }
  final paths = running.paths;
  final target = paths.installedAppImage;
  if (!sameFilePath(running.path, target)) {
    await File(target).parent.create(recursive: true);
    final temp = '$target.$pid.install';
    try {
      await File(running.path).copy(temp);
      await _makeExecutable(temp);
      await File(temp).rename(target);
    } finally {
      final leftover = File(temp);
      if (leftover.existsSync()) await leftover.delete();
    }
  }

  var iconInstalled = false;
  final extractDir = await Directory.systemTemp.createTemp('upgradeall-icon-');
  try {
    final result = await runProcess(target, <String>[
      '--appimage-extract',
      _iconFileName,
    ], workingDirectory: extractDir.path);
    final extracted = File('${extractDir.path}/squashfs-root/$_iconFileName');
    if (result.exitCode == 0 && extracted.existsSync()) {
      await File(paths.icon).parent.create(recursive: true);
      await extracted.copy(paths.icon);
      iconInstalled = true;
    }
  } on ProcessException {
    iconInstalled = false;
  } finally {
    try {
      await extractDir.delete(recursive: true);
    } on FileSystemException {
      // Temporary directory cleanup is best effort.
    }
  }

  await _writeFileAtomically(
    paths.desktopEntry,
    buildInstalledDesktopEntry(target),
  );
  await _refreshDesktopDatabase(paths, runProcess);
  return AppImageInstallResult(
    installedPath: target,
    iconInstalled: iconInstalled,
  );
}

Future<void> _refreshDesktopDatabase(
  AppImageInstallPaths paths,
  ProcessRunner runProcess,
) async {
  try {
    await runProcess('update-desktop-database', <String>[
      '${paths.dataHome}/applications',
    ]);
  } on ProcessException {
    // Optional tool; the desktop picks the entry up without it.
  }
}

/// Removes the installed AppImage, its desktop entry and its icon.
Future<void> uninstallInstalledAppImage(
  AppImageInstallPaths paths, {
  ProcessRunner runProcess = _runProcess,
}) async {
  for (final path in <String>[
    paths.installedAppImage,
    paths.desktopEntry,
    paths.icon,
  ]) {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
  final dir = Directory('${paths.dataHome}/upgradeall');
  try {
    if (await dir.exists() && await dir.list().isEmpty) await dir.delete();
  } on FileSystemException {
    // Leaving an empty directory behind is harmless.
  }
  await _refreshDesktopDatabase(paths, runProcess);
}

/// Starts the installed copy detached from this process.
Future<void> launchInstalledAppImage(AppImageInstallPaths paths) async {
  await Process.start(
    paths.installedAppImage,
    const <String>[],
    mode: ProcessStartMode.detached,
  );
}

/// Outcome of replacing the AppImage with a downloaded new version.
enum AppImageReplaceOutcome { replaced, notWritable, verificationFailed }

Future<String?> _sha256Of(String path) async {
  try {
    final result = await Process.run('sha256sum', <String>[path]);
    if (result.exitCode != 0) return null;
    final out = (result.stdout as String).trim().split(RegExp(r'\s+'));
    return out.isEmpty ? null : out.first.toLowerCase();
  } on ProcessException {
    return null;
  }
}

/// True when [directory] accepts new files.
Future<bool> directoryIsWritable(String directory) async {
  final probe = File(
    '$directory/.upgradeall-write-test.$pid.${DateTime.now().microsecondsSinceEpoch}',
  );
  try {
    await probe.writeAsBytes(const <int>[], flush: true);
    await probe.delete();
    return true;
  } on FileSystemException {
    return false;
  }
}

/// Puts the verified download [downloadedPath] in place of [target].
///
/// The new file is staged in the same directory as [target] and then renamed
/// over it, so the replacement is atomic. When getter recorded a SHA-256 for
/// the download, the staged copy must match it.
Future<AppImageReplaceOutcome> replaceAppImage({
  required String downloadedPath,
  required String target,
  String? expectedSha256,
}) async {
  if (selfOverwriteBlocked(target)) {
    throw SelfInstallDisabledException(target);
  }
  final directory = File(target).parent.path;
  if (!await directoryIsWritable(directory)) {
    return AppImageReplaceOutcome.notWritable;
  }
  final staged =
      '$directory/.${File(target).uri.pathSegments.last}.$pid.update';
  try {
    await File(downloadedPath).copy(staged);
    final expected = expectedSha256?.trim().toLowerCase() ?? '';
    if (expected.length == 64) {
      final actual = await _sha256Of(staged);
      if (actual != expected) {
        return AppImageReplaceOutcome.verificationFailed;
      }
    }
    await _makeExecutable(staged);
    await File(staged).rename(target);
    return AppImageReplaceOutcome.replaced;
  } on FileSystemException {
    return AppImageReplaceOutcome.notWritable;
  } finally {
    final leftover = File(staged);
    if (leftover.existsSync()) {
      try {
        await leftover.delete();
      } on FileSystemException {
        // Best effort.
      }
    }
  }
}

/// Version of this build from the `version.json` Flutter writes next to the
/// Linux executable's assets.
Future<String?> readBuildVersion({String? executablePath}) async {
  final exeDir = File(
    executablePath ?? Platform.resolvedExecutable,
  ).parent.path;
  final file = File('$exeDir/data/flutter_assets/version.json');
  try {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is Map && json['version'] is String) {
      final version = (json['version'] as String).trim();
      return version.isEmpty ? null : version;
    }
  } on FileSystemException {
    return null;
  } on FormatException {
    return null;
  }
  return null;
}
