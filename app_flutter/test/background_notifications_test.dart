import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/runtime_tasks_store.dart';
import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/features/settings/background_settings_section.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/main.dart';

const MethodChannel _channel = MethodChannel('net.xzos.upgradeall/host_bridge');

class _BackgroundHost implements HostBridgeClient {
  _BackgroundHost({this.notificationsGranted = true, this.available = true});

  final bool available;
  bool notificationsGranted;
  bool enabled = true;
  int intervalHours = 18;
  bool wifiOnly = false;
  bool chargingOnly = false;
  bool notifyUpdates = true;
  int runNowCalls = 0;
  int permissionRequests = 0;
  final List<Map<String, Object?>> foregroundSyncs = <Map<String, Object?>>[];
  String? launchDestination;

  Map<String, Object?> _config() => available
      ? <String, Object?>{
          'enabled': enabled,
          'interval_hours': intervalHours,
          'wifi_only': wifiOnly,
          'charging_only': chargingOnly,
          'require_battery_not_low': true,
          'notify_updates': notifyUpdates,
          'interval_options_hours': <int>[6, 12, 18, 24, 48],
          'last_result': <String, Object?>{'checked': 4, 'update_count': 2},
          'notifications': <String, Object?>{
            'granted': notificationsGranted,
            'can_request': !notificationsGranted,
          },
        }
      : const <String, Object?>{'ok': false, 'error_code': 'unavailable'};

  @override
  Future<Map<String, Object?>> backgroundCheckConfig() async => _config();

  @override
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  }) async {
    if (enabled != null) this.enabled = enabled;
    if (intervalHours != null) this.intervalHours = intervalHours;
    if (wifiOnly != null) this.wifiOnly = wifiOnly;
    if (chargingOnly != null) this.chargingOnly = chargingOnly;
    if (notifyUpdates != null) this.notifyUpdates = notifyUpdates;
    return _config();
  }

  @override
  Future<Map<String, Object?>> runBackgroundCheckNow() async {
    runNowCalls++;
    return <String, Object?>{'scheduled': available};
  }

  @override
  Future<Map<String, Object?>> notificationPermissionStatus() async =>
      <String, Object?>{'granted': notificationsGranted};

  @override
  Future<Map<String, Object?>> requestNotificationPermission() async {
    permissionRequests++;
    notificationsGranted = true;
    return <String, Object?>{'granted': true, 'requested': true};
  }

  @override
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  }) async {
    foregroundSyncs.add(<String, Object?>{
      'active_count': activeCount,
      'percent': percent,
      'labels': labels,
    });
    return <String, Object?>{'running': activeCount > 0};
  }

  @override
  Future<Map<String, Object?>> foregroundDownloadServiceStatus() async =>
      const <String, Object?>{'running': false};

  @override
  Future<String?> consumeLaunchDestination() async {
    final value = launchDestination;
    launchDestination = null;
    return value;
  }

  @override
  Future<bool> hasSecret(String ref) async => false;
  @override
  Future<HostPlayWebLoginResult> playLaunchWebLogin() async =>
      const HostPlayWebLoginResult(ok: false);
  @override
  Future<Map<String, Object?>> playProbeAnonymous() async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> playReset() async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> playStatus() async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> rootListModules() async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> installPreferences() async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> shizukuStatus() async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> shizukuRequestPermission() async =>
      const <String, Object?>{};
}

RuntimeTaskSnapshot _task({
  required String id,
  required String packageId,
  String status = 'running',
  int? current,
  int? total,
}) {
  return RuntimeTaskSnapshot(
    taskId: id,
    packageId: packageId,
    status: status,
    phase: const RuntimeTaskPhase(category: 'download', reason: null),
    progress: current == null
        ? null
        : RuntimeTaskProgress(unit: 'byte', current: current, total: total),
    capabilities: const RuntimeTaskCapabilities(
      cancel: true,
      pause: false,
      resume: false,
      retry: false,
    ),
    currentDiagnostic: null,
    downloadedFile: null,
    updatedAt: 1,
  );
}

class _TasksAdapter extends FakeGetterAdapter {
  List<RuntimeTaskSnapshot> tasks = <RuntimeTaskSnapshot>[];

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => tasks;

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() =>
      const Stream<RuntimeNotificationEnvelope>.empty();
}

