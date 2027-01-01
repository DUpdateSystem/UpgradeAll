import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/main.dart';
import 'package:upgradeall/telemetry/error_telemetry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('net.xzos.upgradeall/telemetry');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const toggle = ValueKey<String>('settings-telemetry-switch');
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  late ErrorTelemetry previous;
  late List<MethodCall> calls;
  bool? saved;
  late bool backendAvailable;
  late bool failRead;
  late bool failWrite;
  Completer<void>? readGate;

  List<Object?> collectionCalls() => calls
      .where((call) => call.method == 'setCollectionEnabled')
      .map((call) => call.arguments)
      .toList();

  List<MethodCall> reports() =>
      calls.where((call) => call.method == 'recordError').toList();

  ErrorTelemetry create() =>
      ErrorTelemetry(sink: const MethodChannelTelemetrySink());

  setUp(() {
    previous = ErrorTelemetry.instance;
    calls = <MethodCall>[];
    saved = null;
    backendAvailable = true;
    failRead = false;
    failWrite = false;
    readGate = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'isAvailable':
          return backendAvailable;
        case 'getCollectionEnabled':
          if (readGate != null) await readGate!.future;
          if (failRead) throw PlatformException(code: 'read_failed');
          return saved ?? true;
        case 'setCollectionEnabled':
          if (failWrite) throw PlatformException(code: 'write_failed');
          saved = call.arguments as bool;
          return true;
        case 'recordError':
          return null;
      }
      throw MissingPluginException();
    });
  });

  tearDown(() {
    ErrorTelemetry.instance = previous;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('enabled by default and toggling persists across restarts', () async {
    final telemetry = create();
    expect(telemetry.enabled, isTrue);
    expect(telemetry.available, isFalse);
    await telemetry.restore();
    expect(telemetry.enabled, isTrue);
    expect(telemetry.available, isTrue);
    expect(collectionCalls(), <Object?>[true]);

    await telemetry.record('before disabling', null);
    expect(reports(), hasLength(1));

    final disabling = telemetry.setEnabled(false);
    expect(telemetry.enabled, isFalse);
    // Disabling takes effect before the platform call completes.
    await telemetry.record('disabled immediately', null, fatal: true);
    expect(await disabling, isTrue);
    await telemetry.record('disabled nonfatal', null);
    expect(reports(), hasLength(1));
    expect(saved, isFalse);

    final restarted = create();
    await restarted.restore();
    expect(restarted.enabled, isFalse);
    expect(restarted.available, isTrue);
    await restarted.record('after disabled restart', null, fatal: true);
    expect(reports(), hasLength(1));

    expect(await restarted.setEnabled(true), isTrue);
    expect(saved, isTrue);
    await restarted.record('after enabling', null, fatal: true);
    expect(reports(), hasLength(2));

    final enabledRestart = create();
    await enabledRestart.restore();
    expect(enabledRestart.enabled, isTrue);
    expect(collectionCalls(), <Object?>[true, false, false, true, true]);
  });

  test('uncaught Flutter and platform errors respect the setting', () async {
    final oldFlutter = FlutterError.onError;
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final oldPlatform = dispatcher.onError;
    addTearDown(() {
      FlutterError.onError = oldFlutter;
      dispatcher.onError = oldPlatform;
    });
    FlutterError.onError = (_) {};
    dispatcher.onError = (_, _) => true;

    final telemetry = create();
    ErrorTelemetry.instance = telemetry;
    await telemetry.restore();
    installTelemetryErrorHandlers();

    Future<void> emit(String name) async {
      FlutterError.onError!(
        FlutterErrorDetails(exception: StateError('flutter $name')),
      );
      dispatcher.onError!(StateError('platform $name'), StackTrace.current);
      await Future<void>.delayed(Duration.zero);
    }

    await emit('first');
    expect(reports(), hasLength(2));
    await telemetry.setEnabled(false);
    await emit('second');
    expect(reports(), hasLength(2));
    await telemetry.setEnabled(true);
    await emit('third');
    expect(reports(), hasLength(4));
  });

  test('startup waits for the saved preference before forwarding', () async {
    saved = false;
    readGate = Completer<void>();
    final telemetry = create();
    final restoring = telemetry.restore();
    await telemetry.record('during startup', null);
    expect(reports(), isEmpty);
    expect(collectionCalls(), isEmpty);
    readGate!.complete();
    await restoring;
    expect(collectionCalls(), <Object?>[false]);
    await telemetry.record('after startup', null);
    expect(reports(), isEmpty);
  });

  test(
    'does not forward or overwrite preferences when reading fails',
    () async {
      saved = false;
      failRead = true;
      final telemetry = create();
      await telemetry.restore();
      await telemetry.record('unknown preference', null);
      expect(reports(), isEmpty);
      expect(collectionCalls(), isEmpty);
      expect(saved, isFalse);

      failRead = false;
      await telemetry.restore();
      expect(telemetry.available, isTrue);
      expect(telemetry.enabled, isFalse);
    },
  );

  test('failed enable keeps forwarding stopped and reports failure', () async {
    saved = false;
    final telemetry = create();
    await telemetry.restore();
    failWrite = true;
    expect(await telemetry.setEnabled(true), isFalse);
    expect(telemetry.enabled, isFalse);
    await telemetry.record('still disabled', null);
    expect(reports(), isEmpty);
  });

  test('builds without a backend hide controls and send no settings', () async {
    backendAvailable = false;
    final foss = create();
    await foss.restore();
    expect(foss.available, isFalse);
    expect(calls.map((call) => call.method), <String>['isAvailable']);

    calls.clear();
    final desktop = ErrorTelemetry(sink: const NoopTelemetrySink());
    await desktop.restore();
    expect(desktop.available, isFalse);
    expect(calls, isEmpty);

    messenger.setMockMethodCallHandler(channel, null);
    final missing = create();
    await missing.restore();
    expect(missing.available, isFalse);
  });

  Future<void> openSettings(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1000, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()..setLocaleOverride(locale);
    await tester.pumpWidget(UpgradeAllApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();
  }

  testWidgets('Settings toggles telemetry off and on', (tester) async {
    final telemetry = ErrorTelemetry.instance = create();
    await telemetry.restore();
    await openSettings(tester);

    final finder = find.byKey(toggle);
    expect(finder, findsOneWidget);
    await tester.ensureVisible(finder);
    expect(find.text('Diagnostics & crash reports'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(finder).value, isTrue);

    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(finder).value, isFalse);
    expect(saved, isFalse);
    await telemetry.record('widget disabled', null);
    expect(reports(), isEmpty);

    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(finder).value, isTrue);
    expect(saved, isTrue);
    await telemetry.record('widget enabled', null);
    expect(reports(), hasLength(1));
    expect(collectionCalls(), <Object?>[true, false, true]);

    failWrite = true;
    await tester.tap(finder);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(finder).value, isFalse);
    expect(
      find.text('Could not update the diagnostics and crash reports setting'),
      findsOneWidget,
    );
  }, variant: android);

  testWidgets('Settings shows the persisted disabled choice in Chinese', (
    tester,
  ) async {
    saved = false;
    ErrorTelemetry.instance = create();
    await openSettings(tester, locale: const Locale('zh'));
    expect(find.text('遥测与崩溃报告'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(find.byKey(toggle)).value, isFalse);
    expect(collectionCalls(), <Object?>[false]);
  }, variant: android);

  testWidgets('Settings hides telemetry toggle in FOSS Android builds', (
    tester,
  ) async {
    backendAvailable = false;
    ErrorTelemetry.instance = create();
    await openSettings(tester);
    expect(find.byKey(AppKeys.openLogs), findsOneWidget);
    expect(find.byKey(toggle), findsNothing);
    expect(find.text('Diagnostics & crash reports'), findsNothing);
  }, variant: android);

  testWidgets('Settings hides telemetry toggle on desktop', (tester) async {
    ErrorTelemetry.instance = ErrorTelemetry();
    await openSettings(tester);
    expect(find.byKey(AppKeys.openLogs), findsOneWidget);
    expect(find.byKey(toggle), findsNothing);
    expect(calls, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
