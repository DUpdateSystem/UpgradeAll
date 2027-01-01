import 'dart:io';

import '../getter_adapter.dart';
import '../shared/uninstall_dialog.dart';
import '../windows/windows_uninstall_backend.dart';
import 'android_maintenance.dart';
import 'cache_maintenance.dart';
import 'desktop_cache_maintenance.dart';
import 'macos_uninstall_backend.dart';

export 'cache_maintenance.dart';
export 'cache_tile.dart';

/// Uninstall backend for the current native platform.
///
/// Linux is excluded on purpose: its uninstall stays the Settings AppImage
/// entry.
UninstallBackend? defaultPlatformUninstallBackend(GetterAdapter? getter) {
  if (Platform.isWindows) return WindowsUninstallBackend();
  if (Platform.isAndroid) return const AndroidUninstallBackend();
  if (Platform.isMacOS) return MacOsUninstallBackend();
  return null;
}

/// Whether the Settings uninstall entry is the Linux AppImage entry.
bool get usesLinuxUninstallTile =>
    Platform.isLinux || Platform.operatingSystem == 'freebsd';

CacheMaintenance defaultCacheMaintenance(GetterAdapter? getter) {
  if (Platform.isAndroid) return AndroidCacheMaintenance(getter: getter);
  return DesktopCacheMaintenance(getter: getter);
}
