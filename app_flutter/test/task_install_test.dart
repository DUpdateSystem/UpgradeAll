import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/data/task_install.dart';
import 'package:upgradeall/features/tasks/tasks_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/main.dart';

Map<String, Object?> _taskJson({
  String taskId = 'task-apk',
  String packageId = 'android/org.fdroid.fdroid',
  String fileName = 'F-Droid.apk',
}) => <String, Object?>{
  'task_id': taskId,
  'package_id': packageId,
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
    'file_name': fileName,
    'local_path': '/data/getter/downloads/$taskId/$fileName',
    'size_bytes': 12,
    'sha256': 'abc',
  },
  'updated_at': 3,
};

class _InstallGetter extends FakeGetterAdapter
    implements RuntimeOperationInvoker {
  _InstallGetter({
    this.kind = 'android_apk',
    this.requireUnverifiedNonHttpsConfirmation = false,
  });

  final String kind;
  final bool requireUnverifiedNonHttpsConfirmation;
  final List<String> operations = <String>[];
  final List<Map<String, Object?>> preparePayloads = <Map<String, Object?>>[];
  final List<Map<String, Object?>> installResults = <Map<String, Object?>>[];

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => <RuntimeTaskSnapshot>[
    RuntimeTaskSnapshot.fromJson(
      _taskJson(
        taskId: kind == 'magisk_module' ? 'task-magisk' : 'task-apk',
        packageId: kind == 'magisk_module'
            ? 'android/github/RikkaApps/Sui/magisk/zygisk-sui'
            : 'android/org.fdroid.fdroid',
        fileName: kind == 'magisk_module' ? 'sui.zip' : 'F-Droid.apk',
      ),
    ),
  ];

  @override
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) async {
    operations.add(operation);
    if (operation == 'task_prepare_install') {
      preparePayloads.add(payload);
      if (requireUnverifiedNonHttpsConfirmation &&
          payload['confirm_unverified_non_https'] != true) {
        throw const GetterBridgeException(
          GetterError(
            code: 'installer.unverified_non_https_confirmation_required',
            message: 'runtime task requires confirmation',
          ),
        );
      }
      final taskId = payload['task_id']! as String;
      final magisk = kind == 'magisk_module';
      return <String, Object?>{
        'format': 'getter-platform-install-handoff',
        'version': 1,
        'task_id': taskId,
        'package_id': 'pkg',
        'repository_id': 'repo',
        'package_version': '1.0',
        'request': <String, Object?>{
          'kind': kind,
          'target': magisk
              ? <String, Object?>{
                  'kind': 'magisk_module',
                  'module_id': 'zygisk-sui',
                }
              : <String, Object?>{
                  'kind': 'android',
                  'package_name': 'org.fdroid.fdroid',
                },
          'artifact': <String, Object?>{
            'name': 'artifact',
            'path': magisk
                ? '/data/getter/downloads/$taskId/sui.zip'
                : '/data/getter/downloads/$taskId/F-Droid.apk',
            'sha256': 'abc',
            'status': 'downloaded',
          },
        },
      };
    }
    if (operation == 'task_install_result') {
      installResults.add(payload);
      return _taskJson();
    }
    throw UnsupportedError(operation);
  }
}

class _RecordingHostBridge implements HostBridgeClient {
  _RecordingHostBridge({this.installStatus = 'success'});

  final String installStatus;
  String installerMethod = 'system';
  final List<String> calls = <String>[];
  Map<String, Object?>? lastArgs;

