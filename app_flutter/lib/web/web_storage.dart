import 'web_storage_stub.dart'
    if (dart.library.js_interop) 'web_storage_web.dart';

/// Persistence contract for the Web UI session.
///
/// Security rules:
/// - Auth tokens stay in `sessionStorage` (per-tab, never `localStorage`).
/// - Only non-secret package summaries are cached in `localStorage`, and they
///   are cleared on sign-out.
abstract interface class WebSessionStorage {
  String? readToken();
  void writeToken(String token);
  void clearToken();

  String? readCachedSnapshotJson();
  void writeCachedSnapshotJson(String json);
  void clearCachedSnapshot();

  int? readHttpTimeoutSeconds();
  void writeHttpTimeoutSeconds(int seconds);
}

WebSessionStorage createDefaultWebSessionStorage() =>
    createPlatformWebSessionStorage();

/// Pure-Dart storage used in tests and non-web platforms.
class InMemoryWebSessionStorage implements WebSessionStorage {
  String? _token;
  String? _snapshotJson;
  int? _httpTimeoutSeconds;

  @override
  String? readToken() => _token;

  @override
  void writeToken(String token) => _token = token;

  @override
  void clearToken() => _token = null;

  @override
  String? readCachedSnapshotJson() => _snapshotJson;

  @override
  void writeCachedSnapshotJson(String json) => _snapshotJson = json;

  @override
  void clearCachedSnapshot() => _snapshotJson = null;

  @override
  int? readHttpTimeoutSeconds() => _httpTimeoutSeconds;

  @override
  void writeHttpTimeoutSeconds(int seconds) => _httpTimeoutSeconds = seconds;
}

/// Returns the document base URI (`document.baseURI` on web, respecting
/// `<base href="...">` for subpath hosting; `Uri.base` on non-web).
Uri documentBaseUri() => getPlatformDocumentBaseUri();

/// Non-secret UI preferences (appearance, dragged pane widths) for the Web UI,
/// kept in `localStorage` as one JSON object.
abstract interface class WebUiPreferencesStorage {
  Map<String, Object?> readUiPreferences();
  void writeUiPreference(String key, Object value);
}

WebUiPreferencesStorage createDefaultWebUiPreferencesStorage() =>
    createPlatformWebUiPreferencesStorage();

/// Consumes an optional `#token=...` URL fragment when served from localhost
/// (used by the local macOS launcher) and strips it from browser history.
String? consumeLocalhostFragmentToken() =>
    consumePlatformLocalhostFragmentToken();