Future<void> _pumpSection(WidgetTester tester, _BackgroundHost host) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ListView(
          children: <Widget>[BackgroundSettingsSection(hostBridge: host)],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('HostBridgeClient background methods', () {
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'backgroundCheck.consumeLaunchDestination':
                return jsonEncode(<String, Object?>{'destination': 'tasks'});
              case 'backgroundCheck.runNow':
                return jsonEncode(<String, Object?>{'scheduled': true});
              default:
                return jsonEncode(<String, Object?>{'enabled': true});
            }
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, null);
    });

    test(
      'sends background, notification and foreground-service calls',
      () async {
        const client = MethodChannelHostBridgeClient();
        expect((await client.backgroundCheckConfig())['enabled'], isTrue);
        await client.setBackgroundCheckConfig(
          enabled: false,
          intervalHours: 6,
          wifiOnly: true,
        );
        expect((await client.runBackgroundCheckNow())['scheduled'], isTrue);
        await client.notificationPermissionStatus();
        await client.requestNotificationPermission();
        await client.syncForegroundDownloadService(
          activeCount: 2,
          percent: 40,
          labels: <String>['a', 'b'],
        );
        await client.foregroundDownloadServiceStatus();
        expect(await client.consumeLaunchDestination(), 'tasks');

        expect(calls.map((c) => c.method), <String>[
          'backgroundCheck.config',
          'backgroundCheck.setConfig',
          'backgroundCheck.runNow',
          'notifications.permissionStatus',
          'notifications.requestPermission',
          'foregroundService.sync',
          'foregroundService.status',
          'backgroundCheck.consumeLaunchDestination',
        ]);
        expect(calls[1].arguments, <String, Object?>{
          'enabled': false,
          'interval_hours': 6,
          'wifi_only': true,
        });
        expect(calls[5].arguments, <String, Object?>{
          'active_count': 2,
          'percent': 40,
          'labels': <String>['a', 'b'],
        });
      },
    );

    test('missing host bridge degrades without throwing', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, null);
      const client = MethodChannelHostBridgeClient();
      final config = await client.backgroundCheckConfig();
      expect(config['error_code'], 'unavailable');
      expect(BackgroundCheckSettings.fromJson(config).available, isFalse);
      expect(await client.consumeLaunchDestination(), isNull);
      final sync = await client.syncForegroundDownloadService(activeCount: 1);
      expect(sync['error_code'], 'unavailable');
    });
  });

  group('Background & notifications settings', () {
    test('parses host config', () {
      final settings = BackgroundCheckSettings.fromJson(<String, Object?>{
        'enabled': false,
        'interval_hours': 12,
        'wifi_only': true,
        'notifications': <String, Object?>{
          'granted': false,
          'can_request': true,
        },
      });
      expect(settings.available, isTrue);
      expect(settings.enabled, isFalse);
      expect(settings.intervalHours, 12);
      expect(settings.wifiOnly, isTrue);
      expect(settings.notificationsGranted, isFalse);
      expect(settings.canRequestNotifications, isTrue);
    });

    testWidgets('toggles, interval, run now and permission grant are live', (
      tester,
    ) async {
      final host = _BackgroundHost(notificationsGranted: false);
      await _pumpSection(tester, host);

      expect(find.byKey(AppKeys.backgroundSettings), findsOneWidget);
      expect(find.text('Last check: 2 updates in 4 apps'), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(AppKeys.backgroundChecksSwitch))
            .value,
        isTrue,
      );

      await tester.tap(find.byKey(AppKeys.backgroundChecksSwitch));
      await tester.pumpAndSettle();
      expect(host.enabled, isFalse);
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(AppKeys.backgroundWifiOnlySwitch),
            )
            .onChanged,
        isNull,
      );

      await tester.tap(find.byKey(AppKeys.backgroundChecksSwitch));
      await tester.pumpAndSettle();
      expect(host.enabled, isTrue);

      await tester.tap(find.byKey(AppKeys.backgroundIntervalDropdown));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every 6 hours').last);
      await tester.pumpAndSettle();
      expect(host.intervalHours, 6);

      await tester.tap(find.byKey(AppKeys.backgroundWifiOnlySwitch));
      await tester.pumpAndSettle();
      expect(host.wifiOnly, isTrue);

      await tester.tap(find.byKey(AppKeys.backgroundChargingOnlySwitch));
      await tester.pumpAndSettle();
      expect(host.chargingOnly, isTrue);

      await tester.tap(find.byKey(AppKeys.notifyUpdatesSwitch));
      await tester.pumpAndSettle();
      expect(host.notifyUpdates, isFalse);

      expect(find.byKey(AppKeys.notificationPermissionGrant), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.notificationPermissionGrant));
      await tester.pumpAndSettle();
      expect(host.permissionRequests, 1);
      expect(find.byKey(AppKeys.notificationPermissionGrant), findsNothing);

      await tester.ensureVisible(find.byKey(AppKeys.backgroundRunNow));
      await tester.tap(find.byKey(AppKeys.backgroundRunNow));
      await tester.pumpAndSettle();
      expect(host.runNowCalls, 1);
    });

    testWidgets('shows unavailable note off Android', (tester) async {
      await _pumpSection(tester, _BackgroundHost(available: false));
      expect(find.byKey(AppKeys.backgroundSettings), findsNothing);
      expect(
        find.text(
          'Periodic background checks and notifications are available on Android.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('settings page hosts the background section', (tester) async {
      final host = _BackgroundHost();
      await tester.pumpWidget(UpgradeAllApp(hostBridge: host));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openSettings));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.settingsBackgroundRow),
        200,
        scrollable: find.descendant(
          of: find.byKey(AppKeys.settingsShell),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byKey(AppKeys.settingsBackgroundRow));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.backgroundSettingsRoute), findsOneWidget);
      expect(find.byKey(AppKeys.backgroundChecksSwitch), findsOneWidget);
      expect(find.text('Preview'), findsNothing);
    });
  });

  group('Tasks foreground service lifecycle', () {
    test(
      'starts, updates and stops the foreground service with tasks',
      () async {
        final adapter = _TasksAdapter();
        final host = _BackgroundHost();
        final store = RuntimeTasksStore(adapter, hostBridge: host);

        await store.refresh();
        await store.foregroundSyncDone;
        expect(host.foregroundSyncs, <Map<String, Object?>>[
          <String, Object?>{
            'active_count': 0,
            'percent': null,
            'labels': <String>[],
          },
        ]);

        adapter.tasks = <RuntimeTaskSnapshot>[
          _task(
            id: 't1',
            packageId: 'android/org.fdroid.fdroid',
            current: 25,
            total: 100,
          ),
          _task(
            id: 't2',
            packageId: 'android/com.example.app',
            current: 75,
            total: 100,
          ),
        ];
        await store.refresh();
        await store.refresh(); // unchanged state is not re-sent
        await store.foregroundSyncDone;
        expect(host.foregroundSyncs.length, 2);
        expect(host.foregroundSyncs.last, <String, Object?>{
          'active_count': 2,
          'percent': 50,
          'labels': <String>['org.fdroid.fdroid', 'com.example.app'],
        });

        adapter.tasks = <RuntimeTaskSnapshot>[
          _task(
            id: 't1',
            packageId: 'android/org.fdroid.fdroid',
            status: 'completed',
            current: 100,
            total: 100,
          ),
          _task(
            id: 't2',
            packageId: 'android/com.example.app',
            current: 90,
            total: 100,
          ),
        ];
        await store.refresh();
        await store.foregroundSyncDone;
        expect(host.foregroundSyncs.last['active_count'], 1);
        expect(host.foregroundSyncs.last['percent'], 90);

        adapter.tasks = <RuntimeTaskSnapshot>[
          _task(
            id: 't2',
            packageId: 'android/com.example.app',
            status: 'failed',
          ),
        ];
        await store.refresh();
        await store.foregroundSyncDone;
        expect(host.foregroundSyncs.last['active_count'], 0);
        store.dispose();
      },
    );

    test('unknown progress reports an indeterminate percentage', () async {
      final adapter = _TasksAdapter()
        ..tasks = <RuntimeTaskSnapshot>[
          _task(id: 't1', packageId: 'android/a', current: 5),
        ];
      final host = _BackgroundHost();
      final store = RuntimeTasksStore(adapter, hostBridge: host);
      await store.refresh();
      await store.foregroundSyncDone;
      expect(host.foregroundSyncs.single['percent'], isNull);
      expect(host.foregroundSyncs.single['active_count'], 1);
      store.dispose();
    });

    test('store without a host bridge never calls the service', () async {
      final store = RuntimeTasksStore(_TasksAdapter());
      await store.refresh();
      await store.foregroundSyncDone;
      expect(store.loaded, isTrue);
      store.dispose();
    });

    testWidgets('app wires its host bridge into the tasks store', (
      tester,
    ) async {
      final adapter = _TasksAdapter()
        ..tasks = <RuntimeTaskSnapshot>[
          _task(id: 't1', packageId: 'android/a', current: 1, total: 4),
        ];
      final host = _BackgroundHost()..launchDestination = 'tasks';
      await tester.pumpWidget(UpgradeAllApp(getter: adapter, hostBridge: host));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(host.foregroundSyncs, isNotEmpty);
      expect(host.foregroundSyncs.first['active_count'], 1);
      expect(host.foregroundSyncs.first['percent'], 25);
    });
  });
}
