import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/widgets.dart';

const _missingId = 'android/app/org.fdroid.fdroid';

class _Adapter extends DemoGetterAdapter {
  _Adapter(this.apps);

  final List<AppSummary> apps;

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async =>
      const <String, PackageFacts>{};

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: apps.where((a) => a.updateStatus == 'available').length,
    apps: apps,
    repositories: const <RepositorySummary>[
      RepositorySummary(id: 'official', priority: 0),
    ],
  );
}

const _missing = AppSummary(
  id: _missingId,
  name: 'Missing app',
  installedVersion: null,
  latestVersion: '9.0.0',
  updateStatus: 'not_installed',
  hasFreeNetworkWarning: false,
);

const _current = AppSummary(
  id: 'android/app/com.termux',
  name: 'Current app',
  installedVersion: '1.0.0',
  latestVersion: '1.0.0',
  hasFreeNetworkWarning: false,
);

const _update = AppSummary(
  id: 'android/app/org.schabi.newpipe',
  name: 'Updatable app',
  installedVersion: '1.0.0',
  latestVersion: '2.0.0',
  updateStatus: 'available',
  hasFreeNetworkWarning: false,
);

void main() {
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    Size size, {
    List<AppSummary> apps = const <AppSummary>[_missing, _current, _update],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()..setLocaleOverride(const Locale('zh'));
    await tester.pumpWidget(
      UpgradeAllApp(getter: _Adapter(apps), settings: settings),
    );
    await tester.pumpAndSettle();
  }

  for (final layout in <String, Size>{
    'phone': const Size(412, 915),
    'desktop': const Size(1280, 900),
  }.entries) {
    testWidgets('${layout.key}: library search and filters stay put', (
      tester,
    ) async {
      await pump(tester, layout.value);
      final search = find.byKey(AppKeys.librarySearch);
      final all = find.byKey(AppKeys.libraryFilter('all'));
      final updates = find.byKey(AppKeys.libraryFilter('updates'));
      final notInstalled = find.descendant(
        of: find.byType(SectionHeader),
        matching: find.text(zh.statusNotInstalled),
      );

      expect(find.text('未安装'), findsWidgets);
      expect(find.byKey(AppKeys.appRow(_missingId)), findsOneWidget);

      final searchY = tester.getTopLeft(search).dy;
      final allY = tester.getTopLeft(all).dy;
      final updatesY = tester.getTopLeft(updates).dy;
      expect(
        tester.getBottomLeft(find.byKey(AppKeys.libraryStatusBar)).dy,
        lessThanOrEqualTo(searchY),
      );
      expect(searchY, lessThan(allY));
      expect(
        tester.getBottomLeft(updates).dy,
        lessThanOrEqualTo(tester.getTopLeft(notInstalled).dy),
      );
      expect(
        tester.getBottomLeft(updates).dy,
        lessThanOrEqualTo(
          tester.getTopLeft(find.byKey(AppKeys.libraryUpdatesSection)).dy,
        ),
      );

      void expectStable() {
        expect(tester.getTopLeft(search).dy, searchY);
        expect(tester.getTopLeft(all).dy, allY);
        expect(tester.getTopLeft(updates).dy, updatesY);
      }

      // Both the not-installed and up-to-date sections are below the controls.
      final upToDate = find.byKey(
        AppKeys.libraryUpToDateToggle,
        skipOffstage: false,
      );
      expect(upToDate, findsOneWidget);
      expect(tester.getTopLeft(upToDate).dy, greaterThan(updatesY));

      await tester.tap(updates);
      await tester.pump();
      expectStable();
      await tester.pumpAndSettle();
      expectStable();
      expect(notInstalled, findsNothing);
      expect(find.text(zh.libraryAllAppsHeader(1)), findsOneWidget);

      await tester.tap(all);
      await tester.pumpAndSettle();
      expectStable();
      expect(notInstalled, findsOneWidget);

      await tester.enterText(search, 'Current');
      await tester.pumpAndSettle();
      expectStable();
      expect(tester.takeException(), isNull);
    });

    testWidgets('${layout.key}: scrolling keeps library controls fixed', (
      tester,
    ) async {
      await pump(
        tester,
        layout.value,
        apps: <AppSummary>[
          _missing,
          _current,
          for (var i = 0; i < 20; i++)
            AppSummary(
              id: 'android/app/com.example.app$i',
              name: 'Installed app $i',
              installedVersion: '1.0.0',
              latestVersion: '1.0.0',
              hasFreeNetworkWarning: false,
            ),
        ],
      );
      final search = find.byKey(AppKeys.librarySearch);
      final updates = find.byKey(AppKeys.libraryFilter('updates'));
      final searchY = tester.getTopLeft(search).dy;
      final updatesY = tester.getTopLeft(updates).dy;
      expect(find.text(zh.libraryUpToDateHeader(21)), findsOneWidget);

      final list = find.byKey(AppKeys.appsList);
      final scrollable = find
          .descendant(of: list, matching: find.byType(Scrollable))
          .first;
      await tester.drag(list, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScrollableState>(scrollable).position.pixels,
        greaterThan(0),
      );
      expect(tester.getTopLeft(search).dy, searchY);
      expect(tester.getTopLeft(updates).dy, updatesY);

      await tester.tap(updates);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(search).dy, searchY);
      expect(tester.getTopLeft(updates).dy, updatesY);
      expect(tester.takeException(), isNull);
    });
  }
}
