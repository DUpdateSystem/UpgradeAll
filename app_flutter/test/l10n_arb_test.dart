import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/l10n/app_locales.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

const _expectedCodes = <String>[
  'en',
  'zh',
  'zh_Hant',
  'cs',
  'de',
  'es',
  'fr',
  'id',
  'it',
  'pt',
  'pt_BR',
  'ru',
  'ta',
  'th',
  'tr',
  'uk',
];

Map<String, Object?> _readArb(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
}

List<String> _messageKeys(Map<String, Object?> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toList();

/// Argument names used by a message, including plural/select arguments.
Set<String> _placeholders(String message) => RegExp(r'\{\s*([A-Za-z_]\w*)\s*[,}]')
    .allMatches(message)
    .map((match) => match.group(1)!)
    .toSet();

/// Placeholders plus plural/select keywords and selectors.
List<String> _icuSignature(String message) {
  final signature = <String>[];
  for (final match in RegExp(
    r'\{\s*([A-Za-z_]\w*)\s*,\s*(plural|select)\s*,|(?:^|[,{])\s*(=\d+|zero|one|two|few|many|other)\s*\{|\{\s*([A-Za-z_]\w*)\s*\}',
  ).allMatches(message)) {
    if (match.group(1) != null) {
      signature.add('${match.group(1)}:${match.group(2)}');
    } else if (match.group(3) != null) {
      signature.add(match.group(3)!);
    } else {
      signature.add(match.group(4)!);
    }
  }
  signature.sort();
  return signature;
}


/// Slavic languages need CLDR plural categories that English does not use.
const _extraPluralCategories = <String, Set<String>>{
  'cs': <String>{'one', 'few', 'many'},
  'ru': <String>{'one', 'few', 'many'},
  'uk': <String>{'one', 'few', 'many'},
};

/// Same placeholders and plural/select arguments as English. Every selector
/// used by English must be kept; cs, ru and uk may add one/few/many.
bool _icuCompatible(String source, String text, String locale) {
  final a = _icuSignature(source);
  final b = _icuSignature(text);
  if (a.join('\u0000') == b.join('\u0000')) return true;
  final extra = _extraPluralCategories[locale];
  if (extra == null) return false;
  final sa = a.toSet();
  final sb = b.toSet();
  if (!sb.containsAll(sa)) return false;
  return sb.difference(sa).every(extra.contains);
}

void main() {
  final en = _readArb('en');
  final keys = _messageKeys(en);

  test('the 16 legacy UpgradeAll locales are registered', () {
    expect(
      kAppSupportedLocales.map((option) => option.code).toList(),
      _expectedCodes,
    );
    final generated = AppLocalizations.supportedLocales.toSet();
    for (final option in kAppSupportedLocales) {
      expect(
        generated.contains(option.locale),
        isTrue,
        reason: '${option.code} missing from generated supportedLocales',
      );
      expect(File('lib/l10n/app_${option.code}.arb').existsSync(), isTrue);
    }
    expect(generated.length, _expectedCodes.length);
    expect(AppLocalizations.supportedLocales.first, const Locale('en'));
  });

  for (final locale in _expectedCodes) {
    test('$locale ARB is complete and matches the English placeholders', () {
      final arb = _readArb(locale);
      expect(arb['@@locale'], locale);
      expect(_messageKeys(arb).toSet(), keys.toSet());
      for (final key in keys) {
        final source = en[key]! as String;
        final value = arb[key];
        expect(value, isA<String>(), reason: '$locale.$key');
        final text = value! as String;
        if (source.trim().isNotEmpty) {
          expect(text.trim(), isNotEmpty, reason: '$locale.$key is empty');
        }
        expect(
          _placeholders(text),
          _placeholders(source),
          reason: '$locale.$key placeholders differ from English',
        );
        if (locale != 'zh') {
          expect(
            _icuCompatible(source, text, locale),
            isTrue,
            reason: '$locale.$key ICU plural/select structure differs',
          );
        }
        if (source.contains('UpgradeAll')) {
          expect(
            text.contains('UpgradeAll'),
            isTrue,
            reason: '$locale.$key lost the product name',
          );
        }
      }
    });

    testWidgets('$locale loads through AppLocalizations.delegate', (
      tester,
    ) async {
      final option = kAppSupportedLocales.firstWhere(
        (option) => option.code == locale,
      );
      expect(AppLocalizations.delegate.isSupported(option.locale), isTrue);
      final l10n = await AppLocalizations.delegate.load(option.locale);
      expect(l10n.localeName, locale);
      expect(l10n.appTitle, 'UpgradeAll');
      expect(l10n.settings, isNotEmpty);
      expect(l10n.updatesAvailable(0), isNotEmpty);
      expect(l10n.updatesAvailable(1), isNotEmpty);
      expect(l10n.updatesAvailable(5), contains('5'));
    });
  }

  test('device locales resolve to the matching supported language', () {
    Locale resolve(Locale locale) =>
        resolveAppLocale(<Locale>[locale], AppLocalizations.supportedLocales);
    const hant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');
    expect(resolve(const Locale('zh', 'TW')), hant);
    expect(resolve(const Locale('zh', 'HK')), hant);
    expect(resolve(const Locale('zh', 'MO')), hant);
    expect(resolve(hant), hant);
    expect(resolve(const Locale('zh', 'CN')), const Locale('zh'));
    expect(resolve(const Locale('zh')), const Locale('zh'));
    expect(
      resolve(Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'TW')),
      const Locale('zh'),
    );
    expect(resolve(const Locale('pt', 'BR')), const Locale('pt', 'BR'));
    expect(resolve(const Locale('pt', 'PT')), const Locale('pt'));
    expect(resolve(const Locale('pt')), const Locale('pt'));
    expect(resolve(const Locale('in')), const Locale('id'));
    expect(resolve(const Locale('in', 'ID')), const Locale('id'));
    expect(resolve(const Locale('de', 'AT')), const Locale('de'));
    expect(resolve(const Locale('ja')), const Locale('en'));
    expect(
      resolveAppLocale(
        const <Locale>[Locale('ja'), Locale('fr', 'CA')],
        AppLocalizations.supportedLocales,
      ),
      const Locale('fr'),
    );
  });

  test('stored and legacy locale codes round-trip', () {
    for (final option in kAppSupportedLocales) {
      expect(encodeLocalePreference(option.locale), option.code);
      expect(parseLocalePreference(option.code), option.locale);
      expect(isSupportedLocalePreferenceCode(option.code), isTrue);
    }
    expect(parseLocalePreference('system'), isNull);
    expect(parseLocalePreference('xx'), isNull);
    expect(parseLocalePreference('zh-TW'), kAppSupportedLocales[2].locale);
    expect(parseLocalePreference('zh_CN'), const Locale('zh'));
    expect(parseLocalePreference('pt-BR'), const Locale('pt', 'BR'));
    expect(parseLocalePreference('in'), const Locale('id'));
    expect(parseLocalePreference('de-DE'), const Locale('de'));
    expect(encodeLocalePreference(null), 'system');
    expect(isSupportedLocalePreferenceCode('fr'), isTrue);
    expect(isSupportedLocalePreferenceCode('xx'), isFalse);
  });
}
