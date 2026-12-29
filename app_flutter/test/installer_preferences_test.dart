import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/data/task_install.dart';
import 'package:upgradeall/features/settings/installation_settings_section.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/main.dart';
import 'package:upgradeall/shared/widgets.dart';

class _Host implements HostBridgeClient {
  _Host({
    this.installerMethod = 'system',
    this.shizuku = const <String, Object?>{
      'state': 'not_installed',
      'ready': false,
      'message': 'Shizuku is not installed.',
    },
    this.rootAvailable = false,
    this.installResult,
  });

  String installerMethod;
  bool autoDelete = false;
  Map<String, Object?> shizuku;
  bool rootAvailable;
  Map<String, Object?>? installResult;
  final List<String> calls = <String>[];

  Map<String, Object?> _prefs() => <String, Object?>{
    'installer_method': installerMethod,
    'auto_delete_staged_artifact': autoDelete,
  };

  Map<String, Object?> _install(String installer) =>
      installResult ??
      <String, Object?>{'installer': installer, 'status': 'success'};

  @override
  Future<Map<String, Object?>> installPreferences() async {
    calls.add('install.preferences');
    return _prefs();
  }

  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) async {
    calls.add('install.setPreferences');
    if (installerMethod != null) this.installerMethod = installerMethod;
    if (autoDeleteStagedArtifact != null) {
      autoDelete = autoDeleteStagedArtifact;
    }
    return _prefs();
  }

  @override
  Future<Map<String, Object?>> shizukuStatus() async {
    calls.add('shizuku.status');
    return shizuku;
  }

  @override
  Future<Map<String, Object?>> shizukuRequestPermission() async {
    calls.add('shizuku.requestPermission');
    shizuku = const <String, Object?>{
      'state': 'ready',
      'ready': true,
      'message': 'Shizuku is ready',
    };
    return shizuku;
  }

  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) async =>
      <String, Object?>{'root': rootAvailable, 'detected': rootAvailable};

  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.apkSession');
    return _install('package_installer');
  }

  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.rootApk');
    return _install('root_apk');
  }

  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.shizukuApk');
    return _install('shizuku_apk');
  }

  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) async {
    calls.add('install.magiskModule');
    return _install('magisk_module');
  }

  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'success'};

  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'handed_off'};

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
  Future<Map<String, Object?>> rootListModules() async =>
      const <String, Object?>{};

  @override
  Future<Map<String, Object?>> backgroundCheckConfig() async =>
      const <String, Object?>{'ok': false, 'error_code': 'unavailable'};
  @override
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  }) => backgroundCheckConfig();
  @override
  Future<Map<String, Object?>> runBackgroundCheckNow() async =>
      const <String, Object?>{'scheduled': false};
  @override
  Future<Map<String, Object?>> notificationPermissionStatus() async =>
      const <String, Object?>{'granted': true};
  @override
  Future<Map<String, Object?>> requestNotificationPermission() =>
      notificationPermissionStatus();
  @override
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  }) async => <String, Object?>{'running': activeCount > 0};
  @override
  Future<Map<String, Object?>> foregroundDownloadServiceStatus() async =>
      const <String, Object?>{'running': false};
  @override
  Future<String?> consumeLaunchDestination() async => null;
}

Map<String, Object?> _taskJson(String kind) => <String, Object?>{
  'task_id': kind == 'magisk_module' ? 'task-magisk' : 'task-apk',
  'package_id': 'android/org.fdroid.fdroid',
  'status': 'running',
  'phase': <String, Object?>{
    'category': 'waiting_user',
    'reason': 'install_handoff',
  },
  'progress': null,
  'capabilities': <String, Object?>{
    'cancel': true,
    'pause': false,
    'resume': false,
    'retry': false,
  },
  'current_diagnostic': null,
  'downloaded_file': <String, Object?>{
    'file_name': 'F-Droid.apk',
    'local_path': '/data/getter/downloads/task-apk/F-Droid.apk',
    'size_bytes': 12,
    'sha256': 'abc',
  },
  'updated_at': 3,
};

class _Getter extends FakeGetterAdapter implements RuntimeOperationInvoker {
  _Getter({this.kind = 'android_apk'});

  final String kind;
  final List<Map<String, Object?>> installResults = <Map<String, Object?>>[];

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => <RuntimeTaskSnapshot>[
    RuntimeTaskSnapshot.fromJson(_taskJson(kind)),
  ];

  @override
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) async {
    if (operation == 'task_prepare_install') {
      final magisk = kind == 'magisk_module';
      return <String, Object?>{
        'task_id': payload['task_id'],
        'package_id': 'pkg',
        'package_version': '1.0',
        'request': <String, Object?>{
          'kind': kind,
          'target': <String, Object?>{
            'kind': magisk ? 'magisk_module' : 'android',
            'package_name': 'org.fdroid.fdroid',
          },
          'artifact': <String, Object?>{
            'path': magisk ? '/d/task/m.zip' : '/d/task-apk/F-Droid.apk',
          },
        },
      };
    }
    if (operation == 'task_install_result') {
      installResults.add(payload);
      return _taskJson(kind);
    }
    throw UnsupportedError(operation);
  }
}

