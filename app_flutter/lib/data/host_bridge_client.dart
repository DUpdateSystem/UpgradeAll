/// Narrow Dart wrapper over Android's `net.xzos.upgradeall/host_bridge`
/// MethodChannel for Keystore secret presence checks, Google Play anonymous
/// probe / WebView login, and root module manager detection.
///
/// Raw secrets (OAuth tokens, AAS tokens, cookies, PATs) are intentionally
/// never returned by the host bridge or exposed to Dart.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Redacted result returned by `play.launchWebLogin`.
class HostPlayWebLoginResult {
  const HostPlayWebLoginResult({
    required this.ok,
    this.cancelled = false,
    this.emailMasked,
    this.displayName,
    this.errorCode,
    this.message,
  });

  final bool ok;
  final bool cancelled;
  final String? emailMasked;
  final String? displayName;
  final String? errorCode;
  final String? message;

  factory HostPlayWebLoginResult.fromJson(Map<String, Object?> json) {
    return HostPlayWebLoginResult(
      ok: json['ok'] == true,
      cancelled: json['cancelled'] == true || json['error_code'] == 'cancelled',
      emailMasked: json['account_email_masked'] as String?,
      displayName: json['display_name'] as String?,
      errorCode: json['error_code'] as String?,
      message: json['message'] as String?,
    );
  }
}

/// Optional Android capability for the "Install unknown apps" permission.
abstract interface class InstallPermissionHost {
  Future<bool> openInstallPermissionSettings();
  Future<bool> canInstallPackages();
}

/// Optional Android capability that checks a downloaded file before it is
/// saved or opened with another app.
abstract interface class ArtifactVerificationHost {
  Future<Map<String, Object?>> verifyArtifactForExport({
    required String path,
    String? sha256,
    String? packageName,
  });
}

/// Abstract host bridge contract so widget tests can inject a fake client.
abstract interface class HostBridgeClient {
  Future<bool> hasSecret(String ref);
  Future<Map<String, Object?>> playStatus();
  Future<Map<String, Object?>> playProbeAnonymous();
  Future<HostPlayWebLoginResult> playLaunchWebLogin();
  Future<Map<String, Object?>> playReset();
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false});
  Future<Map<String, Object?>> rootListModules();

  /// Starts an Android PackageInstaller session for one APK or split APKs and
  /// completes with the terminal install result.
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  });

  /// Installs a Magisk/KernelSU/APatch module zip through the root bridge.
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  });

  /// Lets the user save a staged artifact through the SAF document picker.
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  });

  /// Opens a staged artifact with an external app through a FileProvider URI.
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  });

  /// Installs one APK or split APKs through root (`su` + `pm install-*`).
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  });

  /// Installs one APK or split APKs through the Shizuku shell.
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  });

  /// Persisted installer preferences: `installer_method`
  /// (`system` / `shizuku` / `root`) and `auto_delete_staged_artifact`.
  Future<Map<String, Object?>> installPreferences();

  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  });

  /// Shizuku state: `state` (ready / permission_required / permission_denied /
  /// not_running / not_installed), `ready`, `binder_alive`, ...
  Future<Map<String, Object?>> shizukuStatus();

  /// Asks the user for Shizuku permission and returns the resulting status.
  Future<Map<String, Object?>> shizukuRequestPermission();

  /// Background update check preferences (M3): `enabled`, `interval_hours`,
  /// `wifi_only`, `charging_only`, `require_battery_not_low`,
  /// `notify_updates`, `interval_options_hours`, `last_result`,
  /// `notifications`.
  Future<Map<String, Object?>> backgroundCheckConfig();

  /// Saves a partial background check config and reschedules WorkManager.
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  });

  /// Enqueues an immediate one-shot background update check.
  Future<Map<String, Object?>> runBackgroundCheckNow();

  /// Notification permission: `granted`, `runtime_permission_required`,
  /// `can_request`.
  Future<Map<String, Object?>> notificationPermissionStatus();

  /// Shows the Android 13+ notification permission dialog when needed.
  Future<Map<String, Object?>> requestNotificationPermission();

  /// Starts, updates or stops the download/install foreground service.
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  });

  Future<Map<String, Object?>> foregroundDownloadServiceStatus();

  /// Destination (`updates` / `tasks`) requested by a notification tap, once.
  Future<String?> consumeLaunchDestination();
}

