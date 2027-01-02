import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/app_shell.dart';
import 'package:upgradeall/app/runtime_tasks_store.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/legacy_migration_platform.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/shared/window_size.dart';

const _id = 'android/org.fdroid.fdroid';

class _LocalGetter extends FakeGetterAdapter implements LocalGetterRpcClient {
  const _LocalGetter();

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    if (method == 'repo.packages') return {'repositories': [], 'packages': []};
    if (method == 'local.settings' && params['action'] == 'peer_list') {
      return {'legacy_imported': true, 'peers': []};
    }
    throw GetterRpcException(code: -32601, message: method);
  }
}

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: '$size');
}

Future<void> _tap(WidgetTester tester, Key key) =>
    _tapFinder(tester, find.byKey(key));

Future<void> _tapFinder(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    final list = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    );
    final scrollable = list.first;
    await tester.scrollUntilVisible(target, 64, scrollable: scrollable);
  }
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
  expect(target.hitTestable(), findsOneWidget, reason: '$target');
  await tester.tap(target);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull, reason: '$target');
}

void main() {
  testWidgets('Selection survives a hinge, half-open fold and flat tablet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(1100, 760);
    tester.view.padding = FakeViewPadding(
      left: 12,
      top: 32,
      right: 8,
      bottom: 24,
    );
    final app = UpgradeAllApp(getter: DemoGetterAdapter());
    Future<void> fold(DisplayFeature? feature, Rect safe) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(displayFeatures: [?feature]),
            child: AdaptiveWindow(child: app),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final window = tester.getRect(find.byType(Navigator));
      expect(window, safe);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
      expect(find.text('F-Droid'), findsWidgets);
    }

    await tester.pumpWidget(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context),
          child: AdaptiveWindow(child: app),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.appRow('android/app/org.fdroid.fdroid')));
    await tester.pumpAndSettle();
    await fold(
      const DisplayFeature(
        bounds: Rect.fromLTRB(500, 0, 520, 760),
        type: DisplayFeatureType.hinge,
        state: DisplayFeatureState.unknown,
      ),
      const Rect.fromLTRB(520, 0, 1100, 760),
    );
    await fold(
      const DisplayFeature(
        bounds: Rect.fromLTRB(0, 420, 1100, 420),
        type: DisplayFeatureType.fold,
        state: DisplayFeatureState.postureHalfOpened,
      ),
      const Rect.fromLTRB(0, 0, 1100, 420),
    );
    await fold(null, const Rect.fromLTRB(0, 0, 1100, 760));
  });

  testWidgets('Android reports round shape on resize, not on square phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size.square(240);
    const channel = MethodChannel('net.xzos.upgradeall/window');
    final messenger = tester.binding.defaultBinaryMessenger;
    var round = false;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'isScreenRound');
      return round;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => AdaptiveWindow(child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (dialog) => Dialog.fullscreen(
                    child: BackButton(onPressed: () => Navigator.pop(dialog)),
                  ),
                ),
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(Navigator)), const Size.square(240));
    round = true;
    await _resize(tester, const Size.square(192));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    final dialog = tester.getRect(find.byType(Dialog));
    expect((dialog.topLeft - const Offset(96, 96)).distance, closeTo(96, .01));
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets(
    'Desktop skips Android shape queries and channel errors are nonblocking',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.view.physicalSize = const Size.square(240);
      const channel = MethodChannel('net.xzos.upgradeall/window');
      final messenger = tester.binding.defaultBinaryMessenger;
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls++;
        throw PlatformException(code: 'unavailable');
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      try {
        await tester.pumpWidget(const AdaptiveWindow(child: SizedBox.expand()));
        await tester.pumpAndSettle();
        expect(calls, 0);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
      await _resize(tester, const Size.square(192));
      expect(calls, 1);
      expect(tester.getSize(find.byType(SizedBox)), const Size.square(192));
    },
  );

  testWidgets('Permissions can be reviewed and declined on a watch', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size.square(135);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: DemoGetterAdapter(),
        initialDestination: ShellDestination.sources,
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, AppKeys.sourcesPermissionsRow);
    await _tap(tester, AppKeys.grantBuiltinSources);
    await _tap(tester, AppKeys.cancelGrant);
    expect(find.byKey(AppKeys.grantConfirmSheet), findsNothing);
    expect(find.byKey(AppKeys.grantBuiltinSources), findsOneWidget);
  });

  for (final (size, round) in const [
    (Size.square(192), true),
    (Size.square(192), false),
    (Size(240, 320), false),
    (Size(360, 192), false),
  ]) {
    testWidgets(
      'Chinese shell actions remain reachable at $size round=$round',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.view.physicalSize = size;
        final settings = AppSettings()..setLocaleOverride(const Locale('zh'));
        if (round) {
          const channel = MethodChannel('net.xzos.upgradeall/window');
          final messenger = tester.binding.defaultBinaryMessenger;
          messenger.setMockMethodCallHandler(channel, (call) async => true);
          addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
          const getter = _LocalGetter();
          final tasks = RuntimeTasksStore(getter)..start();
          final shell = ShellController(getter);
          final grants = SourcePermissionGrantStore();
          addTearDown(tasks.dispose);
          addTearDown(shell.dispose);
          addTearDown(grants.dispose);
          await tester.pumpWidget(
            AppServices(
              getter: getter,
              tasks: tasks,
              grants: grants,
              legacyMigrationPlatform: const NoopLegacyMigrationPlatform(),
              child: ShellScope(
                controller: shell,
                child: AppSettingsScope(
                  settings: settings,
                  child: MaterialApp(
                    locale: settings.localeOverride,
                    supportedLocales: AppLocalizations.supportedLocales,
                    localizationsDelegates: [
                      AppLocalizations.delegate,
                      ...GlobalMaterialLocalizations.delegates,
                    ],
                    builder: (_, child) => AdaptiveWindow(child: child!),
                    home: const AppShell(),
                  ),
                ),
              ),
            ),
          );
        } else {
          await tester.pumpWidget(
            UpgradeAllApp(getter: const _LocalGetter(), settings: settings),
          );
        }
        await tester.pumpAndSettle();
        if (round) {
          expect(
            tester.getSize(find.byType(Navigator)).width,
            closeTo(135.76, 0.01),
          );
        }
        expect(tester.takeException(), isNull);
        Future<void> menu(Key key) async {
          expect(
            tester.getSize(find.byKey(AppKeys.shellNavigation)).height,
            greaterThanOrEqualTo(48),
          );
          await _tap(tester, AppKeys.shellNavigation);
          await _tap(tester, key);
        }

        await _tap(tester, AppKeys.appRow(_id));
        await _tap(tester, AppKeys.checkPackageUpdate(_id));
        await _tap(tester, AppKeys.downloadPackageUpdate(_id));
        expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
        await _tap(tester, AppKeys.taskAction('task-1', 'cancel'));
        await menu(AppKeys.openDiscover);
        await tester.enterText(
          find.byKey(AppKeys.discoverSearch),
          'github.com/example/app',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AppKeys.discoverDirectAddCard), findsOneWidget);
        await _tap(tester, AppKeys.openSources);
        await _tap(tester, AppKeys.sourcesDevicesRow);
        await _tap(tester, AppKeys.addDevice);
        expect(find.byKey(AppKeys.deviceNameField), findsOneWidget);
        await _tap(tester, AppKeys.deviceDialogSave);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        if (find.byKey(AppKeys.devicesRoute).evaluate().isNotEmpty) {
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await menu(AppKeys.openSettings);
        await _tap(tester, AppKeys.dynamicColorSwitch);
        expect(settings.useDynamicColor, isFalse);
        await _tap(tester, AppKeys.languageTile);
        await _tapFinder(
          tester,
          find.widgetWithText(SimpleDialogOption, '简体中文'),
        );
        await _tap(tester, AppKeys.settingsInstallationRow);
        await _tap(tester, AppKeys.autoDeleteStagedSwitch);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      },
    );
  }

  testWidgets(
    'Library keeps search and detail across fold, rotation and back',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.view.physicalSize = const Size(1200, 800);
      await tester.pumpWidget(
        const UpgradeAllApp(initialDestination: ShellDestination.library),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).first, 'Droid');
      await tester.pumpAndSettle();
      await _tap(tester, AppKeys.appRow(_id));
      for (final size in const [
        Size(840, 600),
        Size(600, 360),
        Size(390, 820),
        Size(820, 390),
        Size(1600, 900),
        Size(599, 800),
      ]) {
        await _resize(tester, size);
        expect(find.byKey(AppKeys.checkPackageUpdate(_id)), findsOneWidget);
        // Compact: bottom bar. Medium/expanded: rail. Large: labelled sidebar.
        expect(
          find.byType(NavigationRail),
          size.width >= 600 && size.width < 1200
              ? findsOneWidget
              : findsNothing,
        );
        expect(find.byKey(AppKeys.shellNavigation), size.width >= 600 ? findsOneWidget : findsNothing);
        expect(
          find.byKey(AppKeys.appsList),
          size.width >= 840 ? findsOneWidget : findsNothing,
        );
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appRow(_id)), findsOneWidget);
      expect(find.text('Droid'), findsOneWidget);
      await _tap(tester, AppKeys.appRow(_id));
      await _resize(tester, const Size(1000, 700));
      expect(find.byKey(AppKeys.detailPane), findsOneWidget);
      expect(find.byKey(AppKeys.checkPackageUpdate(_id)), findsOneWidget);
    },
  );
}
