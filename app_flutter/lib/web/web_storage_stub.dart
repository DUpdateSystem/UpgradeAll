import 'web_storage.dart';

WebSessionStorage createPlatformWebSessionStorage() =>
    InMemoryWebSessionStorage();

Uri getPlatformDocumentBaseUri() => Uri.base;

/// In-memory UI preferences used in tests and non-web platforms.
class InMemoryWebUiPreferencesStorage implements WebUiPreferencesStorage {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  Map<String, Object?> readUiPreferences() => Map<String, Object?>.of(values);

  @override
  void writeUiPreference(String key, Object value) => values[key] = value;
}

WebUiPreferencesStorage createPlatformWebUiPreferencesStorage() =>
    InMemoryWebUiPreferencesStorage();

String? consumePlatformLocalhostFragmentToken() => null;