  Map<String, Object?> _result(String installer, String status) =>
      <String, Object?>{
        'format': 'upgradeall-install-result',
        'installer': installer,
        'status': status,
        'ok': status == 'success',
        'message': status == 'success' ? null : 'INSTALL_FAILED_TEST',
      };

  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.apkSession');
    lastArgs = <String, Object?>{
      'apk_paths': apkPaths,
      'task_id': taskId,
      'package_name': packageName,
    };
    return _result('package_installer', installStatus);
  }

  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) async {
    calls.add('install.magiskModule');
    lastArgs = <String, Object?>{'zip_path': zipPath, 'task_id': taskId};
    return _result('magisk_module', installStatus);
  }

  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) async {
    calls.add('install.exportSaf');
    lastArgs = <String, Object?>{'path': path, 'suggested_name': suggestedName};
    return _result('saf_export', 'success');
  }

  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) async {
    calls.add('install.openExternal');
    return _result('external_open', 'handed_off');
  }

  Map<String, Object?> _apkResult(
    String installer,
    List<String> apkPaths,
    String? taskId,
    String? packageName,
  ) {
    lastArgs = <String, Object?>{
      'apk_paths': apkPaths,
      'task_id': taskId,
      'package_name': packageName,
    };
    return _result(installer, installStatus);
  }

  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.rootApk');
    return _apkResult('root_apk', apkPaths, taskId, packageName);
  }

  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.shizukuApk');
    return _apkResult('shizuku_apk', apkPaths, taskId, packageName);
  }

  @override
  Future<Map<String, Object?>> installPreferences() async {
    calls.add('install.preferences');
    return <String, Object?>{
      'installer_method': installerMethod,
      'auto_delete_staged_artifact': false,
    };
  }

  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) async {
    if (installerMethod != null) this.installerMethod = installerMethod;
    return installPreferences();
  }

  @override
  Future<Map<String, Object?>> shizukuStatus() async => const <String, Object?>{
    'state': 'ready',
    'ready': true,
  };

  @override
  Future<Map<String, Object?>> shizukuRequestPermission() async =>
      shizukuStatus();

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

class _FailingPrepareGateway implements TaskInstallGateway {
  @override
  Future<TaskInstallHandoff> prepareTaskInstall(
    String taskId, {
    bool confirmUnverifiedNonHttps = false,
  }) async {
    throw const GetterBridgeException(
      GetterError(
        code: 'installer.task_plan_missing',
        message: 'runtime task has no sealed Android APK install plan',
      ),
    );
  }

  @override
  Future<RuntimeTaskSnapshot> recordTaskInstallResult(
    String taskId,
    String status, {
    String? message,
  }) async {
    return RuntimeTaskSnapshot.fromJson(_taskJson(taskId: taskId));
  }
}

class _ErrorPrepareGateway implements TaskInstallGateway {
  _ErrorPrepareGateway(this.code);

  final String code;

  @override
  Future<TaskInstallHandoff> prepareTaskInstall(
    String taskId, {
    bool confirmUnverifiedNonHttps = false,
  }) async {
    throw GetterBridgeException(GetterError(code: code, message: 'rejected'));
  }