Future<void> _openTasks(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byKey(AppKeys.shellNavigation),
      matching: find.byKey(AppKeys.openDownloads),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('installer preferences', () {
    test('parses current and legacy installer names', () {
      expect(InstallerMethod.parse('root'), InstallerMethod.root);
      expect(InstallerMethod.parse('Shizuku'), InstallerMethod.shizuku);
      expect(InstallerMethod.parse('System'), InstallerMethod.system);
      expect(InstallerMethod.parse(null), InstallerMethod.system);
      expect(InstallerMethod.parse('weird'), InstallerMethod.system);
      final prefs = InstallPreferences.fromJson(<String, Object?>{
        'installer_method': 'Root',
        'auto_delete_staged_artifact': true,
      });
      expect(prefs.installerMethod, InstallerMethod.root);
      expect(prefs.autoDeleteStagedArtifact, isTrue);
      expect(
        InstallPreferences.fromJson(
          const <String, Object?>{},
        ).autoDeleteStagedArtifact,
        isFalse,
      );
    });

    test('method channel client sends preference and Shizuku calls', () async {
      const channel = MethodChannel('net.xzos.upgradeall/host_bridge');
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return '{"installer_method":"root","state":"ready"}';
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });
      const client = MethodChannelHostBridgeClient();
      await client.installPreferences();
      await client.setInstallPreferences(
        installerMethod: 'root',
        autoDeleteStagedArtifact: true,
      );
      await client.shizukuStatus();
      await client.shizukuRequestPermission();
      await client.installRootApk(apkPaths: <String>['/a.apk'], taskId: 't');
      await client.installShizukuApk(apkPaths: <String>['/a.apk']);
      expect(calls.map((c) => c.method), <String>[
        'install.preferences',
        'install.setPreferences',
        'shizuku.status',
        'shizuku.requestPermission',
        'install.rootApk',
        'install.shizukuApk',
      ]);
      expect(calls[1].arguments, <String, Object?>{
        'installer_method': 'root',
        'auto_delete_staged_artifact': true,
      });
      expect(calls[4].arguments, <String, Object?>{
        'apk_paths': <String>['/a.apk'],
        'task_id': 't',
      });
    });
  });

  group('Settings installation section', () {
    testWidgets('shows preferences, badges and persists changes', (
      tester,
    ) async {
      final host = _Host(
        shizuku: const <String, Object?>{
          'state': 'permission_required',
          'ready': false,
          'message': 'Shizuku is running; grant permission.',
        },
        rootAvailable: true,
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: <Widget>[InstallationSettingsSection(hostBridge: host)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.installationSettings), findsOneWidget);
      expect(
        tester
            .widget<StatusBadge>(find.byKey(AppKeys.shizukuStatusBadge))
            .label,
        'Permission needed',
      );
      expect(
        tester.widget<StatusBadge>(find.byKey(AppKeys.rootStatusBadge)).label,
        'Available',
      );
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(AppKeys.autoDeleteStagedSwitch))
            .value,
        isFalse,
      );

      await tester.tap(
        find.descendant(
          of: find.byKey(AppKeys.installerMethodTile),
          matching: find.text('Shizuku'),
        ),
      );
      await tester.pumpAndSettle();
      expect(host.installerMethod, 'shizuku');
      expect(find.byKey(AppKeys.installerWarning), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.shizukuRequestPermission));
      await tester.pumpAndSettle();
      expect(host.calls, contains('shizuku.requestPermission'));
      expect(
        tester
            .widget<StatusBadge>(find.byKey(AppKeys.shizukuStatusBadge))
            .label,
        'Ready',
      );
      expect(find.byKey(AppKeys.installerWarning), findsNothing);

      await tester.tap(find.byKey(AppKeys.autoDeleteStagedSwitch));
      await tester.pumpAndSettle();
      expect(host.autoDelete, isTrue);
    });

    testWidgets('warns when root installer is selected without root', (
      tester,
    ) async {
      final host = _Host(installerMethod: 'root');
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: <Widget>[InstallationSettingsSection(hostBridge: host)],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.installerWarning), findsOneWidget);
      expect(
        find.textContaining('root access is not available'),
        findsOneWidget,
      );
    });
  });

  group('Tasks install routing', () {
    for (final (method, expected) in <(String, String)>[
      ('system', 'install.apkSession'),
      ('shizuku', 'install.shizukuApk'),
      ('root', 'install.rootApk'),
    ]) {
      testWidgets('routes APK install to $method installer', (tester) async {
        final getter = _Getter();
        final host = _Host(installerMethod: method);
        await tester.pumpWidget(
          UpgradeAllApp(getter: getter, hostBridge: host),
        );
        await tester.pumpAndSettle();
        await _openTasks(tester);
        await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
        await tester.pumpAndSettle();
        expect(
          host.calls.where(
            (c) => c.startsWith('install.') && c != 'install.preferences',
          ),
          <String>[expected],
        );
        expect(getter.installResults.single['status'], 'succeeded');
      });
    }

    testWidgets('Shizuku unavailable reports a clear failure', (tester) async {
      final getter = _Getter();
      final host = _Host(
        installerMethod: 'shizuku',
        installResult: <String, Object?>{
          'installer': 'shizuku_apk',
          'status': 'failure',
          'error_code': 'shizuku_not_running',
          'message':
              'Shizuku is installed but not running. Start Shizuku and retry.',
        },
      );
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await tester.pumpAndSettle();
      await _openTasks(tester);
      await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
      await tester.pumpAndSettle();
      expect(host.calls, contains('install.shizukuApk'));
      expect(
        find.textContaining(
          'Install failed: Shizuku is installed but not running',
        ),
        findsWidgets,
      );
      expect(getter.installResults.single['status'], 'failed');
    });

    testWidgets('Magisk modules keep using the root module installer', (
      tester,
    ) async {
      final getter = _Getter(kind: 'magisk_module');
      final host = _Host(installerMethod: 'shizuku');
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await tester.pumpAndSettle();
      await _openTasks(tester);
      await tester.tap(
        find.byKey(AppKeys.taskAction('task-magisk', 'install')),
      );
      await tester.pumpAndSettle();
      expect(host.calls, contains('install.magiskModule'));
      expect(host.calls, isNot(contains('install.shizukuApk')));
    });
  });
}
