import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/bcp47_locale.dart';
import 'package:upgradeall/data/source_remediation.dart';

void main() {
  group('BCP 47 canonicalization', () {
    test('normalizes separators, casing, legacy codes and Chinese scripts', () {
      const cases = <String, String>{
        'en': 'en',
        'EN-us': 'en-US',
        'en-GB': 'en-GB',
        'zh': 'zh',
        'zh-cn': 'zh-Hans-CN',
        'zh_CN': 'zh-Hans-CN',
        'zh-SG': 'zh-Hans-SG',
        'zh-Hans': 'zh-Hans',
        'zh-hans-cn': 'zh-Hans-CN',
        'zh-TW': 'zh-Hant-TW',
        'zh_HK': 'zh-Hant-HK',
        'zh-MO': 'zh-Hant-MO',
        'zh-Hant': 'zh-Hant',
        'pt': 'pt',
        'pt-br': 'pt-BR',
        'pt_BR': 'pt-BR',
        'in': 'id',
        'in-ID': 'id-ID',
        'sr-cyrl-rs': 'sr-Cyrl-RS',
      };
      cases.forEach((input, expected) {
        expect(canonicalizeLanguageTag(input), expected, reason: input);
      });
    });

    test('rejects malformed tags', () {
      for (final bad in <String>[
        '',
        '  ',
        'e',
        'english!',
        'en-',
        '-en',
        'en--US',
        'x-private',
        '12',
      ]) {
        expect(canonicalizeLanguageTag(bad), isNull, reason: bad);
      }
    });

    test('Locale.toLanguageTag keeps script and region', () {
      expect(localeToBcp47(const Locale('zh', 'CN')), 'zh-Hans-CN');
      expect(localeToBcp47(const Locale('zh', 'TW')), 'zh-Hant-TW');
      expect(
        localeToBcp47(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        'zh-Hant',
      );
      expect(localeToBcp47(const Locale('pt', 'BR')), 'pt-BR');
      expect(localeToBcp47(null), isNull);
    });
  });

  group('LocalizedText BCP 47 fallback', () {
    final builtin = LocalizedText.tryParse(<String, String>{
      'en-US': 'EN',
      'zh-Hans': 'HANS',
      'zh-Hant': 'HANT',
    })!;

    test('Simplified Chinese requests', () {
      for (final locale in <Locale>[
        const Locale('zh'),
        const Locale('zh', 'CN'),
        const Locale('zh', 'SG'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'CN',
        ),
      ]) {
        expect(builtin.resolve(locale), 'HANS', reason: '$locale');
      }
      expect(builtin.resolveTag('zh_CN'), 'HANS');
    });

    test('Traditional Chinese requests', () {
      for (final locale in <Locale>[
        const Locale('zh', 'TW'),
        const Locale('zh', 'HK'),
        const Locale('zh', 'MO'),
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ]) {
        expect(builtin.resolve(locale), 'HANT', reason: '$locale');
      }
      expect(builtin.resolveTag('zh_TW'), 'HANT');
      expect(builtin.resolveTag('zh-Hant-HK'), 'HANT');
    });

    test('English requests and default fallback', () {
      for (final locale in <Locale>[
        const Locale('en'),
        const Locale('en', 'US'),
        const Locale('en', 'GB'),
        const Locale('fr'),
      ]) {
        expect(builtin.resolve(locale), 'EN', reason: '$locale');
      }
      expect(builtin.resolve(null), 'EN');
    });

    test('legacy bare zh/en keys still resolve', () {
      final legacy = LocalizedText.tryParse(<String, String>{
        'en': 'EN',
        'zh': 'ZH',
      })!;
      expect(legacy.resolve(const Locale('zh', 'CN')), 'ZH');
      expect(
        legacy.resolve(const Locale('en', 'GB')),
        'ZH' == 'EN' ? '' : 'EN',
      );
      // Bare `zh` counts as Simplified: Traditional prefers English.
      expect(legacy.resolve(const Locale('zh', 'TW')), 'EN');
    });

    test('Traditional never picks Simplified while English exists', () {
      final hansEn = LocalizedText.tryParse(<String, String>{
        'en-US': 'EN',
        'zh-Hans': 'HANS',
      })!;
      expect(hansEn.resolve(const Locale('zh', 'TW')), 'EN');
      final hansOnly = LocalizedText.tryParse(<String, String>{
        'zh-Hans': 'HANS',
      })!;
      expect(hansOnly.resolve(const Locale('zh', 'TW')), 'HANS');
    });

    test('Portuguese and Indonesian', () {
      final pt = LocalizedText.tryParse(<String, String>{
        'en-US': 'EN',
        'pt-BR': 'BR',
        'pt-PT': 'PT',
      })!;
      expect(pt.resolve(const Locale('pt', 'BR')), 'BR');
      expect(pt.resolveTag('pt_BR'), 'BR');
      expect(pt.resolve(const Locale('pt', 'PT')), 'PT');
      expect(pt.resolve(const Locale('pt')), 'BR');
      final ptPlain = LocalizedText.tryParse(<String, String>{
        'en-US': 'EN',
        'pt': 'PT',
        'pt-BR': 'BR',
      })!;
      expect(ptPlain.resolve(const Locale('pt', 'PT')), 'PT');

      final id = LocalizedText.tryParse(<String, String>{
        'en-US': 'EN',
        'in': 'ID',
      })!;
      expect(id.resolve(const Locale('id')), 'ID');
      expect(id.resolveTag('in'), 'ID');
    });

    test('English default order and first-entry fallback', () {
      final enGb = LocalizedText.tryParse(<String, String>{
        'fr': 'FR',
        'en-GB': 'GB',
      })!;
      expect(enGb.resolve(const Locale('de')), 'GB');
      final noEn = LocalizedText.tryParse(<String, String>{
        'fr': 'FR',
        'de': 'DE',
      })!;
      expect(noEn.resolve(const Locale('ja')), 'DE');
      expect(noEn.resolve(const Locale('fr', 'CA')), 'FR');
    });
  });
}
