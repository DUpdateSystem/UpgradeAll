import 'dart:convert';
import 'dart:io';

import 'backup_bundle.dart';
import 'data_host_client.dart';

/// Returns [MethodChannelDataHostClient] on Android, and [DesktopDataHostClient]
/// on Linux / macOS / Windows so WebDAV backup & restore work natively on
/// desktop without requiring Android's MethodChannel host bridge.
DataHostClient createPlatformDataHostClient() {
  if (Platform.isAndroid) {
    return const MethodChannelDataHostClient();
  }
  return DesktopDataHostClient();
}

/// Pure-Dart desktop implementation of [DataHostClient] supporting WebDAV
/// (PROPFIND, PUT, GET, HTTP Basic auth) on Linux, macOS, and Windows.
///
/// Non-secret settings (`url`, `path`, `filename`, `username`) are persisted
/// under `$XDG_CONFIG_HOME/upgradeall/webdav.json` (or
/// `$HOME/.config/upgradeall/webdav.json`). The WebDAV password is kept in
/// memory for the session and is never written into backup bundles.
class DesktopDataHostClient implements DataHostClient {
  DesktopDataHostClient({
    Directory? configDir,
    HttpClient Function()? httpClientFactory,
  }) : _configDirOverride = configDir,
       _httpClientFactory = httpClientFactory ?? HttpClient.new;

  final Directory? _configDirOverride;
  final HttpClient Function() _httpClientFactory;

  static String? _sessionPassword;

  Directory _configDir() {
    if (_configDirOverride != null) return _configDirOverride;
    final xdg = Platform.environment['XDG_CONFIG_HOME'];
    if (xdg != null && xdg.trim().isNotEmpty) {
      return Directory('${xdg.trim()}/upgradeall');
    }
    final home = Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
    if (home != null && home.trim().isNotEmpty) {
      if (Platform.isMacOS) {
        return Directory(
          '${home.trim()}/Library/Application Support/net.xzos.upgradeall',
        );
      }
      return Directory('${home.trim()}/.config/upgradeall');
    }
    return Directory('${Directory.systemTemp.path}/upgradeall-config');
  }

  File get _webdavConfigFile => File('${_configDir().path}/webdav.json');

  File get _remoteDevicesFile => File('${_configDir().path}/remote_devices.json');

  @override
  Future<Map<String, Object?>> exportBackupDocument({
    required String content,
    required String suggestedName,
  }) async => const <String, Object?>{
    'ok': false,
    'status': 'unavailable',
    'available': false,
  };

  @override
  Future<Map<String, Object?>> importBackupDocument() async =>
      const <String, Object?>{
        'ok': false,
        'status': 'unavailable',
        'available': false,
      };

  @override
  Future<WebDavSettings> webdavConfig() async {
    try {
      final file = _webdavConfigFile;
      if (!await file.exists()) {
        return WebDavSettings(
          hasPassword: _sessionPassword != null && _sessionPassword!.isNotEmpty,
          available: true,
        );
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return WebDavSettings(
          hasPassword: _sessionPassword != null && _sessionPassword!.isNotEmpty,
          available: true,
        );
      }
      final map = decoded.cast<String, Object?>();
      map['has_password'] =
          _sessionPassword != null && _sessionPassword!.isNotEmpty;
      map['available'] = true;
      map['ok'] = true;
      return WebDavSettings.fromJson(map);
    } catch (error) {
      return WebDavSettings(
        available: true,
        ok: false,
        errorMessage: error.toString(),
      );
    }
  }

