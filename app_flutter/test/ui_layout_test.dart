import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_shell.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/package_detail/package_detail_page.dart';
import 'package:upgradeall/getter_adapter.dart';

const _clover = 'android/coolapk/org.floens.chan';

/// One tracked app whose online check can be made to fail.
class _CheckAdapter extends DemoGetterAdapter {
  String? checkError;

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[
      AppSummary(
        id: _clover,
        name: 'Clover',
        installedVersion: '1.0.0',
        latestVersion: '1.0.0',
        updateStatus: 'up_to_date',
        hasFreeNetworkWarning: false,
      ),
    ],
    repositories: <RepositorySummary>[],
  );

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
  }) async => throw StateError(checkError!);
}

class _TimeoutAdapter extends DemoGetterAdapter
    implements HttpTimeoutConfigurable {
  @override
  int httpTimeoutSeconds = 20;

  @override
  void setHttpTimeoutSeconds(int seconds) => httpTimeoutSeconds = seconds;
}

Future<void> _pump(WidgetTester tester, Size size, Widget app) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Large windows show one aligned, labelled sidebar', (
    tester,
  ) async {
    var signedOut = false;
    await _pump(
      tester,
      const Size(1440, 900),
      UpgradeAllApp(
        getter: DemoGetterAdapter(),
        initialDestination: ShellDestination.sources,
        onSignOut: () => signedOut = true,
      ),
    );

    final sidebar = find.byKey(AppKeys.shellNavigation);
    Finder icon(Key row) =>
        find.descendant(of: find.byKey(row), matching: find.byType(Icon)).first;
    final rows = <Key>[
      AppKeys.openAddPackage,
      AppKeys.openUpdates,
      AppKeys.openApps,
      AppKeys.openDownloads,
      AppKeys.openRepositories,
      AppKeys.openSettings,
      AppShell.webSignOutKey,
    ];
    final edges = <double>{
      for (final row in rows) tester.getTopLeft(icon(row)).dx,
    };
    expect(edges, hasLength(1), reason: 'every row starts on the same edge');
    for (final label in <String>['Add app', 'Settings', 'Sign out']) {
      expect(
        find.descendant(of: sidebar, matching: find.text(label)),
        findsOneWidget,
      );
    }

    // The page title starts where the content column starts.
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Sources'),
    );
    final section = find.text('Permissions & devices');
    expect(section, findsOneWidget);
    expect(tester.getTopLeft(title).dx, tester.getTopLeft(section).dx);

    await tester.tap(find.byKey(AppShell.webSignOutKey));
    expect(signedOut, isTrue);
  });

  testWidgets('Package detail shows the app name once', (tester) async {
    // Phone: the pushed page's title already carries the name.
    await _pump(
      tester,
      const Size(412, 915),
      UpgradeAllApp(getter: _CheckAdapter()),
    );
    await tester.tap(find.byKey(AppKeys.openApps));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.appRow(_clover)));
    await tester.pumpAndSettle();
    expect(find.text('Clover').hitTestable(), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Clover')),
      findsOneWidget,
    );

    // Wide: the detail pane has no title bar, so its header names the app.
    await _pump(
      tester,
      const Size(1440, 900),
      UpgradeAllApp(
        key: UniqueKey(),
        getter: _CheckAdapter(),
        initialDestination: ShellDestination.library,
      ),
    );
    await tester.tap(find.byKey(AppKeys.appRow(_clover)));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(PackageDetailView),
        matching: find.text('Clover'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'A failed check leads to one permission prompt, and granting clears it',
    (tester) async {
      final getter = _CheckAdapter()..checkError = 'server unavailable';
      final grants = SourcePermissionGrantStore();
      await _pump(
        tester,
        const Size(412, 915),
        UpgradeAllApp(
          getter: getter,
          grants: grants,
          initialDestination: ShellDestination.library,
        ),
      );
      await tester.tap(find.byKey(AppKeys.appRow(_clover)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.detailAuthorizePermission), findsNothing);

      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_clover)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.updateCheckError), findsOneWidget);

      getter.checkError = 'getter.permission_required:allow_free_network';
      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_clover)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.updateCheckError), findsNothing);
      expect(find.byKey(AppKeys.detailPermissionBanner), findsOneWidget);
      expect(find.text('Network access required'), findsOneWidget);
      expect(find.text('Authorize'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.detailAuthorizePermission));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();
      expect(
        grants.isSourceGranted(
          sourceId: _clover,
          id: SourcePermissionIds.network,
        ),
        isTrue,
      );
      expect(find.byKey(AppKeys.detailAuthorizePermission), findsNothing);
      expect(find.text('Network access required'), findsNothing);
    },
  );

  testWidgets(
    'Request timeout slider snaps and the field takes whole seconds',
    (tester) async {
      final getter = _TimeoutAdapter();
      await _pump(tester, const Size(412, 915), UpgradeAllApp(getter: getter));
      await tester.tap(find.byKey(AppKeys.openSettings));
      await tester.pumpAndSettle();
      final slider = find.byKey(
        const ValueKey<String>('settings-http-timeout-slider'),
      );
      final input = find.byKey(
        const ValueKey<String>('settings-http-timeout-input'),
      );
      await tester.scrollUntilVisible(
        input,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(input).dx,
        greaterThan(tester.getRect(slider).right),
      );

      String text() => tester.widget<TextField>(input).controller!.text;
      void slide(double value) =>
          tester.widget<Slider>(slider).onChanged!(value);
      for (final (raw, snapped) in <(double, int)>[
        (14, 15),
        (31, 30),
        (59, 60),
        (22, 22),
        (1, 1),
      ]) {
        slide(raw);
        await tester.pump();
        expect(getter.httpTimeoutSeconds, snapped);
        expect(text(), '$snapped');
      }

      await tester.enterText(input, '4.5');
      await tester.pump();
      expect(text(), '45');
      expect(getter.httpTimeoutSeconds, 45);

      // 0 is refused, and leaving the field restores the value in effect.
      await tester.enterText(input, '0');
      await tester.pump();
      expect(find.text('At least 1'), findsOneWidget);
      expect(getter.httpTimeoutSeconds, 45);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      expect(text(), '45');
      expect(find.text('At least 1'), findsNothing);
    },
  );
}
