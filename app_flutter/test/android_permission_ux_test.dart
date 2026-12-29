import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/app/theme.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/permission_required.dart';

const clover = 'android/coolapk/org.floens.chan';
const shaft = 'android/coolapk/com.example.shaft';
const signal = 'android/app/org.thoughtcrime.securesms';
const aurora = 'android/app/com.aurora.store';

AppSummary _blocked(String id, String name, String missing) => AppSummary(
  id: id,
  name: name,
  installedVersion: '1.0.0',
  latestVersion: null,
  updateStatus: 'no_candidates',
  repositoryId: 'official',
  hasFreeNetworkWarning: true,
  diagnostics: <GetterDiagnostic>[
    GetterDiagnostic(
      code: 'permission_required',
      message: 'getter.permission_required:$missing',
    ),
  ],
);

/// Snapshot whose packages can be swapped to simulate getter re-evaluating
/// after a permission grant.
class _ScenarioAdapter extends DemoGetterAdapter {
  _ScenarioAdapter(this.apps);

  List<AppSummary> apps;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'Pixel 8 · getter 0.1 · checked 5 min ago',
    updateCount: apps
        .where((a) => a.updateStatus == 'available' && a.pinVersion == null)
        .length,
    apps: apps,
    repositories: const <RepositorySummary>[
      RepositorySummary(id: 'official', priority: 0),
    ],
  );
}