  @override
  Future<WebDavSettings> setWebdavConfig({
    required String url,
    required String path,
    required String filename,
    required String username,
    String? password,
  }) async {
    final trimmedUrl = url.trim();
    if (trimmedUrl.isNotEmpty) {
      final parsed = Uri.tryParse(trimmedUrl);
      if (parsed == null ||
          (parsed.scheme != 'http' && parsed.scheme != 'https') ||
          parsed.host.isEmpty) {
        return const WebDavSettings(
          available: true,
          ok: false,
          errorMessage: 'WebDAV URL must start with http:// or https://',
        );
      }
    }
    if (password != null) {
      _sessionPassword = password.isEmpty ? null : password;
    }
    final cleanFilename = filename.trim().isEmpty
        ? WebDavSettings.defaultFilename
        : filename.trim();
    final data = <String, Object?>{
      'url': trimmedUrl,
      'path': path.trim(),
      'filename': cleanFilename,
      'username': username.trim(),
    };
    try {
      final dir = _configDir();
      await dir.create(recursive: true);
      await _webdavConfigFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(data),
      );
      return WebDavSettings(
        url: trimmedUrl,
        path: path.trim(),
        filename: cleanFilename,
        username: username.trim(),
        hasPassword: _sessionPassword != null && _sessionPassword!.isNotEmpty,
        available: true,
        ok: true,
      );
    } catch (error) {
      return WebDavSettings(
        available: true,
        ok: false,
        errorMessage: error.toString(),
      );
    }
  }

  Uri _buildUri(WebDavSettings cfg, {String? filename}) {
    final base = Uri.parse(cfg.url.trim());
    final segments = <String>[
      ...base.pathSegments.where((s) => s.isNotEmpty),
      for (final seg in cfg.path.split('/'))
        if (seg.trim().isNotEmpty) seg.trim(),
      if (filename != null && filename.trim().isNotEmpty) filename.trim(),
    ];
    final trailingSlash = filename == null ? '/' : '';
    final joined = segments.isEmpty ? '/' : '/${segments.join('/')}$trailingSlash';
    return base.replace(path: joined);
  }

  void _applyAuth(HttpClientRequest request, WebDavSettings cfg) {
    final user = cfg.username.trim();
    final pass = _sessionPassword ?? '';
    if (user.isNotEmpty || pass.isNotEmpty) {
      final encoded = base64Encode(utf8.encode('$user:$pass'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Basic $encoded');
    }
  }

  static List<String> parsePropfindFilenames(String xml) {
    final out = <String>[];
    final hrefPattern = RegExp(
      r'<(?:[A-Za-z0-9_-]+:)?href[^>]*>([^<]+)</(?:[A-Za-z0-9_-]+:)?href>',
      caseSensitive: false,
    );
    for (final match in hrefPattern.allMatches(xml)) {
      final raw = match.group(1)?.trim() ?? '';
      if (raw.isEmpty || raw.endsWith('/')) continue;
      final decoded = Uri.decodeComponent(raw);
      final slash = decoded.lastIndexOf('/');
      final name = slash >= 0 ? decoded.substring(slash + 1) : decoded;
      if (name.endsWith('.json') && !out.contains(name)) {
        out.add(name);
      }
    }
    out.sort();
    return out;
  }

  @override
  Future<Map<String, Object?>> webdavTest() => webdavList();

  @override
  Future<Map<String, Object?>> webdavList() async {
    final cfg = await webdavConfig();
    if (!cfg.configured) {
      return const <String, Object?>{
        'ok': false,
        'message': 'WebDAV URL is not configured.',
      };
    }
    final client = _httpClientFactory();
    try {
      client.connectionTimeout = const Duration(seconds: 15);
      final uri = _buildUri(cfg);
      final request = await client.openUrl('PROPFIND', uri);
      _applyAuth(request, cfg);
      request.headers.set('Depth', '1');
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/xml; charset=utf-8');
      request.write(
        '<?xml version="1.0" encoding="utf-8"?>'
        '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/></d:prop></d:propfind>',
      );
      final response = await request.close();
      final body = await utf8.decodeStream(response);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final files = parsePropfindFilenames(body);
        return <String, Object?>{
          'ok': true,
          'status': response.statusCode,
          'files': files,
        };
      }
      return <String, Object?>{
        'ok': false,
        'status': response.statusCode,
        'message': 'WebDAV returned HTTP ${response.statusCode}.',
      };
    } catch (error) {
      return <String, Object?>{'ok': false, 'message': error.toString()};
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<Map<String, Object?>> webdavUpload({
    required String content,
    String? filename,
  }) async {
    final cfg = await webdavConfig();
    if (!cfg.configured) {
      return const <String, Object?>{
        'ok': false,
        'message': 'WebDAV URL is not configured.',
      };
    }
    final bytes = utf8.encode(content);
    if (bytes.length > kMaxBackupBytes) {
      return const <String, Object?>{
        'ok': false,
        'message': 'Backup exceeds size limit.',
      };
    }
    final targetName = (filename == null || filename.trim().isEmpty)
        ? cfg.filename
        : filename.trim();
    final client = _httpClientFactory();
    try {
      client.connectionTimeout = const Duration(seconds: 20);
      final uri = _buildUri(cfg, filename: targetName);
      final request = await client.putUrl(uri);
      _applyAuth(request, cfg);
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'application/json; charset=utf-8',
      );
      request.add(bytes);
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return <String, Object?>{
          'ok': true,
          'status': response.statusCode,
          'filename': targetName,
        };
      }
      return <String, Object?>{
        'ok': false,
        'status': response.statusCode,
        'message': 'WebDAV upload returned HTTP ${response.statusCode}.',
      };
    } catch (error) {
      return <String, Object?>{'ok': false, 'message': error.toString()};
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<Map<String, Object?>> webdavDownload({String? filename}) async {
    final cfg = await webdavConfig();
    if (!cfg.configured) {
      return const <String, Object?>{
        'ok': false,
        'message': 'WebDAV URL is not configured.',
      };
    }
    final targetName = (filename == null || filename.trim().isEmpty)
        ? cfg.filename
        : filename.trim();
    final client = _httpClientFactory();
    try {
      client.connectionTimeout = const Duration(seconds: 20);
      final uri = _buildUri(cfg, filename: targetName);
      final request = await client.getUrl(uri);
      _applyAuth(request, cfg);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.drain<void>();
        return <String, Object?>{
          'ok': false,
          'status': response.statusCode,
          'message': 'WebDAV download returned HTTP ${response.statusCode}.',
        };
      }
      final chunks = <int>[];
      await for (final chunk in response) {
        chunks.addAll(chunk);
        if (chunks.length > kMaxBackupBytes) {
          return const <String, Object?>{
            'ok': false,
            'message': 'Remote backup file exceeds size limit.',
          };
        }
      }
      return <String, Object?>{
        'ok': true,
        'status': response.statusCode,
        'filename': targetName,
        'content': utf8.decode(chunks),
      };
    } catch (error) {
      return <String, Object?>{'ok': false, 'message': error.toString()};
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<List<RemoteDeviceRecord>?> remoteDevices() async {
    try {
      final file = _remoteDevicesFile;
      if (!await file.exists()) return const <RemoteDeviceRecord>[];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return const <RemoteDeviceRecord>[];
      return <RemoteDeviceRecord>[
        for (final item in decoded)
          if (item is Map)
            RemoteDeviceRecord.fromJson(item.cast<String, Object?>()),
      ];
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> saveRemoteDevices(List<RemoteDeviceRecord> devices) async {
    try {
      final dir = _configDir();
      await dir.create(recursive: true);
      await _remoteDevicesFile.writeAsString(
        jsonEncode(<Object?>[for (final d in devices) d.toJson()]),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  final Map<String, String> _secrets = <String, String>{};

  @override
  Future<void> putSecret(String ref, String value) async {
    _secrets[ref] = value;
  }

  @override
  Future<void> deleteSecret(String ref) async {
    _secrets.remove(ref);
  }

  @override
  Future<bool> hasSecret(String ref) async => _secrets.containsKey(ref);
}
