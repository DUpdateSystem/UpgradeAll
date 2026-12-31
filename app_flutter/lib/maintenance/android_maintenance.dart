import 'package:flutter/services.dart';

import '../l10n/gen/app_localizations.dart';
import '../shared/uninstall_dialog.dart';

/// Android host channel for uninstalling UpgradeAll and clearing its caches.
class AndroidMaintenanceChannel {
  const AndroidMaintenanceChannel({
    this.channel = const MethodChannel('net.xzos.upgradeall/maintenance'),
  });

  final MethodChannel channel;

  /// Opens the Android system uninstall dialog for UpgradeAll.
  Future<void> requestUninstall() => channel.invokeMethod<void>('uninstallSelf');

  Future<int> cacheSize() async =>
      await channel.invokeMethod<int>('cacheSize') ?? 0;

  Future<int> clearCache(List<String> protectedTaskIds) async =>
      await channel.invokeMethod<int>('clearCache', <String, Object?>{
        'protected_task_ids': protectedTaskIds,
      }) ??
      0;
}

/// Uninstalls UpgradeAll on Android through the system uninstall dialog.
///
/// Android's own dialog asks whether to keep app data (its default is not
/// under our control), so our confirmation shows a short note instead of a
/// second checkbox.
class AndroidUninstallBackend extends UninstallBackend {
  const AndroidUninstallBackend({
    this.channel = const AndroidMaintenanceChannel(),
  });

  final AndroidMaintenanceChannel channel;

  @override
  Future<bool> isAvailable() async => true;

  @override
  bool get supportsDeleteUserData => false;

  @override
  bool get showsSystemDataChoiceNote => true;

  @override
  String? confirmationBody(AppLocalizations l10n) =>
      l10n.uninstallSelfAndroidBody;

  @override
  Future<void> uninstall({required bool deleteUserData}) =>
      channel.requestUninstall();
}