Future<void> _phone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(599, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

AppSettings _zh() => AppSettings()..setLocaleOverride(const Locale('zh'));

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  group('permission_required parsing and copy', () {
    test('parses single and multiple permission ids', () {
      expect(
        permissionRequiredIdsFromText(
          'getter.permission_required:allow_free_network',
        ),
        <String>['allow_free_network'],
      );
      expect(
        permissionRequiredIdsFromText(
          'getter.permission_required:allow_free_network,source:coolapk,bridge:google_play',
        ),
        <String>['allow_free_network', 'source:coolapk', 'bridge:google_play'],
      );
      expect(
        permissionRequiredIdsFromText(
          'script failed: getter.permission_required:bridge:google_play"',
        ),
        <String>['bridge:google_play'],
      );
      expect(permissionRequiredIdsFromText('signal.org returned 404'), isNull);
    });

    test('formats localized human-readable copy instead of raw strings', () {
      const raw = 'getter.permission_required:allow_free_network';
      expect(humanizePermissionRequiredText(raw, zh), '需要授予网络访问权限');
      expect(
        humanizePermissionRequiredText(raw, en),
        'Network access permission required',
      );
      expect(
        permissionRequiredRowText(<String>['allow_free_network'], zh),
        '需要授予网络访问权限，点击“授权”',
      );
      final multi = permissionRequiredSummary(<String>[
        'source:coolapk',
        'bridge:google_play',
        'install:future_permission',
      ], zh);
      expect(multi, contains('coolapk'));
      expect(multi, contains('google_play'));
      expect(multi, contains('future_permission'));
      expect(multi, isNot(contains('getter.permission_required')));
      expect(humanizePermissionRequiredText('other error', en), 'other error');

      final app = _blocked(clover, 'Clover', 'allow_free_network');
      expect(permissionRequiredIdsOfApp(app), <String>['allow_free_network']);
      expect(
        diagnosticDisplayMessage(app.diagnostics.first, zh),
        isNot(contains('getter.permission_required')),
      );
    });
  });

  testWidgets(
    'Updates needs-attention rows show readable permission text and Authorize',
    (tester) async {
      await _phone(tester);
      final adapter = _ScenarioAdapter(<AppSummary>[
        _blocked(clover, 'Clover', 'allow_free_network'),
        _blocked(shaft, 'Shaft (classic)', 'allow_free_network'),
        const AppSummary(
          id: aurora,
          name: 'Aurora Store',
          installedVersion: '4.8.5',
          latestVersion: '4.8.5',
          hasFreeNetworkWarning: false,
        ),
      ]);
      final grants = SourcePermissionGrantStore();
      await tester.pumpWidget(
        UpgradeAllApp(getter: adapter, grants: grants, settings: _zh()),
      );
      await tester.pumpAndSettle();

      expect(find.text('需要处理'), findsOneWidget);
      expect(find.textContaining('getter.permission_required'), findsNothing);
      expect(find.text('需要授予网络访问权限，点击“授权”'), findsNWidgets(2));
      final authorize = find.byKey(AppKeys.authorizePermission(clover));
      expect(authorize, findsOneWidget);
      expect(find.byKey(AppKeys.authorizeAttention), findsOneWidget);

      // Tapping Authorize opens the explicit ADR-0015 confirmation.
      await tester.tap(authorize);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
      expect(find.text('允许应用脚本联网'), findsOneWidget);

      // Declining grants nothing.
      await tester.tap(find.byKey(AppKeys.cancelGrant));
      await tester.pumpAndSettle();
      expect(
        grants.isSourceGranted(
          sourceId: clover,
          id: SourcePermissionIds.network,
        ),
        isFalse,
      );

      // Confirming grants and refreshes the list.
      adapter.apps = <AppSummary>[
        const AppSummary(
          id: clover,
          name: 'Clover',
          installedVersion: '1.0.0',
          latestVersion: '1.0.0',
          hasFreeNetworkWarning: true,
        ),
        const AppSummary(
          id: shaft,
          name: 'Shaft (classic)',
          installedVersion: '1.0.0',
          latestVersion: '1.0.0',
          hasFreeNetworkWarning: true,
        ),
      ];
      await tester.tap(find.byKey(AppKeys.authorizeAttention));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();
      expect(
        grants.isSourceGranted(
          sourceId: clover,
          id: SourcePermissionIds.network,
        ),
        isTrue,
      );
      expect(find.byKey(AppKeys.authorizePermission(clover)), findsNothing);
      expect(find.text('需要处理'), findsNothing);
    },
  );

  testWidgets(
    'App Details shows readable diagnostics and an Authorize action',
    (tester) async {
      await _phone(tester);
      final adapter = _ScenarioAdapter(<AppSummary>[
        _blocked(clover, 'Clover', 'allow_free_network'),
      ]);
      final grants = SourcePermissionGrantStore();
      await tester.pumpWidget(
        UpgradeAllApp(getter: adapter, grants: grants, settings: _zh()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.updateRow(clover)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);

      expect(find.textContaining('getter.permission_required'), findsNothing);
      // One prompt only: no second card, banner or diagnostic row.
      expect(find.text('需要授予网络访问权限'), findsOneWidget);
      expect(find.byKey(AppKeys.detailPermissionBanner), findsOneWidget);
      expect(find.text('permission_required'), findsNothing);
      final button = find.byKey(AppKeys.detailAuthorizePermission);
      expect(button, findsOneWidget);

      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
      adapter.apps = <AppSummary>[
        const AppSummary(
          id: clover,
          name: 'Clover',
          installedVersion: '1.0.0',
          latestVersion: '1.0.0',
          hasFreeNetworkWarning: true,
        ),
      ];
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();
      expect(
        grants.isSourceGranted(
          sourceId: clover,
          id: SourcePermissionIds.network,
        ),
        isTrue,
      );
      expect(find.byKey(AppKeys.detailAuthorizePermission), findsNothing);
      expect(find.text('需要授予网络访问权限'), findsNothing);
    },
  );

  testWidgets('English copy on Updates and details', (tester) async {
    await _phone(tester);
    final adapter = _ScenarioAdapter(<AppSummary>[
      _blocked(clover, 'Clover', 'allow_free_network,bridge:google_play'),
    ]);
    await tester.pumpWidget(UpgradeAllApp(getter: adapter));
    await tester.pumpAndSettle();
    expect(find.textContaining('getter.permission_required'), findsNothing);
    expect(find.text('Authorize'), findsWidgets);
    expect(
      find.textContaining('Network access, Use of the google_play bridge'),
      findsOneWidget,
    );
  });

  group('Updates summary card', () {
    testWidgets('updates available -> updates title', (tester) async {
      await _phone(tester);
      await tester.pumpWidget(
        UpgradeAllApp(getter: DemoGetterAdapter(), settings: _zh()),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(AppKeys.updateSummary);
      expect(
        find.descendant(of: card, matching: find.textContaining('个更新可用')),
        findsOneWidget,
      );
      expect(find.text('需要干预'), findsNothing);
    });

    testWidgets('no updates + needs attention -> 需要干预', (tester) async {
      await _phone(tester);
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: _ScenarioAdapter(<AppSummary>[
            _blocked(clover, 'Clover', 'allow_free_network'),
            const AppSummary(
              id: signal,
              name: 'Signal',
              installedVersion: '7.30.2',
              latestVersion: null,
              updateStatus: 'no_candidates',
              hasFreeNetworkWarning: false,
              diagnostics: <GetterDiagnostic>[
                GetterDiagnostic(
                  code: 'provider.http_404',
                  message: 'signal.org returned 404 for the APK feed',
                ),
              ],
            ),
          ]),
          settings: _zh(),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(AppKeys.updateSummary);
      expect(
        find.descendant(of: card, matching: find.text('需要干预')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('2 个软件包需要处理')),
        findsOneWidget,
      );
      expect(find.text('所有应用均已是最新'), findsNothing);
      expect(
        find.descendant(
          of: card,
          matching: find.byIcon(Icons.verified_outlined),
        ),
        findsNothing,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.byIcon(Icons.report_problem_outlined),
        ),
        findsOneWidget,
      );
    });

    testWidgets('no updates + nothing to handle -> all up to date', (
      tester,
    ) async {
      await _phone(tester);
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: _ScenarioAdapter(<AppSummary>[
            const AppSummary(
              id: aurora,
              name: 'Aurora Store',
              installedVersion: '4.8.5',
              latestVersion: '4.8.5',
              hasFreeNetworkWarning: false,
            ),
          ]),
          settings: _zh(),
        ),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(AppKeys.updateSummary);
      expect(
        find.descendant(of: card, matching: find.text('所有应用均已是最新')),
        findsOneWidget,
      );
      expect(find.text('需要干预'), findsNothing);
    });
  });

  test('system overlay style is transparent with contrasting icons', () {
    final light = systemOverlayStyleFor(Brightness.light);
    expect(light.statusBarColor, Colors.transparent);
    expect(light.systemNavigationBarColor, Colors.transparent);
    expect(light.statusBarIconBrightness, Brightness.dark);
    expect(light.systemNavigationBarIconBrightness, Brightness.dark);

    final dark = systemOverlayStyleFor(Brightness.dark);
    expect(dark.statusBarColor, Colors.transparent);
    expect(dark.systemNavigationBarColor, Colors.transparent);
    expect(dark.statusBarIconBrightness, Brightness.light);
    expect(dark.systemNavigationBarIconBrightness, Brightness.light);

    expect(
      buildUpgradeAllTheme(
        brightness: Brightness.light,
      ).appBarTheme.systemOverlayStyle,
      light,
    );
    expect(
      buildUpgradeAllTheme(
        brightness: Brightness.dark,
      ).appBarTheme.systemOverlayStyle,
      dark,
    );
  });

  testWidgets(
    'edge-to-edge: content is not pushed below a black status strip',
    (tester) async {
      await _phone(tester);
      tester.view.padding = const FakeViewPadding(top: 48, bottom: 24);
      tester.view.viewPadding = const FakeViewPadding(top: 48, bottom: 24);
      await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
      await tester.pumpAndSettle();
      final navigator = tester.getRect(find.byType(Navigator).first);
      expect(navigator.top, 0);
    },
  );

  testWidgets('Sources page title is larger than its section and item titles', (
    tester,
  ) async {
    await _phone(tester);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: DemoGetterAdapter(),
        settings: _zh(),
        initialDestination: ShellDestination.sources,
      ),
    );
    await tester.pumpAndSettle();

    double fontSizeOf(Finder finder) {
      final text = tester.widget<Text>(finder.first);
      final context = tester.element(finder.first);
      final style = DefaultTextStyle.of(context).style.merge(text.style);
      return style.fontSize!;
    }

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('源'),
    );
    expect(title, findsOneWidget);
    final titleSize = fontSizeOf(title);

    final section = find.text(zh.sourcesRepositories);
    expect(section, findsWidgets);
    final sectionSize = fontSizeOf(section);

    final item = find.text(zh.repositoryOfficial);
    expect(item, findsWidgets);
    final itemSize = fontSizeOf(item);

    expect(titleSize, greaterThan(itemSize));
    expect(titleSize, greaterThan(sectionSize));
    expect(titleSize, 28);
  });
}
