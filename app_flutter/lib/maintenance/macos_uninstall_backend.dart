import 'dart:io';

import '../l10n/gen/app_localizations.dart';
import '../shared/uninstall_dialog.dart';
import 'desktop_storage.dart';

/// Returns the `.app` bundle that contains [executable], or null when the
/// executable does not run from a bundle.
String? macOsAppBundleFor(String executable) {
  var directory = File(executable).parent;
  while (true) {
    if (directory.path.endsWith('.app')) return directory.path;
    final parent = directory.parent;
    if (parent.path == directory.path) return null;
    directory = parent;
  }
}

/// Moves [path] to the macOS Trash.
///
/// Asks Finder first, which records the original location so the item can be
/// put back. Falls back to moving it into `~/.Trash`.
typedef TrashMover = Future<void> Function(String path);

Future<void> moveToMacOsTrash(String path, {String? home}) async {
  final quoted = path.replaceAll('\\', '\\\\').replaceAll('"', '\\"');
  try {
    final result = await Process.run('osascript', <String>[
      '-e',
      'tell application "Finder" to delete POSIX file "$quoted"',
    ]);
    if (result.exitCode == 0) return;
  } on ProcessException {
    // Fall through to moving it ourselves.
  }
  final trash = Directory('${home ?? Platform.environment['HOME'] ?? ''}/.Trash');
  await trash.create(recursive: true);
  final name = path.split('/').last;
  var target = '${trash.path}/$name';
  if (await FileSystemEntity.type(target, followLinks: false) !=
      FileSystemEntityType.notFound) {
    target = '${trash.path}/${DateTime.now().millisecondsSinceEpoch}-$name';
  }
  await Directory(path).rename(target);
}

/// Uninstalls the native macOS app by moving its `.app` bundle to the Trash.
class MacOsUninstallBackend extends UninstallBackend {
  MacOsUninstallBackend({
    String? executablePath,
    DesktopStoragePaths? paths,
    TrashMover? trash,
    void Function()? exitApp,
  }) : _executablePath = executablePath ?? Platform.resolvedExecutable,
       _paths = paths ?? DesktopStoragePaths.resolve(os: DesktopOs.macos),
       _trash = trash ?? moveToMacOsTrash,
       _exitApp = exitApp ?? _defaultExit;

  final String _executablePath;
  final DesktopStoragePaths _paths;
  final TrashMover _trash;
  final void Function() _exitApp;

  static void _defaultExit() => exit(0);

  String? get bundlePath => macOsAppBundleFor(_executablePath);

  @override
  Future<bool> isAvailable() async {
    final bundle = bundlePath;
    return bundle != null && await Directory(bundle).exists();
  }

  @override
  String? confirmationBody(AppLocalizations l10n) => l10n.uninstallSelfMacBody;

  /// Moves the bundle to the Trash. When [deleteUserData] is true, also
  /// removes the Application Support, Caches and Preferences entries for
  /// `net.xzos.upgradeall`.
  @override
  Future<void> uninstall({required bool deleteUserData}) async {
    final bundle = bundlePath;
    if (bundle == null) {
      throw StateError('UpgradeAll is not running from an app bundle');
    }
    await _trash(bundle);
    if (deleteUserData) {
      await deleteMacOsUserData(_paths);
    }
    _exitApp();
  }
}

/// Deletes the macOS user-data entries of UpgradeAll.
Future<void> deleteMacOsUserData(DesktopStoragePaths paths) async {
  for (final entry in paths.userDataEntries) {
    await deletePathIfExists(entry);
  }
}