  @override
  Future<RuntimeTaskSnapshot> recordTaskInstallResult(
    String taskId,
    String status, {
    String? message,
  }) async {
    return RuntimeTaskSnapshot.fromJson(_taskJson(taskId: taskId));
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

class _PermissionHost extends _RecordingHostBridge
    implements InstallPermissionHost {
  bool allowed = false;
  bool canOpenSettings = true;

  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async {
    calls.add('install.apkSession');
    if (!allowed) {
      return <String, Object?>{
        'status': 'failure',
        'installer': 'package_installer',
        'message': 'Allow UpgradeAll to install unknown apps, then retry.',
        'error_code': 'install_permission_required',
      };
    }
    return _result('package_installer', 'success');
  }

  @override
  Future<bool> openInstallPermissionSettings() async {
    calls.add('install.openPermissionSettings');
    return canOpenSettings;
  }

  @override
  Future<bool> canInstallPackages() async => allowed;
}

class _VerifyingHost extends _RecordingHostBridge
    implements ArtifactVerificationHost {
  String? rejectWith;
  final List<Map<String, String?>> checks = <Map<String, String?>>[];

  @override
  Future<Map<String, Object?>> verifyArtifactForExport({
    required String path,
    String? sha256,
    String? packageName,
  }) async {
    checks.add(<String, String?>{
      'path': path,
      'sha256': sha256,
      'package_name': packageName,
    });
    if (rejectWith != null) {
      return <String, Object?>{
        'status': 'failure',
        'installer': 'export_check',
        'error_code': rejectWith,
      };
    }
    return <String, Object?>{'status': 'success', 'installer': 'export_check'};
  }
}

class _NoPlanGetter extends _InstallGetter {
  @override
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) async {
    if (operation == 'task_prepare_install') {
      throw const GetterBridgeException(
        GetterError(code: 'installer.task_plan_missing', message: 'no plan'),
      );
    }
    return super.invokeRuntimeOperation(operation, payload: payload);
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => <RuntimeTaskSnapshot>[
    RuntimeTaskSnapshot.fromJson(_taskJson(fileName: 'notes.tar.gz')),
  ];
}

class _RejectingGetter extends _InstallGetter {
  _RejectingGetter(this.code);

  final String code;

  @override
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) async {
    if (operation == 'task_prepare_install') {
      throw GetterBridgeException(GetterError(code: code, message: 'rejected'));
    }
    return super.invokeRuntimeOperation(operation, payload: payload);
  }
}

Future<void> _chooseMore(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install-more')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _leaveAndReturn(WidgetTester tester) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MethodChannelHostBridgeClient install methods', () {
    const channel = MethodChannel('net.xzos.upgradeall/host_bridge');
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return '{"status":"success","installer":"package_installer"}';
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('sends install method names and arguments', () async {
      const client = MethodChannelHostBridgeClient();
      final apk = await client.installApkSession(
        apkPaths: <String>['/a.apk'],
        taskId: 't1',
        packageName: 'org.example',
      );
      expect(apk['status'], 'success');
      await client.installMagiskModule(zipPath: '/m.zip', taskId: 't2');
      await client.installExportSaf(path: '/a.apk', suggestedName: 'a.apk');
      await client.installOpenExternal(path: '/a.apk');

      expect(calls.map((c) => c.method), <String>[
        'install.apkSession',
        'install.magiskModule',
        'install.exportSaf',
        'install.openExternal',
      ]);
      expect(calls[0].arguments, <String, Object?>{
        'apk_paths': <String>['/a.apk'],
        'task_id': 't1',
        'package_name': 'org.example',
      });
      expect(calls[1].arguments, <String, Object?>{
        'zip_path': '/m.zip',
        'task_id': 't2',
      });
      expect(calls[2].arguments, <String, Object?>{
        'path': '/a.apk',
        'suggested_name': 'a.apk',
      });
    });

    test('missing plugin degrades to unavailable', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
      const client = MethodChannelHostBridgeClient();
      final result = await client.installApkSession(apkPaths: <String>['/a']);
      expect(result['ok'], false);
      expect(result['error_code'], 'unavailable');
    });
  });

  group('TaskInstallHandoff', () {
    test('parses magisk module handoff with task id', () {
      final handoff = TaskInstallHandoff.fromJson(<String, Object?>{
        'task_id': 'task-9',
        'package_id': 'p',
        'package_version': '2',
        'request': <String, Object?>{
          'kind': 'magisk_module',
          'target': <String, Object?>{
            'kind': 'magisk_module',
            'module_id': 'm',
          },
          'artifact': <String, Object?>{'path': '/d/m.zip'},
        },
      });
      expect(handoff.kind, TaskInstallKind.magiskModule);
      expect(handoff.taskId, 'task-9');
      expect(handoff.targetName, 'm');
      expect(handoff.artifactFileName, 'm.zip');
    });

    test('maps platform statuses to getter results', () {
      expect(
        PlatformInstallResult.fromJson(<String, Object?>{
          'status': 'success',
        }).getterStatus,
        'succeeded',
      );
      expect(
        PlatformInstallResult.fromJson(<String, Object?>{
          'status': 'aborted',
        }).getterStatus,
        'canceled',
      );
      expect(
        PlatformInstallResult.fromJson(<String, Object?>{
          'status': 'failure',
        }).getterStatus,
        'failed',
      );
      expect(
        PlatformInstallResult.fromJson(<String, Object?>{
          'status': 'handed_off',
        }).getterStatus,
        isNull,
      );
    });
  });

  testWidgets('Install on an APK task runs the PackageInstaller session', (
    tester,
  ) async {
    final getter = _InstallGetter();
    final host = _RecordingHostBridge();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);

    final install = find.byKey(AppKeys.taskAction('task-apk', 'install'));
    expect(install, findsOneWidget);
    await tester.tap(install);
    await tester.pumpAndSettle();

    expect(host.calls, <String>['install.preferences', 'install.apkSession']);
    expect(host.lastArgs!['apk_paths'], <String>[
      '/data/getter/downloads/task-apk/F-Droid.apk',
    ]);
    expect(host.lastArgs!['package_name'], 'org.fdroid.fdroid');
    expect(getter.installResults.single['status'], 'succeeded');
    expect(find.text('Installed successfully.'), findsWidgets);
  });

  testWidgets('Install on a Magisk task runs the root module installer', (
    tester,
  ) async {
    final getter = _InstallGetter(kind: 'magisk_module');
    final host = _RecordingHostBridge();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);

    await tester.tap(find.byKey(AppKeys.taskAction('task-magisk', 'install')));
    await tester.pumpAndSettle();

    expect(host.calls, <String>['install.magiskModule']);
    expect(
      host.lastArgs!['zip_path'],
      '/data/getter/downloads/task-magisk/sui.zip',
    );
    expect(getter.installResults.single['status'], 'succeeded');
    expect(
      find.text('Module installed. Restart your device to activate it.'),
      findsWidgets,
    );
  });

  testWidgets('failed install reports failure and shows the reason', (
    tester,
  ) async {
    final getter = _InstallGetter();
    final host = _RecordingHostBridge(installStatus: 'failure');
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);

    await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
    await tester.pumpAndSettle();

    expect(getter.installResults.single['status'], 'failed');
    expect(find.text('Install failed: INSTALL_FAILED_TEST'), findsWidgets);
  });

  testWidgets('Save to… exports through SAF without changing getter', (
    tester,
  ) async {
    final getter = _InstallGetter();
    final host = _RecordingHostBridge();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);

    await tester.tap(
      find.byKey(AppKeys.taskAction('task-apk', 'install-more')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save to…'));
    await tester.pumpAndSettle();

    expect(host.calls, <String>['install.exportSaf']);
    expect(getter.installResults, isEmpty);
    expect(find.text('Saved to the chosen location.'), findsWidgets);
  });

  testWidgets(
    'Files without an install plan can be saved; opening them elsewhere needs confirmation',
    (tester) async {
      final getter = _InstallGetter();
      final host = _RecordingHostBridge();
      final coordinator = TaskInstallCoordinator(
        gateway: _FailingPrepareGateway(),
        hostBridge: host,
      );
      final task = RuntimeTaskSnapshot.fromJson(_taskJson());

      final saved = await coordinator.run(task, InstallAction.exportSaf);
      expect(saved.succeeded, isTrue);
      expect(host.calls, <String>['install.exportSaf']);
      expect(
        host.lastArgs!['path'],
        '/data/getter/downloads/task-apk/F-Droid.apk',
      );

      // Getter has no sealed plan, so it cannot vouch for the file: opening it
      // elsewhere needs the user's confirmation first.
      final opened = await coordinator.run(task, InstallAction.openExternal);
      expect(opened.requiresOpenWithoutPlanConfirmation, isTrue);
      expect(opened.requiresUnverifiedNonHttpsConfirmation, isFalse);
      expect(host.calls, <String>['install.exportSaf']);

      final openedConfirmed = await coordinator.run(
        task,
        InstallAction.openExternal,
        confirmUnverifiedNonHttps: true,
      );
      expect(openedConfirmed.status, 'handed_off');
      expect(host.calls, <String>['install.exportSaf', 'install.openExternal']);

      // Install still requires getter task_prepare_install and preserves its error code.
      final failedInstall = await coordinator.run(task, InstallAction.install);
      expect(failedInstall.status, 'failure');
      expect(failedInstall.errorCode, 'installer.task_plan_missing');
      expect(
        describeInstallResult(failedInstall, InstallAction.install),
        'This download cannot be installed directly. Use “Open with another app” or “Save to…”.',
      );
      expect(
        describeInstallResult(failedInstall, InstallAction.install),
        isNot(contains('GetterBridgeException')),
      );
      expect(getter.operations, isEmpty);
    },
  );

  test(
    'Open with another app is blocked when getter rejects the file',
    () async {
      final host = _RecordingHostBridge();
      final coordinator = TaskInstallCoordinator(
        gateway: _ErrorPrepareGateway('artifact.sha256_mismatch'),
        hostBridge: host,
      );
      final task = RuntimeTaskSnapshot.fromJson(_taskJson());
      final opened = await coordinator.run(
        task,
        InstallAction.openExternal,
        confirmUnverifiedNonHttps: true,
      );
      expect(opened.status, 'failure');
      expect(opened.errorCode, 'artifact.sha256_mismatch');
      expect(host.calls, isEmpty);
    },
  );

  testWidgets(
    'Open with another app asks for confirmation for an unverified non-HTTPS APK',
    (tester) async {
      final getter = _InstallGetter(
        requireUnverifiedNonHttpsConfirmation: true,
      );
      final host = _RecordingHostBridge();
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await _openTasks(tester);

      Future<void> openWithAnotherApp() async {
        await tester.tap(
          find.byKey(AppKeys.taskAction('task-apk', 'install-more')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open with another app'));
        await tester.pumpAndSettle();
      }

      await openWithAnotherApp();
      expect(find.text('Confirm unverified installation'), findsOneWidget);
      expect(host.calls, isEmpty);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(host.calls, isEmpty);
      expect(find.text('Opening cancelled.'), findsWidgets);

      await openWithAnotherApp();
      expect(find.text('Confirm unverified installation'), findsOneWidget);
      await tester.tap(find.text('Install anyway'));
      await tester.pumpAndSettle();
      expect(
        getter.preparePayloads.last['confirm_unverified_non_https'],
        isTrue,
      );
      expect(host.calls, <String>['install.openExternal']);
      expect(getter.installResults, isEmpty);
    },
  );

  testWidgets(
    'Open with another app proceeds without a prompt when getter allows it',
    (tester) async {
      final getter = _InstallGetter();
      final host = _RecordingHostBridge();
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await _openTasks(tester);
      await tester.tap(
        find.byKey(AppKeys.taskAction('task-apk', 'install-more')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open with another app'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm unverified installation'), findsNothing);
      expect(getter.operations, contains('task_prepare_install'));
      expect(host.calls, <String>['install.openExternal']);
    },
  );

  test('describeInstallResult maps known error codes to plain messages', () {
    expect(
      describeInstallResult(
        const PlatformInstallResult(
          status: 'failure',
          installer: 'getter',
          errorCode: 'artifact.sha256_mismatch',
          message: 'GetterBridgeException: raw internal detail',
        ),
        InstallAction.install,
      ),
      'The downloaded file failed verification. Please download it again.',
    );
    expect(
      describeInstallResult(
        const PlatformInstallResult(
          status: 'failure',
          installer: 'package_installer',
          errorCode: 'package_name_mismatch',
          message: 'raw mismatch',
        ),
        InstallAction.install,
      ),
      'This APK does not match the tracked app’s package name and was blocked.',
    );
    expect(
      describeInstallResult(
        const PlatformInstallResult(
          status: 'failure',
          installer: 'getter',
          errorCode: 'handoff_failed',
          message: 'GetterBridgeException: unexpected internal error',
        ),
        InstallAction.install,
      ),
      'Install failed.',
    );
  });

  testWidgets(
    'unverified non-HTTPS APK prompts user; cancel installs nothing, confirm installs',
    (tester) async {
      // Cancel path: dialog shown, Cancel installs nothing.
      final cancelGetter = _InstallGetter(
        requireUnverifiedNonHttpsConfirmation: true,
      );
      final cancelHost = _RecordingHostBridge()..installerMethod = 'shizuku';
      await tester.pumpWidget(
        UpgradeAllApp(getter: cancelGetter, hostBridge: cancelHost),
      );
      await _openTasks(tester);

      await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
      await tester.pumpAndSettle();

      expect(find.text('Confirm unverified installation'), findsOneWidget);
      expect(cancelHost.calls, isEmpty);

      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();

      expect(cancelHost.calls, isEmpty);
      expect(cancelGetter.preparePayloads.length, 1);
      expect(cancelGetter.installResults, isEmpty);
      expect(find.text('Install cancelled.'), findsWidgets);

      // Confirm path: retries task_prepare_install with confirm_unverified_non_https=true
      // and proceeds even for silent installers (e.g. Shizuku).
      final confirmGetter = _InstallGetter(
        requireUnverifiedNonHttpsConfirmation: true,
      );
      final confirmHost = _RecordingHostBridge()..installerMethod = 'shizuku';
      await tester.pumpWidget(
        UpgradeAllApp(getter: confirmGetter, hostBridge: confirmHost),
      );
      await _openTasks(tester);

      await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
      await tester.pumpAndSettle();

      expect(find.text('Confirm unverified installation'), findsOneWidget);
      await tester.tap(find.text('Install anyway'));
      await tester.pumpAndSettle();

      expect(confirmGetter.preparePayloads.length, 2);
      expect(
        confirmGetter.preparePayloads.last['confirm_unverified_non_https'],
        isTrue,
      );
      expect(confirmHost.calls, <String>[
        'install.preferences',
        'install.shizukuApk',
      ]);
      expect(confirmGetter.installResults.single['status'], 'succeeded');
    },
  );

  test('describeInstallResult covers cancel and external open', () {
    expect(
      describeInstallResult(
        const PlatformInstallResult(
          status: 'aborted',
          installer: 'package_installer',
        ),
        InstallAction.install,
      ),
      'Install cancelled.',
    );
    expect(
      describeInstallResult(
        const PlatformInstallResult(
          status: 'handed_off',
          installer: 'external_open',
        ),
        InstallAction.openExternal,
      ),
      'Opened with another app.',
    );
  });

  testWidgets(
    'missing install permission opens settings and continues on return',
    (tester) async {
      final getter = _InstallGetter();
      final host = _PermissionHost();
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await _openTasks(tester);

      await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
      await tester.pumpAndSettle();
      expect(find.text('Allow UpgradeAll to install apps'), findsOneWidget);
      expect(getter.installResults, isEmpty);

      await tester.tap(
        find.byKey(
          AppKeys.taskAction('task-apk', 'permission-dialog-settings'),
        ),
      );
      await tester.pumpAndSettle();
      expect(host.calls, contains('install.openPermissionSettings'));

      // Returning without granting keeps the task ready for another try.
      await _leaveAndReturn(tester);
      expect(
        find.text(
          'UpgradeAll is still not allowed to install apps. You can open settings again or save the file.',
        ),
        findsOneWidget,
      );
      expect(getter.installResults, isEmpty);

      await tester.tap(
        find.byKey(AppKeys.taskAction('task-apk', 'permission-settings')),
      );
      await tester.pumpAndSettle();
      host.allowed = true;
      await _leaveAndReturn(tester);

      expect(getter.installResults.single['status'], 'succeeded');
      expect(find.text('Installed successfully.'), findsWidgets);
    },
  );

  testWidgets('declining the permission prompt leaves the task installable', (
    tester,
  ) async {
    final getter = _InstallGetter();
    final host = _PermissionHost();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);
    await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();

    expect(host.calls, isNot(contains('install.openPermissionSettings')));
    expect(getter.installResults, isEmpty);
    expect(
      find.byKey(AppKeys.taskAction('task-apk', 'install')),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.taskAction('task-apk', 'permission-settings')),
      findsOneWidget,
    );
  });

  testWidgets('permission continuation keeps the confirmation for that task', (
    tester,
  ) async {
    final getter = _InstallGetter(requireUnverifiedNonHttpsConfirmation: true);
    final host = _PermissionHost();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
    await _openTasks(tester);
    await tester.tap(find.byKey(AppKeys.taskAction('task-apk', 'install')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Install anyway'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppKeys.taskAction('task-apk', 'permission-dialog-settings')),
    );
    await tester.pumpAndSettle();
    host.allowed = true;
    await _leaveAndReturn(tester);
    expect(find.text('Confirm unverified installation'), findsNothing);
    expect(getter.installResults.single['status'], 'succeeded');
  });

  testWidgets(
    'a non-APK file without an install plan gets its own confirmation',
    (tester) async {
      final getter = _NoPlanGetter();
      final host = _RecordingHostBridge();
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await _openTasks(tester);

      await _chooseMore(tester, 'Open with another app');
      expect(find.text('Open with another app?'), findsOneWidget);
      expect(find.text('Confirm unverified installation'), findsNothing);
      expect(
        find.textContaining('was not verified as downloaded over HTTPS'),
        findsNothing,
      );
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      expect(host.calls, isEmpty);

      await _chooseMore(tester, 'Open with another app');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Open with another app'),
        ),
      );
      await tester.pumpAndSettle();
      expect(host.calls, <String>['install.openExternal']);
    },
  );

  test(
    'Magisk modules still open and save without another confirmation',
    () async {
      final getter = _InstallGetter(kind: 'magisk_module');
      final host = _VerifyingHost();
      final coordinator = TaskInstallCoordinator(
        gateway: AdapterTaskInstallGateway(getter),
        hostBridge: host,
      );
      final task = RuntimeTaskSnapshot.fromJson(
        _taskJson(taskId: 'task-magisk', fileName: 'sui.zip'),
      );
      expect(
        (await coordinator.run(task, InstallAction.openExternal)).status,
        'handed_off',
      );
      expect(
        (await coordinator.run(task, InstallAction.exportSaf)).succeeded,
        isTrue,
      );
      expect(host.calls, <String>['install.openExternal', 'install.exportSaf']);
      // The Magisk module id is never treated as an Android package name.
      expect(host.checks, isEmpty);
    },
  );

  for (final code in <String>[
    'artifact.sha256_mismatch',
    'installer.task_artifact_mismatch',
    'package_name_mismatch',
  ]) {
    testWidgets('Save to… does not save a file rejected with $code', (
      tester,
    ) async {
      final getter = _RejectingGetter(code);
      final host = _RecordingHostBridge();
      await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: host));
      await _openTasks(tester);
      await _chooseMore(tester, 'Save to…');
      expect(host.calls, isEmpty);
      expect(getter.installResults, isEmpty);
      expect(find.text('Saved to the chosen location.'), findsNothing);
    });
  }

  test(
    'Save to… checks the APK package name and still saves unverified downloads',
    () async {
      final getter = _InstallGetter(
        requireUnverifiedNonHttpsConfirmation: true,
      );
      final host = _VerifyingHost();
      final coordinator = TaskInstallCoordinator(
        gateway: AdapterTaskInstallGateway(getter),
        hostBridge: host,
      );
      final json = _taskJson();
      (json['downloaded_file']! as Map<String, Object?>)['sha256'] = 'a' * 64;
      final task = RuntimeTaskSnapshot.fromJson(json);

      host.rejectWith = 'package_name_mismatch';
      final blocked = await coordinator.run(task, InstallAction.exportSaf);
      expect(blocked.status, 'failure');
      expect(blocked.errorCode, 'package_name_mismatch');
      expect(host.calls, isEmpty);
      expect(host.checks.single['package_name'], 'org.fdroid.fdroid');
      expect(host.checks.single['sha256'], 'a' * 64);

      host.rejectWith = 'artifact.sha256_mismatch';
      final changed = await coordinator.run(task, InstallAction.exportSaf);
      expect(changed.errorCode, 'artifact.sha256_mismatch');
      expect(host.calls, isEmpty);

      host.rejectWith = null;
      final saved = await coordinator.run(task, InstallAction.exportSaf);
      expect(saved.succeeded, isTrue);
      expect(host.calls, <String>['install.exportSaf']);
      expect(getter.installResults, isEmpty);

      final noPlan = TaskInstallCoordinator(
        gateway: _FailingPrepareGateway(),
        hostBridge: host,
      );
      host.rejectWith = 'artifact.sha256_mismatch';
      expect(
        (await noPlan.run(task, InstallAction.exportSaf)).errorCode,
        'artifact.sha256_mismatch',
      );
      expect(host.calls, <String>['install.exportSaf']);
    },
  );

  test('Save to… respects a mismatch recorded on the task', () async {
    final host = _RecordingHostBridge();
    final coordinator = TaskInstallCoordinator(
      gateway: _FailingPrepareGateway(),
      hostBridge: host,
    );
    final json = _taskJson(fileName: 'module.zip');
    json['current_diagnostic'] = <String, Object?>{
      'code': 'artifact.sha256_mismatch',
      'message': 'mismatch',
      'severity': 'error',
    };
    final result = await coordinator.run(
      RuntimeTaskSnapshot.fromJson(json),
      InstallAction.exportSaf,
    );
    expect(result.errorCode, 'artifact.sha256_mismatch');
    expect(host.calls, isEmpty);
  });
}
