import 'dart:io';

import '../shared/uninstall_dialog.dart';
import 'windows_self.dart';

/// Uninstalls the per-user Windows installation through the uninstaller the
/// installer registered under HKCU (Inno Setup `unins000.exe`).
///
/// The uninstaller runs silently after this process exits, so it can remove
/// the running program files. It never needs administrator rights.
class WindowsUninstallBackend extends UninstallBackend {
  WindowsUninstallBackend({
    Future<RunningWindowsApp?> Function()? detect,
    Future<void> Function(String path, {required bool deleteUserData})?
    scheduleUninstall,
    void Function()? exitApp,
  }) : _detect = detect ?? RunningWindowsApp.detect,
       _schedule = scheduleUninstall ?? _defaultSchedule,
       _exitApp = exitApp ?? _defaultExit;

  final Future<RunningWindowsApp?> Function() _detect;
  final Future<void> Function(String path, {required bool deleteUserData})
  _schedule;
  final void Function() _exitApp;

  static Future<void> _defaultSchedule(
    String path, {
    required bool deleteUserData,
  }) => scheduleSilentUninstaller(path, deleteUserData: deleteUserData);

  static void _defaultExit() => exit(0);

  Future<String?> _uninstaller() async {
    final running = await _detect();
    if (running == null || !running.isInstalledCopy) return null;
    return running.uninstallerPath;
  }

  @override
  Future<bool> isAvailable() async => await _uninstaller() != null;

  @override
  Future<void> uninstall({required bool deleteUserData}) async {
    final uninstaller = await _uninstaller();
    if (uninstaller == null) {
      throw StateError('No registered uninstaller');
    }
    await _schedule(uninstaller, deleteUserData: deleteUserData);
    _exitApp();
  }
}
