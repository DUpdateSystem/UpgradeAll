import 'dart:async';

import '../app/app_settings.dart';
import 'web_storage.dart';

/// Browser appearance and layout preferences, persisted in `localStorage`.
class WebAppSettings extends AppSettings {
  WebAppSettings({WebUiPreferencesStorage? storage})
    : _storage = storage ?? createDefaultWebUiPreferencesStorage();

  final WebUiPreferencesStorage _storage;

  @override
  Future<Map<String, Object?>?> readAppearance() async =>
      _storage.readUiPreferences();

  @override
  Future<void> saveAppearance(String key, Object value) async {
    _storage.writeUiPreference(key, value);
  }
}
