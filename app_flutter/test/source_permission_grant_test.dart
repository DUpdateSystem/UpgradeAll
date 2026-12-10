import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/onboarding/fresh_install_setup_page.dart';

import 'md3_updates_test.dart';

void main() {
  test('builtin sources start with nothing granted', () {
    final store = SourcePermissionGrantStore();
    const github = SourcePermissionProfile(
      id: 'github',
      name: 'GitHub',
      builtin: true,
      requested: <String>[SourcePermissionIds.network],
    );
    expect(github.pending(store), <String>[SourcePermissionIds.network]);
    expect(
      store.isSourceGranted(
        sourceId: 'github',
        id: SourcePermissionIds.network,
      ),
      isFalse,
    );
    store.apply(<PendingGrant>[
      const PendingGrant(
        sectionId: 'github',
        sectionTitle: 'GitHub',
        permissionId: SourcePermissionIds.network,
      ),
    ]);
    expect(github.pending(store), isEmpty);
    store.revokeSource(
      sourceId: 'github',
      permissionId: SourcePermissionIds.network,
    );
    expect(
      store.isSourceGranted(
        sourceId: 'github',
        id: SourcePermissionIds.network,
      ),
      isFalse,
    );
  });

  testWidgets('Sources lists requested vs granted and revokes one permission', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
    await tester.pumpAndSettle();
    await openShellDestination(tester, AppKeys.openRepositories);

    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Granted'), findsNothing);
    expect(find.byKey(AppKeys.grantBuiltinSources), findsOneWidget);

    await tapVisible(tester, find.byKey(AppKeys.sourceGrantAll('github')));
    expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.grantConfirmSheet),
        matching: find.text('GitHub Releases'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.grantConfirmSheet),
        matching: find.text('PyPI'),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(AppKeys.confirmGrant));
    await tester.pumpAndSettle();

    expect(find.text('Granted'), findsOneWidget);
    await tester.tap(
      find.byKey(
        AppKeys.revokeSourcePermission('github', SourcePermissionIds.network),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Granted'), findsNothing);
  });

  testWidgets(
    'Authorize and update grants the listed permissions then starts updates',
    (tester) async {
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byKey(AppKeys.authorizeAndUpdate));
      expect(find.text('Grant these permissions?'), findsOneWidget);
      expect(find.text('F-Droid'), findsWidgets);
      expect(find.text('READ_CONTACTS'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await pumpFrames(tester, 800);

      expect(find.byKey(AppKeys.rowStatus(messages)), findsOneWidget);
      expect(find.byKey(AppKeys.rowStatus(fdroid)), findsOneWidget);
      await pumpFrames(tester, 8000);
    },
  );

  testWidgets('first-run setup offers built-in grant and does not pre-grant', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final nav = GlobalKey<NavigatorState>();
    final getter = DemoGetterAdapter();
    await tester.pumpWidget(
      UpgradeAllApp(getter: getter, navigatorKey: nav),
    );
    await tester.pumpAndSettle();
    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => FreshInstallSetupPage(getter: getter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grant built-in sources'), findsWidgets);
    expect(find.text('Granted'), findsNothing);
    expect(find.textContaining('PyPI'), findsNothing);
    await tester.tap(find.byKey(AppKeys.grantBuiltinSources).last);
    await tester.pumpAndSettle();
    expect(find.text('GitHub Releases'), findsOneWidget);
    expect(find.text('F-Droid'), findsOneWidget);
    expect(find.text('PyPI'), findsNothing);
    await tester.tap(find.byKey(AppKeys.cancelGrant));
    await tester.pumpAndSettle();
    expect(find.text('Granted'), findsNothing);
  });
}
