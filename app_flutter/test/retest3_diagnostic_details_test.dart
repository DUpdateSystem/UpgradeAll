import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/package_detail/package_detail_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/ui_labels.dart';

const raw =
    'package evaluation failed: Lua runtime error in '
    '/data/user/0/net.xzos.upgradeall/files/getter/repo/x/9999.lua: could not read release\n'
    'stack traceback:\n\t[C]: in ?\n\tbuiltin/luaclass/github_android_apk.lua:70';

class _Adapter extends DemoGetterAdapter {
  _Adapter(this.apps);
  final List<AppSummary> apps;

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async =>
      const <String, PackageFacts>{};

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: apps,
    repositories: const <RepositorySummary>[],
  );
}

AppSummary _app(
  List<GetterDiagnostic> diagnostics, {
  String status = 'no_candidates',
}) => AppSummary(
  id: 'android/com.example.app',
  name: 'Example',
  installedVersion: status == 'not_installed' ? null : '1.0',
  latestVersion: null,
  updateStatus: status,
  hasFreeNetworkWarning: false,
  diagnostics: diagnostics,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  Future<void> pump(
    WidgetTester tester,
    List<AppSummary> apps, {
    bool chinese = false,
  }) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()
      ..setLocaleOverride(Locale(chinese ? 'zh' : 'en'));
    await tester.pumpWidget(
      UpgradeAllApp(getter: _Adapter(apps), settings: settings),
    );
    await tester.pumpAndSettle();
  }

  test('useful messages remain visible', () {
    for (final message in <String>[
      'Could not write to /home/user/config',
      'The source returned an exception message',
      'Check the configuration in make.conf.lua: the value is missing',
    ]) {
      expect(
        appDiagnosticText(
          en,
          code: 'startup.package_eval_failed',
          message: message,
        ),
        message,
      );
      expect(
        startupDiagnosticText(
          en,
          GetterDiagnostic(
            code: 'startup.repository_missing',
            message: message,
          ),
        ),
        message,
      );
    }
    expect(
      appDiagnosticText(
        en,
        code: 'x',
        message: 'Download failed\nstack traceback:\n\t[C]: in ?',
      ),
      'Download failed',
    );
    expect(
      appDiagnosticText(
        en,
        code: 'x',
        message: 'GetterBridgeException: internal failure',
      ),
      en.diagGeneric,
    );
  });

  for (final status in <String>['no_candidates', 'not_installed']) {
    testWidgets('an unchecked app does not need attention ($status)', (
      tester,
    ) async {
      final diagnostic = GetterDiagnostic.fromJson(<String, Object?>{
        'code': 'startup.provider_cache_miss',
        'message': 'Not checked yet',
        'details': raw,
        'severity': 'info',
      });
      final app = _app(<GetterDiagnostic>[diagnostic], status: status);
      expect(appProblemDiagnostics(app), isEmpty);
      await pump(tester, <AppSummary>[app]);
      expect(find.text(en.sectionAttention), findsNothing);
      final summary = find.byKey(AppKeys.updateSummary);
      expect(
        find.descendant(
          of: summary,
          matching: find.text(en.updatesAvailable(0)),
        ),
        findsNothing,
      );
      expect(
        find.descendant(of: summary, matching: find.text('Not checked yet')),
        findsOneWidget,
      );

      unawaited(
        PackageDetailPage.open(
          tester.element(find.byKey(AppKeys.updatesList)),
          app,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(PackageDetailPage), findsOneWidget);
      expect(find.text('Not checked yet'), findsWidgets);
      final tile = find.ancestor(
        of: find.text('Not checked yet'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.warning_amber)),
        findsNothing,
      );
      expect(
        find.descendant(of: tile, matching: find.byIcon(Icons.info_outline)),
        findsOneWidget,
      );
      expect(find.textContaining('stack traceback'), findsNothing);
    });
  }

  testWidgets(
    'a real error keeps its original details collapsed and copyable',
    (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final app = _app(const <GetterDiagnostic>[
        GetterDiagnostic(code: 'startup.package_eval_failed', message: raw),
      ]);
      await pump(tester, <AppSummary>[app]);
      expect(find.text(en.sectionAttention), findsOneWidget);
      expect(find.text('could not read release'), findsOneWidget);
      expect(find.textContaining('stack traceback'), findsNothing);

      unawaited(
        PackageDetailPage.open(
          tester.element(find.byKey(AppKeys.updatesList)),
          app,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('could not read release'), findsOneWidget);
      expect(find.text('Details'), findsOneWidget);
      expect(find.textContaining('stack traceback'), findsNothing);

      await tester.tap(find.text('Details'));
      await tester.pumpAndSettle();
      expect(find.textContaining('stack traceback'), findsOneWidget);
      await tester.tap(find.text('Copy details'));
      await tester.pump();
      expect(copied, 'startup.package_eval_failed\n$raw');
    },
  );

  testWidgets('diagnostic details are localized in Chinese', (tester) async {
    final app = _app(const <GetterDiagnostic>[
      GetterDiagnostic(code: 'startup.package_eval_failed', message: raw),
    ]);
    await pump(tester, <AppSummary>[app], chinese: true);
    unawaited(
      PackageDetailPage.open(
        tester.element(find.byKey(AppKeys.updatesList)),
        app,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('详细信息'));
    await tester.pumpAndSettle();
    expect(find.text('复制详细信息'), findsOneWidget);
  });
}