/// Default [MethodChannel]-backed implementation talking to
/// `HostBridgeChannelHandler` on Android.
class MethodChannelHostBridgeClient
    implements
        HostBridgeClient,
        InstallPermissionHost,
        ArtifactVerificationHost {
  const MethodChannelHostBridgeClient({
    this._channel = const MethodChannel('net.xzos.upgradeall/host_bridge'),
  });

  final MethodChannel _channel;

  @override
  Future<bool> hasSecret(String ref) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'secrets.has',
        <String, Object?>{'ref': ref},
      );
      return result == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<Map<String, Object?>> playStatus() => _invokeJson('play.status');

  @override
  Future<Map<String, Object?>> playProbeAnonymous() =>
      _invokeJson('play.probeAnonymous');

  @override
  Future<HostPlayWebLoginResult> playLaunchWebLogin() async {
    final json = await _invokeJson('play.launchWebLogin');
    return HostPlayWebLoginResult.fromJson(json);
  }

  @override
  Future<Map<String, Object?>> playReset() => _invokeJson('play.reset');

  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) =>
      _invokeJson('root.detect', <String, Object?>{
        'force_refresh': forceRefresh,
      });

  @override
  Future<Map<String, Object?>> rootListModules() =>
      _invokeJson('root.listModules');

  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) => _invokeJson('install.apkSession', <String, Object?>{
    'apk_paths': apkPaths,
    'task_id': ?taskId,
    'package_name': ?packageName,
  });

  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) => _invokeJson('install.magiskModule', <String, Object?>{
    'zip_path': zipPath,
    'manager': ?manager,
    'task_id': ?taskId,
  });

  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) => _invokeJson('install.exportSaf', <String, Object?>{
    'path': path,
    'suggested_name': ?suggestedName,
    'mime_type': ?mimeType,
  });

  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) => _invokeJson('install.openExternal', <String, Object?>{
    'path': path,
    'mime_type': ?mimeType,
  });

  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) => _invokeJson('install.rootApk', <String, Object?>{
    'apk_paths': apkPaths,
    'task_id': ?taskId,
    'package_name': ?packageName,
  });

  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) => _invokeJson('install.shizukuApk', <String, Object?>{
    'apk_paths': apkPaths,
    'task_id': ?taskId,
    'package_name': ?packageName,
  });

  @override
  Future<bool> openInstallPermissionSettings() async {
    final result = await _invokeJson('install.openPermissionSettings');
    return result['ok'] == true;
  }

  @override
  Future<bool> canInstallPackages() async {
    final result = await _invokeJson('install.permissionStatus');
    return result['authorized'] == true;
  }

  @override
  Future<Map<String, Object?>> verifyArtifactForExport({
    required String path,
    String? sha256,
    String? packageName,
  }) => _invokeJson('install.verifyExport', <String, Object?>{
    'path': path,
    'sha256': ?sha256,
    'package_name': ?packageName,
  });

  @override
  Future<Map<String, Object?>> installPreferences() =>
      _invokeJson('install.preferences');

  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) => _invokeJson('install.setPreferences', <String, Object?>{
    'installer_method': ?installerMethod,
    'auto_delete_staged_artifact': ?autoDeleteStagedArtifact,
  });

  @override
  Future<Map<String, Object?>> shizukuStatus() => _invokeJson('shizuku.status');

  @override
  Future<Map<String, Object?>> shizukuRequestPermission() =>
      _invokeJson('shizuku.requestPermission');

  @override
  Future<Map<String, Object?>> backgroundCheckConfig() =>
      _invokeJson('backgroundCheck.config');

  @override
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  }) => _invokeJson('backgroundCheck.setConfig', <String, Object?>{
    'enabled': ?enabled,
    'interval_hours': ?intervalHours,
    'wifi_only': ?wifiOnly,
    'charging_only': ?chargingOnly,
    'require_battery_not_low': ?requireBatteryNotLow,
    'notify_updates': ?notifyUpdates,
  });

  @override
  Future<Map<String, Object?>> runBackgroundCheckNow() =>
      _invokeJson('backgroundCheck.runNow');

  @override
  Future<Map<String, Object?>> notificationPermissionStatus() =>
      _invokeJson('notifications.permissionStatus');

  @override
  Future<Map<String, Object?>> requestNotificationPermission() =>
      _invokeJson('notifications.requestPermission');

  @override
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  }) => _invokeJson('foregroundService.sync', <String, Object?>{
    'active_count': activeCount,
    'percent': ?percent,
    'labels': labels,
  });

  @override
  Future<Map<String, Object?>> foregroundDownloadServiceStatus() =>
      _invokeJson('foregroundService.status');

  @override
  Future<String?> consumeLaunchDestination() async {
    final json = await _invokeJson('backgroundCheck.consumeLaunchDestination');
    final destination = json['destination'];
    return destination is String && destination.isNotEmpty ? destination : null;
  }

  Future<Map<String, Object?>> _invokeJson(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    try {
      final raw = await _channel.invokeMethod<String>(method, args);
      if (raw == null || raw.isEmpty) {
        return const <String, Object?>{
          'ok': false,
          'error_code': 'empty_response',
          'message': 'Host bridge returned an empty response.',
        };
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
      if (decoded is Map) return decoded.cast<String, Object?>();
      return const <String, Object?>{
        'ok': false,
        'error_code': 'invalid_response',
        'message': 'Host bridge returned a non-object response.',
      };
    } on MissingPluginException {
      return <String, Object?>{
        'ok': false,
        'error_code': 'unavailable',
        'message': 'Host bridge is not available on this platform.',
      };
    } on PlatformException catch (error) {
      return <String, Object?>{
        'ok': false,
        'error_code': error.code,
        'message': error.message ?? 'Host bridge call failed.',
      };
    } on FormatException catch (error) {
      return <String, Object?>{
        'ok': false,
        'error_code': 'invalid_json',
        'message': error.message,
      };
    }
  }
}

