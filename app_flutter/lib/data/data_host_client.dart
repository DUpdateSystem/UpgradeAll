/// Dart side of the Android host routes for Settings → Data (backup & restore,
/// WebDAV) and persisted remote getter devices.
///
/// Uses the same `net.xzos.upgradeall/host_bridge` MethodChannel as
/// [HostBridgeClient]. Kept as a separate client so existing host fakes do not
/// need new methods. WebDAV passwords and remote device tokens are written to
/// the Keystore-backed host secret store and are never read back into Dart.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Non-sensitive WebDAV settings persisted by the Android host.
class WebDavSettings {
  const WebDavSettings({
    this.url = '',
    this.path = '',
    this.filename = defaultFilename,
    this.username = '',
    this.hasPassword = false,
    this.available = true,
    this.ok = true,
    this.errorMessage,
  });

  static const String defaultFilename = 'upgradeall-backup.json';

  final String url;
  final String path;
  final String filename;
  final String username;
  final bool hasPassword;

  /// False when the host bridge is not available (non-Android).
  final bool available;

  /// False when the host rejected or failed to save/load WebDAV settings.
  final bool ok;

  final String? errorMessage;

  bool get configured => url.trim().isNotEmpty;

  factory WebDavSettings.fromJson(Map<String, Object?> json) {
    String str(Object? v, [String fallback = '']) => v is String ? v : fallback;
    final filename = str(json['filename'], defaultFilename);
    final ok = json['ok'] != false;
    final msg = json['message'];
    return WebDavSettings(
      url: str(json['url']),
      path: str(json['path']),
      filename: filename.isEmpty ? defaultFilename : filename,
      username: str(json['username']),
      hasPassword: json['has_password'] == true,
      available: json['available'] != false,
      ok: ok,
      errorMessage: !ok && msg is String && msg.isNotEmpty ? msg : null,
    );
  }
}

/// A persisted remote getter endpoint (no token; tokens live in Keystore).
class RemoteDeviceRecord {
  const RemoteDeviceRecord({
    required this.id,
    required this.name,
    required this.endpoint,
    this.hasToken = false,
  });

  final String id;
  final String name;
  final String endpoint;
  final bool hasToken;

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'endpoint': endpoint,
  };

  /// Reject the entire migration on a malformed row. Old tokens never establish trust.
  static List<RemoteDeviceRecord> parseLegacy(String text) {
    const invalid = FormatException('Could not read legacy devices');
    final records = jsonDecode(text);
    if (records is! List) throw invalid;
    return records.map((item) {
      if (item case {
        'id': final String id,
        'name': final String name,
        'endpoint': final String endpoint,
      } when id.isNotEmpty) {
        return RemoteDeviceRecord(id: id, name: name, endpoint: endpoint);
      }
      throw invalid;
    }).toList();
  }
}

abstract interface class DataHostClient {
  /// Saves [content] through ACTION_CREATE_DOCUMENT. Returns `status`
  /// (`success`, `cancelled`, `failure`, `unavailable`).
  Future<Map<String, Object?>> exportBackupDocument({
    required String content,
    required String suggestedName,
  });

  /// Lets the user pick a backup document. Returns `status` and, on success,
  /// `content`.
  Future<Map<String, Object?>> importBackupDocument();

  Future<WebDavSettings> webdavConfig();

  /// Saves settings. [password]: null keeps the stored password, empty clears
  /// it, otherwise replaces it (stored in Keystore).
  Future<WebDavSettings> setWebdavConfig({
    required String url,
    required String path,
    required String filename,
    required String username,
    String? password,
  });

  /// PROPFIND on the configured folder. `ok`, `status`, `message`, `files`.
  Future<Map<String, Object?>> webdavTest();

  Future<Map<String, Object?>> webdavUpload({
    required String content,
    String? filename,
  });

  /// Downloads a backup. `ok`, and `content` on success.
  Future<Map<String, Object?>> webdavDownload({String? filename});

  /// Lists backup files in the configured folder.
  Future<Map<String, Object?>> webdavList();

  /// Persisted remote devices, or null when the host cannot persist them.
  Future<List<RemoteDeviceRecord>?> remoteDevices();

