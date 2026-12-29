import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

void main() {
  test('device count uses the English singular for one device', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.deviceCount(1), '1 device');
    expect(en.deviceCount(2), '2 devices');
    expect(en.deviceCount(0), '0 devices');
  });

  test('backup title is localized', () {
    expect(
      lookupAppLocalizations(const Locale('en')).backupTitle,
      'Backup & restore',
    );
    expect(lookupAppLocalizations(const Locale('zh')).backupTitle, '备份与恢复');
  });

  test('zh strings are translated', () {
    final zh =
        jsonDecode(File('lib/l10n/app_zh.arb').readAsStringSync())
            as Map<String, Object?>;
    final han = RegExp(r'[\u4e00-\u9fff]');
    for (final key in <String>[
      'installerShizukuName',
      'installerRootName',
      'backupTitle',
    ]) {
      expect(han.hasMatch(zh[key]! as String), isTrue, reason: key);
    }
  });
}