/// One installed Magisk/KernelSU/APatch module reported by
/// `root.listModules` (`RootModulesBridge.listModules`).
class RootModuleInventoryItem {
  const RootModuleInventoryItem({
    required this.moduleId,
    this.name,
    this.versionName,
    this.versionCode,
    this.author,
    this.description,
    this.enabled = true,
    this.pendingReboot = false,
    this.removeMarked = false,
  });

  final String moduleId;
  final String? name;
  final String? versionName;
  final int? versionCode;

  /// `module.prop` `author`, when the host reports it.
  final String? author;

  /// `module.prop` `description`, when the host reports it.
  final String? description;
  final bool enabled;
  final bool pendingReboot;
  final bool removeMarked;

  String get displayName =>
      name == null || name!.trim().isEmpty ? moduleId : name!;

  factory RootModuleInventoryItem.fromJson(Map<String, Object?> json) {
    String? str(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final code = json['version_code'];
    return RootModuleInventoryItem(
      moduleId: str(json['module_id']) ?? '',
      name: str(json['name']),
      versionName: str(json['version_name']),
      versionCode: code is int
          ? code
          : code is num
          ? code.toInt()
          : code is String
          ? int.tryParse(code)
          : null,
      author: str(json['author']),
      description: str(json['description']),
      enabled: json['enabled'] != false,
      pendingReboot: json['pending_reboot'] == true,
      removeMarked: json['remove_marked'] == true,
    );
  }
}

/// Result of listing installed root modules.
class RootModulesInventory {
  const RootModulesInventory({
    required this.status,
    this.modules = const <RootModuleInventoryItem>[],
    this.error,
  });

  /// `ok`, `root_unavailable`, or a host bridge error code.
  final String status;
  final List<RootModuleInventoryItem> modules;
  final String? error;

  bool get available => status == 'ok';

  factory RootModulesInventory.fromJson(Map<String, Object?> json) {
    final rawModules = json['modules'];
    final modules = <RootModuleInventoryItem>[
      if (rawModules is List)
        for (final item in rawModules)
          if (item is Map)
            RootModuleInventoryItem.fromJson(item.cast<String, Object?>()),
    ]..removeWhere((m) => m.moduleId.isEmpty);
    final status = json['status'];
    final error = json['error'] ?? json['message'];
    return RootModulesInventory(
      status: status is String
          ? status
          : json['ok'] == false
          ? (json['error_code'] as String? ?? 'unavailable')
          : 'ok',
      modules: modules,
      error: error is String && error.isNotEmpty ? error : null,
    );
  }
}

/// Typed wrapper over the existing `root.listModules` host bridge route.
/// Never throws: transport failures become an unavailable inventory.
Future<RootModulesInventory> listRootModules(HostBridgeClient? client) async {
  if (client == null) return const RootModulesInventory(status: 'unavailable');
  try {
    return RootModulesInventory.fromJson(await client.rootListModules());
  } catch (error) {
    return RootModulesInventory(status: 'unavailable', error: error.toString());
  }
}
