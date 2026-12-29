import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/features/autogen/installed_autogen_scan_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

void main() {
  test('autogen preview summary pluralizes skipped packages', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.autogenPreviewSummary(0, 1), '0 candidates, 1 skipped');
    expect(en.autogenPreviewSummary(1, 0), '1 candidate, 0 skipped');
    expect(en.autogenPreviewSummary(2, 3), '2 candidates, 3 skipped');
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
