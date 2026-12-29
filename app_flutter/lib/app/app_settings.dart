import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Injected settings stay in memory unless the production shell calls restore.
class AppSettings extends ChangeNotifier {
  static const _channel = MethodChannel('net.xzos.upgradeall/appearance');
  bool _restored = false;

  ThemeMode themeMode = ThemeMode.system;
  bool useDynamicColor = true;
  Locale? localeOverride;

  Future<Map<String, Object?>?> readAppearance() =>
      _channel.invokeMapMethod<String, Object?>('read');

  Future<void> saveAppearance(String key, Object value) =>
      _channel.invokeMethod<void>('save', {key: value});

  Future<void> restore() async {
    if (_restored) return;
    final Map<String, Object?>? values;
    try {
      values = await readAppearance();
    } on MissingPluginException {
      return;
    } on PlatformException {
      return;
    }
    if (values == null || _restored) return;
    themeMode = switch (values['themeMode']) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
    useDynamicColor = values['useDynamicColor'] != false;
    localeOverride = switch (values['locale']) {
      'en' => const Locale('en'),
      'zh' => const Locale('zh'),
      _ => null,
    };
    _restored = true;
    if (hasListeners) notifyListeners();
  }

  Future<void> _save(String key, Object value) async {
    if (!_restored) return;
    try {
      await saveAppearance(key, value);
    } on MissingPluginException {
      return;
    } on PlatformException {
      // Keep the in-memory selection if Android storage is unavailable.
      return;
    }
  }

  void setThemeMode(ThemeMode mode) {
    if (themeMode == mode) return;
    themeMode = mode;
    unawaited(_save('themeMode', mode.name));
    notifyListeners();
  }

  void setUseDynamicColor(bool value) {
    if (useDynamicColor == value) return;
    useDynamicColor = value;
    unawaited(_save('useDynamicColor', value));
    notifyListeners();
  }

  void setLocaleOverride(Locale? locale) {
    if (localeOverride == locale) return;
    localeOverride = locale;
    unawaited(_save('locale', locale?.languageCode ?? 'system'));
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings settings,
    required super.child,
  }) : super(notifier: settings);

  static AppSettings of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppSettingsScope>();
    assert(scope != null, 'AppSettingsScope not found');
    return scope!.notifier!;
  }
}