  Future<bool> saveRemoteDevices(List<RemoteDeviceRecord> devices);

  Future<void> putSecret(String ref, String value);

  Future<void> deleteSecret(String ref);

  Future<bool> hasSecret(String ref);
}

class MethodChannelDataHostClient implements DataHostClient {
  const MethodChannelDataHostClient({
    this._channel = const MethodChannel('net.xzos.upgradeall/host_bridge'),
  });

  final MethodChannel _channel;

  static const Map<String, Object?> _unavailable = <String, Object?>{
    'ok': false,
    'status': 'unavailable',
    'available': false,
    'error_code': 'unavailable',
    'message': 'This feature needs the Android host bridge.',
  };

  Future<Map<String, Object?>> _invokeJson(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    try {
      final raw = await _channel.invokeMethod<String>(method, args);
      if (raw == null || raw.isEmpty) return _unavailable;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
      if (decoded is Map) return decoded.cast<String, Object?>();
      return _unavailable;
    } on MissingPluginException {
      return _unavailable;
    } on PlatformException catch (error) {
      return <String, Object?>{
        'ok': false,
        'status': 'failure',
        'error_code': error.code,
        'message': error.message ?? 'Host bridge call failed.',
      };
    }
  }

  @override
  Future<Map<String, Object?>> exportBackupDocument({
    required String content,
    required String suggestedName,
  }) => _invokeJson('backup.exportDocument', <String, Object?>{
    'content': content,
    'suggested_name': suggestedName,
  });

  @override
  Future<Map<String, Object?>> importBackupDocument() =>
      _invokeJson('backup.importDocument');

  @override
  Future<WebDavSettings> webdavConfig() async =>
      WebDavSettings.fromJson(await _invokeJson('webdav.config'));

  @override
  Future<WebDavSettings> setWebdavConfig({
    required String url,
    required String path,
    required String filename,
    required String username,
    String? password,
  }) async => WebDavSettings.fromJson(
    await _invokeJson('webdav.setConfig', <String, Object?>{
      'url': url,
      'path': path,
      'filename': filename,
      'username': username,
      'password': ?password,
    }),
  );

  @override
  Future<Map<String, Object?>> webdavTest() => _invokeJson('webdav.test');

  @override
  Future<Map<String, Object?>> webdavUpload({
    required String content,
    String? filename,
  }) => _invokeJson('webdav.upload', <String, Object?>{
    'content': content,
    'filename': ?filename,
  });

  @override
  Future<Map<String, Object?>> webdavDownload({String? filename}) =>
      _invokeJson('webdav.download', <String, Object?>{'filename': ?filename});

  @override
  Future<Map<String, Object?>> webdavList() => _invokeJson('webdav.list');

  @override
  Future<List<RemoteDeviceRecord>?> remoteDevices() async {
    final json = await _invokeJson('devices.remote.list', {'migration': true});
    if (json['available'] == false) return null;
    const invalid = FormatException('Could not read legacy devices');
    final raw = json['devices_json'];
    if (json['ok'] != true || raw is! String) throw invalid;
    return RemoteDeviceRecord.parseLegacy(raw);
  }

  @override
  Future<bool> saveRemoteDevices(List<RemoteDeviceRecord> devices) async {
    final json = await _invokeJson('devices.remote.save', <String, Object?>{
      'devices': jsonEncode(<Object?>[for (final d in devices) d.toJson()]),
    });
    return json['ok'] == true;
  }

  @override
  Future<void> putSecret(String ref, String value) async {
    try {
      await _channel.invokeMethod<bool>('secrets.put', <String, Object?>{
        'ref': ref,
        'value': value,
      });
    } on MissingPluginException {
      // Non-Android: nothing persisted.
    } on PlatformException {
      // Invalid ref or store failure; callers check hasSecret afterwards.
    }
  }

  @override
  Future<void> deleteSecret(String ref) async {
    try {
      await _channel.invokeMethod<bool>('secrets.delete', <String, Object?>{
        'ref': ref,
      });
    } on MissingPluginException {
      // Non-Android.
    } on PlatformException {
      // Ignore.
    }
  }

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
}
