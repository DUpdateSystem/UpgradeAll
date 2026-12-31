import 'package:flutter/widgets.dart';

/// A UI language offered by UpgradeAll, with the name shown in Settings.
class AppLocaleOption {
  const AppLocaleOption({
    required this.code,
    required this.locale,
    required this.nativeLabel,
  });

  /// Canonical persisted code. Matches the ARB file suffix and the Weblate
  /// file name (`zh` is Simplified Chinese, `zh_Hant` Traditional Chinese).
  final String code;

  /// Locale as listed in the generated `AppLocalizations.supportedLocales`.
  final Locale locale;

  /// Language name in its own language.
  final String nativeLabel;
}

/// Every UI language, in the order Settings lists them: English and Chinese
/// first (as before), then the other legacy UpgradeAll languages by English
/// name.
const List<AppLocaleOption> kAppSupportedLocales = <AppLocaleOption>[
  AppLocaleOption(code: 'en', locale: Locale('en'), nativeLabel: 'English'),
  AppLocaleOption(code: 'zh', locale: Locale('zh'), nativeLabel: '简体中文'),
  AppLocaleOption(
    code: 'zh_Hant',
    locale: Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
    nativeLabel: '繁體中文',
  ),
  AppLocaleOption(code: 'cs', locale: Locale('cs'), nativeLabel: 'Čeština'),
  AppLocaleOption(code: 'de', locale: Locale('de'), nativeLabel: 'Deutsch'),
  AppLocaleOption(code: 'es', locale: Locale('es'), nativeLabel: 'Español'),
  AppLocaleOption(code: 'fr', locale: Locale('fr'), nativeLabel: 'Français'),
  AppLocaleOption(
    code: 'id',
    locale: Locale('id'),
    nativeLabel: 'Bahasa Indonesia',
  ),
  AppLocaleOption(code: 'it', locale: Locale('it'), nativeLabel: 'Italiano'),
  AppLocaleOption(code: 'pt', locale: Locale('pt'), nativeLabel: 'Português'),
  AppLocaleOption(
    code: 'pt_BR',
    locale: Locale('pt', 'BR'),
    nativeLabel: 'Português (Brasil)',
  ),
  AppLocaleOption(code: 'ru', locale: Locale('ru'), nativeLabel: 'Русский'),
  AppLocaleOption(code: 'ta', locale: Locale('ta'), nativeLabel: 'தமிழ்'),
  AppLocaleOption(code: 'th', locale: Locale('th'), nativeLabel: 'ไทย'),
  AppLocaleOption(code: 'tr', locale: Locale('tr'), nativeLabel: 'Türkçe'),
  AppLocaleOption(code: 'uk', locale: Locale('uk'), nativeLabel: 'Українська'),
];

const Locale kFallbackLocale = Locale('en');

const Set<String> _traditionalChineseRegions = <String>{'tw', 'hk', 'mo'};

/// Maps any locale (device locale, legacy preference, backup value) to the
/// supported UI locale for its language, or null when unsupported.
///
/// - Chinese is Traditional for script `Hant` or regions TW, HK and MO
///   (unless the script is explicitly `Hans`), otherwise Simplified.
/// - Portuguese is Brazilian for region BR, otherwise `pt`.
/// - The legacy Indonesian code `in` maps to `id`.
Locale? matchAppLocale(Locale locale) {
  var language = locale.languageCode.toLowerCase();
  if (language == 'in') language = 'id';
  final script = locale.scriptCode?.toLowerCase();
  final region = locale.countryCode?.toLowerCase();
  if (language == 'zh') {
    final traditional =
        script == 'hant' ||
        (script != 'hans' &&
            region != null &&
            _traditionalChineseRegions.contains(region));
    return traditional
        ? const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')
        : const Locale('zh');
  }
  if (language == 'pt') {
    return region == 'br' ? const Locale('pt', 'BR') : const Locale('pt');
  }
  for (final option in kAppSupportedLocales) {
    if (option.locale.languageCode == language) return option.locale;
  }
  return null;
}

/// Parses a persisted locale code (`system`, `zh_Hant`, `pt-BR`, legacy
/// `zh-TW`, `in`, ...) into a supported locale. Returns null for `system`,
/// empty and unsupported values, which means "follow the system".
Locale? parseLocalePreference(Object? raw) {
  if (raw is! String) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.toLowerCase() == 'system') return null;
  final parts = trimmed
      .replaceAll('-', '_')
      .split('_')
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return null;
  String? script;
  String? region;
  for (final part in parts.skip(1)) {
    if (part.length == 4 && script == null) {
      script = part[0].toUpperCase() + part.substring(1).toLowerCase();
    } else if ((part.length == 2 || part.length == 3) && region == null) {
      region = part.toUpperCase();
    }
  }
  return matchAppLocale(
    Locale.fromSubtags(
      languageCode: parts.first.toLowerCase(),
      scriptCode: script,
      countryCode: region,
    ),
  );
}

/// Canonical persisted code for a locale override; `system` for null.
String encodeLocalePreference(Locale? locale) {
  if (locale == null) return 'system';
  final matched = matchAppLocale(locale) ?? locale;
  for (final option in kAppSupportedLocales) {
    if (option.locale == matched) return option.code;
  }
  return 'system';
}

/// Whether [code] is a canonical persisted locale value.
bool isSupportedLocalePreferenceCode(String code) =>
    code == 'system' ||
    kAppSupportedLocales.any((option) => option.code == code);

/// Native language name for a supported locale.
String nativeLocaleLabel(Locale locale) {
  final matched = matchAppLocale(locale) ?? locale;
  for (final option in kAppSupportedLocales) {
    if (option.locale == matched) return option.nativeLabel;
  }
  return locale.toLanguageTag();
}

/// Resolves the device locales to a supported UI locale.
///
/// Unlike Flutter's default algorithm, a `zh_TW` device gets Traditional
/// Chinese instead of the first `zh` entry (Simplified), and a `pt_PT`
/// device gets `pt`. Unsupported languages fall back to English.
Locale resolveAppLocale(
  List<Locale>? preferredLocales,
  Iterable<Locale> supportedLocales,
) {
  for (final locale in preferredLocales ?? const <Locale>[]) {
    final matched = matchAppLocale(locale);
    if (matched != null) return matched;
  }
  return kFallbackLocale;
}
