import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/features/autogen/installed_autogen_scan_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

void main() {
  test('autogen preview summary uses plain localized wording', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final zh = lookupAppLocalizations(const Locale('zh'));
    expect(en.autogenPreviewSummary(0, 1), 'No new apps to add · 1 not added');
    expect(en.autogenPreviewSummary(1, 0), '1 app to add');
    expect(en.autogenPreviewSummary(0, 0), 'No new apps to add');
    expect(en.autogenPreviewSummary(2, 3), '2 apps to add · 3 not added');
    expect(zh.autogenPreviewSummary(0, 1), '没有可添加的新应用 · 1 个未添加');
    expect(zh.autogenPreviewSummary(1, 0), '可添加 1 个应用');
    expect(zh.autogenPreviewSummary(2, 3), '可添加 2 个应用 · 3 个未添加');
  });

  test('F-Droid refresh permission_required yields the missing ids', () {
    expect(
      fdroidRefreshMissingPermissions(
        const GetterError(
          code: 'getter.permission_required',
          message: 'Getter permission grant is required',
          detail:
              'getter.permission_required:source:fdroid,network:host:f-droid.org',
        ),
      ),
      <String>['source:fdroid', 'network:host:f-droid.org'],
    );
    expect(
      fdroidRefreshMissingPermissions(
        const GetterError(
          code: 'provider.fdroid_catalog.error',
          message: 'failed',
        ),
      ),
      isEmpty,
    );
  });

  test('F-Droid refresh permission message is localized', () {
    expect(
      lookupAppLocalizations(const Locale('zh')).fdroidRefreshNeedsPermission,
      contains('F-Droid'),
    );
  });
}
