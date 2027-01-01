import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'web_storage.dart';

@JS('window')
external JSObject get _window;

String _storagePrefix() {
  final origin = Uri.base.origin;
  return 'upgradeall.webui.$origin';
}

class _BrowserWebSessionStorage implements WebSessionStorage {
  String get _tokenKey => '${_storagePrefix()}.token';
  String get _snapshotKey => '${_storagePrefix()}.snapshot';
  String get _timeoutKey => '${_storagePrefix()}.http_timeout_secs';

  JSObject? _storage(String name) {
    try {
      final obj = _window.getProperty(name.toJS);
      if (obj.isA<JSObject>()) return obj as JSObject;
    } catch (_) {}
    return null;
  }

  String? _get(String storageName, String key) {
    try {
      final s = _storage(storageName);
      if (s == null) return null;
      final value = s.callMethod<JSAny?>('getItem'.toJS, key.toJS);
      if (value != null && value.isA<JSString>()) {
        return (value as JSString).toDart;
      }
    } catch (_) {}
    return null;
  }

  void _set(String storageName, String key, String value) {
    try {
      _storage(
        storageName,
      )?.callMethod<JSAny?>('setItem'.toJS, key.toJS, value.toJS);
    } catch (_) {}
  }

  void _remove(String storageName, String key) {
    try {
      _storage(storageName)?.callMethod<JSAny?>('removeItem'.toJS, key.toJS);
    } catch (_) {}
  }

  @override
  String? readToken() => _get('sessionStorage', _tokenKey);

  @override
  void writeToken(String token) => _set('sessionStorage', _tokenKey, token);

  @override
  void clearToken() => _remove('sessionStorage', _tokenKey);

  @override
  String? readCachedSnapshotJson() => _get('localStorage', _snapshotKey);

  @override
  void writeCachedSnapshotJson(String json) =>
      _set('localStorage', _snapshotKey, json);

  @override
  void clearCachedSnapshot() => _remove('localStorage', _snapshotKey);

  @override
  int? readHttpTimeoutSeconds() {
    final raw = _get('localStorage', _timeoutKey);
    if (raw == null) return null;
    final parsed = int.tryParse(raw.trim());
    return (parsed != null && parsed >= 1) ? parsed : null;
  }

  @override
  void writeHttpTimeoutSeconds(int seconds) {
    if (seconds < 1) return;
    _set('localStorage', _timeoutKey, seconds.toString());
  }
}

WebSessionStorage createPlatformWebSessionStorage() =>
    _BrowserWebSessionStorage();

Uri getPlatformDocumentBaseUri() {
  try {
    final doc = _window.getProperty('document'.toJS);
    if (doc.isA<JSObject>()) {
      final raw = (doc as JSObject).getProperty('baseURI'.toJS);
      if (raw != null && raw.isA<JSString>()) {
        final parsed = Uri.tryParse((raw as JSString).toDart);
        if (parsed != null && parsed.hasScheme && parsed.host.isNotEmpty) {
          return parsed;
        }
      }
    }
  } catch (_) {}
  return Uri.base;
}

class _BrowserWebUiPreferencesStorage extends _BrowserWebSessionStorage
    implements WebUiPreferencesStorage {
  String get _key => '${_storagePrefix()}.ui_prefs';

  @override
  Map<String, Object?> readUiPreferences() {
    final raw = _get('localStorage', _key);
    if (raw == null) return <String, Object?>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return <String, Object?>{
          for (final entry in decoded.entries)
            if (entry.key is String) entry.key as String: entry.value,
        };
      }
    } catch (_) {}
    return <String, Object?>{};
  }

  @override
  void writeUiPreference(String key, Object value) {
    final values = readUiPreferences()..[key] = value;
    _set('localStorage', _key, jsonEncode(values));
  }
}

WebUiPreferencesStorage createPlatformWebUiPreferencesStorage() =>
    _BrowserWebUiPreferencesStorage();

String? consumePlatformLocalhostFragmentToken() {
  try {
    final host = Uri.base.host;
    if (host != '127.0.0.1' && host != 'localhost' && host != '::1') {
      return null;
    }
    final fragment = Uri.base.fragment;
    if (fragment.isEmpty) return null;
    final params = Uri.splitQueryString(fragment);
    final token = params['token']?.trim();
    if (token == null || token.isEmpty) return null;
    final history = _window.getProperty('history'.toJS);
    final location = _window.getProperty('location'.toJS);
    if (history.isA<JSObject>() && location.isA<JSObject>()) {
      final pathname =
          ((location as JSObject).getProperty('pathname'.toJS) as JSString?)
              ?.toDart ??
          '/';
      final search =
          (location.getProperty('search'.toJS) as JSString?)?.toDart ?? '';
      (history as JSObject).callMethod<JSAny?>(
        'replaceState'.toJS,
        null,
        ''.toJS,
        (pathname + search).toJS,
      );
    }
    return token;
  } catch (_) {
    return null;
  }
}
