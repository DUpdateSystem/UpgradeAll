import 'package:material_ui/material_ui.dart';

/// In-memory preferences for the MD3 shell (persist later via getter/settings).
class AppSettings extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;
  bool useDynamicColor = true;
  Locale? localeOverride;

  void setThemeMode(ThemeMode mode) {
    if (themeMode == mode) return;
    themeMode = mode;
    notifyListeners();
  }

  void setUseDynamicColor(bool value) {
    if (useDynamicColor == value) return;
    useDynamicColor = value;
    notifyListeners();
  }

  void setLocaleOverride(Locale? locale) {
    if (localeOverride == locale) return;
    localeOverride = locale;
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
