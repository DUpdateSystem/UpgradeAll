import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_locales.dart';

/// Injected settings stay in memory unless the production shell calls restore.
/// Prefix of appearance keys holding Discover list orders.
const String kDiscoverOrderPrefix = 'discoverOrder.';

/// Discover lists whose order the user can change.
const List<String> kDiscoverOrderLists = <String>[
  'groups',
  'appStores',
  'codeHosting',
];

class AppSettings extends ChangeNotifier {
  static const _channel = MethodChannel('net.xzos.upgradeall/appearance');
  bool _restored = false;

  ThemeMode themeMode = ThemeMode.system;
  bool useDynamicColor = true;
  Locale? localeOverride;

  /// User-dragged side navigation width; null follows the window size class.
  /// Values below the collapse threshold mean the icon-only rail.
  double? sidebarWidth;

  /// User-dragged Library list pane width; null uses the default.
  double? libraryListWidth;

  /// Linux AppImage: the user chose "Don't ask again" on the install prompt.
  bool appImageInstallPromptDismissed = false;

  /// Windows: the user chose "Don't ask again" on the install prompt.
  bool windowsInstallPromptDismissed = false;

  /// Saved Discover orders, keyed by list id (`groups`, `appStores`,
  /// `codeHosting`). Stored as comma-separated ids.
  final Map<String, List<String>> discoverOrders = <String, List<String>>{};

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
    localeOverride = parseLocalePreference(values['locale']);
    sidebarWidth = _paneWidth(values['sidebarWidth']);
    libraryListWidth = _paneWidth(values['libraryListWidth']);
    appImageInstallPromptDismissed =
        values['appImageInstallPromptDismissed'] == true;
    windowsInstallPromptDismissed =
        values['windowsInstallPromptDismissed'] == true;
    discoverOrders.clear();
    for (final list in kDiscoverOrderLists) {
      final raw = values['$kDiscoverOrderPrefix$list'];
      if (raw is String && raw.trim().isNotEmpty) {
        discoverOrders[list] = raw
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    }
    _restored = true;
    if (hasListeners) notifyListeners();
  }

  /// Stored pane widths; 0 (or anything invalid) means "default".
  static double? _paneWidth(Object? value) {
    final parsed = switch (value) {
      num n => n.toDouble(),
      String s => double.tryParse(s),
      _ => null,
    };
    if (parsed == null || !parsed.isFinite || parsed <= 0) return null;
    return parsed;
  }

  /// Saved order of one Discover list, or null if the user never reordered it.
  List<String>? discoverOrder(String list) => discoverOrders[list];

  /// Remembers the user's order for one Discover list.
  void setDiscoverOrder(String list, List<String> order) {
    discoverOrders[list] = List<String>.of(order);
    unawaited(_save('$kDiscoverOrderPrefix$list', order.join(',')));
    notifyListeners();
  }

  /// Remembers the side navigation width (null restores the default).
  /// Call on drag end / reset, not on every drag pixel.
  void setSidebarWidth(double? width) {
    if (sidebarWidth == width) return;
    sidebarWidth = width;
    unawaited(_save('sidebarWidth', width ?? 0));
    notifyListeners();
  }

  /// Remembers the Library list pane width (null restores the default).
  void setLibraryListWidth(double? width) {
    if (libraryListWidth == width) return;
    libraryListWidth = width;
    unawaited(_save('libraryListWidth', width ?? 0));
    notifyListeners();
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

  /// Remembers that the AppImage install prompt should not be shown again.
  void dismissAppImageInstallPrompt() {
    if (appImageInstallPromptDismissed) return;
    appImageInstallPromptDismissed = true;
    unawaited(_save('appImageInstallPromptDismissed', true));
    notifyListeners();
  }

  void dismissWindowsInstallPrompt() {
    if (windowsInstallPromptDismissed) return;
    windowsInstallPromptDismissed = true;
    unawaited(_save('windowsInstallPromptDismissed', true));
    notifyListeners();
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
    unawaited(_save('locale', encodeLocalePreference(locale)));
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
