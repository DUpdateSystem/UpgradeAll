import 'dart:async';

import 'package:flutter/painting.dart';

import '../data/getter_config_rpc.dart';
import '../data/getter_rpc.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/uninstall_dialog.dart';
import 'cache_maintenance.dart';

/// Hidden request file the macOS launcher watches. It lives under
/// `etc/portage/patches/`, where getter accepts reads and writes and ignores
/// dot-prefixed names and non-patch files.
const String macOsMaintenanceRequestPath =
    'etc/portage/patches/.upgradeall-maintenance-request';

/// Status file written by the macOS launcher.
const String macOsMaintenanceStatusPath =
    'etc/portage/patches/.upgradeall-maintenance-status';

Map<String, String> parseMaintenanceStatus(String text) {
  final values = <String, String>{};
  for (final line in text.split('\n')) {
    final index = line.indexOf('=');
    if (index <= 0) continue;
    values[line.substring(0, index).trim()] = line.substring(index + 1).trim();
  }
  return values;
}

/// Talks to the maintenance watcher in the macOS `UpgradeAll.app` launcher
/// through getter's config file RPC, which the Web UI can reach.
class MacOsLauncherMaintenance {
  MacOsLauncherMaintenance(
    GetterRpcClient rpc, {
    this.timeout = const Duration(seconds: 20),
    this.pollInterval = const Duration(milliseconds: 400),
  }) : _config = GetterConfigRpcClient(rpc);

  final GetterConfigRpcClient _config;
  final Duration timeout;
  final Duration pollInterval;

  Future<Map<String, String>> _readStatus() async {
    try {
      final result = await _config.fileRead(macOsMaintenanceStatusPath);
      if (!result.exists) return <String, String>{};
      return parseMaintenanceStatus(result.bytes);
    } catch (_) {
      return <String, String>{};
    }
  }

  /// Whether the launcher watcher is running (it refreshes a heartbeat).
  Future<bool> isAvailable() async {
    final status = await _readStatus();
    final heartbeat = int.tryParse(status['heartbeat'] ?? '');
    if (heartbeat == null) return false;
    final age = DateTime.now().millisecondsSinceEpoch ~/ 1000 - heartbeat;
    return age.abs() < 30;
  }

  Future<Map<String, String>> request(
    String action, {
    bool deleteUserData = false,
    Set<String> protectedTaskIds = const <String>{},
  }) async {
    final nonce = DateTime.now().microsecondsSinceEpoch.toString();
    final current = await _config.fileRead(macOsMaintenanceRequestPath);
    final safeIds = protectedTaskIds
        .where((id) => RegExp(r'^[A-Za-z0-9_.-]+$').hasMatch(id))
        .join(',');
    await _config.fileWrite(
      path: macOsMaintenanceRequestPath,
      bytes:
          'action=$action\n'
          'nonce=$nonce\n'
          'delete_user_data=${deleteUserData ? 1 : 0}\n'
          'protected=$safeIds\n',
      baseHash: current.baseHash,
    );
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(pollInterval);
      final status = await _readStatus();
      if (status['nonce'] == nonce && status['result'] != null) {
        if (status['result'] != 'ok') {
          throw StateError(status['message'] ?? status['result']!);
        }
        return status;
      }
    }
    throw TimeoutException('The macOS launcher did not respond');
  }
}

/// Uninstalls the macOS app from the Web UI through the launcher watcher.
class MacOsWebUninstallBackend extends UninstallBackend {
  const MacOsWebUninstallBackend(this.maintenance);

  final MacOsLauncherMaintenance maintenance;

  @override
  Future<bool> isAvailable() => maintenance.isAvailable();

  @override
  String? confirmationBody(AppLocalizations l10n) => l10n.uninstallSelfMacBody;

  @override
  Future<void> uninstall({required bool deleteUserData}) async {
    await maintenance.request('uninstall', deleteUserData: deleteUserData);
  }
}

/// Cache maintenance for the macOS Web UI, handled by the launcher watcher.
class MacOsWebCacheMaintenance extends CacheMaintenance {
  const MacOsWebCacheMaintenance(this.maintenance, {this.getter});

  final MacOsLauncherMaintenance maintenance;
  final GetterAdapter? getter;

  int _bytes(Map<String, String> status) =>
      int.tryParse(status['cache_bytes'] ?? '') ?? 0;

  @override
  Future<int> cacheSizeBytes() async =>
      _bytes(await maintenance.request('cache_size')) +
      _imageBytes();

  int _imageBytes() => PaintingBinding.instance.imageCache.currentSizeBytes;

  @override
  Future<int> clearCache() async {
    final protectedIds = await protectedDownloadTaskIds(getter);
    final status = await maintenance.request(
      'clear_cache',
      protectedTaskIds: protectedIds,
    );
    clearFlutterImageCache();
    return _bytes(status);
  }
}
