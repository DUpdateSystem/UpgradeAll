import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/data/data_host_client.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/features/settings/data_backup_page.dart';
import 'package:upgradeall/features/sources/sources_page.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/device_segments.dart';

const _backupId = 'db041104-5c80-450b-bcc9-c76814beae68';
const _localId = 'b2899534-5483-4aab-990e-e202c09e7d01';
const _world = 'var/lib/portage/world';
const _backup = {
  'format': 'upgradeall-getter-backup',
  'version': 1,
  'files': [
    {'path': _world, 'content': 'android/app/a'},
  ],
  'node_id_file': {
    'path': 'var/lib/getter/peer/node-id',
    'content': '$_backupId\n',
  },
};

class _ConfigRpc extends FakeGetterAdapter implements LocalGetterRpcClient {
  final applied = <Map<String, Object?>>[];
  String? previewId = _backupId;
  String nodeId = _localId;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    expect(method, 'local.settings');
    switch (params['action']) {
      case 'node_id':
        return {'node_id': nodeId, 'preview': false};
      case 'random_node_id':
        return {'node_id': _backupId, 'preview': true};
      case 'set_node_id':
        expect(params['confirm'], true);
        if (params['node_id'] == 'invalid') {
          throw const GetterRpcException(
            code: -32602,
            message: 'expected a UUIDv4 node ID',
          );
        }
        nodeId = params['node_id'] as String;
        return {'node_id': nodeId, 'preview': false};
      case 'backup':
        return _backup;
      case 'restore':
        if (params['content'] == 'garbage') {
          throw const GetterRpcException(
            code: -32602,
            message: 'The file is not a valid UpgradeAll backup.',
          );
        }
        if (params['confirm'] == false) {
          return {
            'preview': true,
            'file_count': previewId == null ? 1 : 2,
            'node_id': previewId,
          };
        }
        applied.add(params);
        return {
          'restored': [_world],
          'failed': <String, String>{},
        };
    }
    throw StateError('Unexpected settings request: $params');
  }
}

class _FakeDataHost implements DataHostClient {
  _FakeDataHost({this.available = true});

  final bool available;
  String? exported;
  String? importContent;
  WebDavSettings settings = const WebDavSettings();
  String? storedPassword;
  String? uploaded;
  String? downloadContent;
  Map<String, Object?> testResult = <String, Object?>{
    'ok': true,
    'message': 'Connected. 1 file(s) in the remote folder.',
    'files': <String>['upgradeall-backup.json'],
  };
  final Map<String, String> secrets = <String, String>{};
  List<RemoteDeviceRecord> devices = <RemoteDeviceRecord>[];

  Map<String, Object?> _unavailable() => <String, Object?>{
    'ok': false,
    'status': 'unavailable',
  };

  @override
  Future<Map<String, Object?>> exportBackupDocument({
    required String content,
    required String suggestedName,
  }) async {
    if (!available) return _unavailable();
    exported = content;
    return <String, Object?>{'ok': true, 'status': 'success'};
  }

  @override
  Future<Map<String, Object?>> importBackupDocument() async {
    if (!available) return _unavailable();
    return <String, Object?>{
      'ok': true,
      'status': 'success',
      'content': importContent,
    };
  }

  @override
  Future<WebDavSettings> webdavConfig() async =>
      available ? settings : const WebDavSettings(available: false);

  @override
  Future<WebDavSettings> setWebdavConfig({
    required String url,
    required String path,
    required String filename,
    required String username,
    String? password,
  }) async {
    if (!available) return const WebDavSettings(available: false);
    if (password != null) {
      storedPassword = password.isEmpty ? null : password;
    }
    settings = WebDavSettings(
      url: url,
      path: path,
      filename: filename,
      username: username,
      hasPassword: storedPassword != null,
    );
    return settings;
  }

  @override
  Future<Map<String, Object?>> webdavTest() async => testResult;

  @override
  Future<Map<String, Object?>> webdavUpload({
    required String content,
    String? filename,
  }) async {
    uploaded = content;
    return <String, Object?>{'ok': true, 'message': 'Backup uploaded.'};
  }

  @override
  Future<Map<String, Object?>> webdavDownload({String? filename}) async {
    final content = downloadContent;
    if (content == null) {
      return <String, Object?>{'ok': false, 'message': 'No backup named x.'};
    }
    return <String, Object?>{'ok': true, 'content': content};
  }

  @override
  Future<Map<String, Object?>> webdavList() async => testResult;

  @override
  Future<List<RemoteDeviceRecord>?> remoteDevices() async => devices;

  @override
  Future<bool> saveRemoteDevices(List<RemoteDeviceRecord> devices) async {
    this.devices = devices;
    return true;
  }

  @override
  Future<void> putSecret(String ref, String value) async =>
      secrets[ref] = value;

  @override
  Future<void> deleteSecret(String ref) async => secrets.remove(ref);

  @override
  Future<bool> hasSecret(String ref) async => secrets.containsKey(ref);
}

Future<void> _pumpPage(
  WidgetTester tester,
  _ConfigRpc rpc,
  _FakeDataHost host, {
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(500, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: DataBackupPage(getter: rpc, host: host),
    ),
  );
  await tester.pumpAndSettle();
}

String _status(WidgetTester tester) {
  final card = find.byKey(AppKeys.backupStatus);
  final text = find.descendant(of: card, matching: find.byType(Text));
  return tester.widget<Text>(text.first).data ?? '';
}

void main() {
  testWidgets('settings only saves a typed or random ID on confirmation', (
    tester,
  ) async {
    final rpc = _ConfigRpc();
    tester.view.physicalSize = const Size(480, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UpgradeAllApp(getter: rpc));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();
    Future<void> tap(Key key) async {
      await tester.tap(find.byKey(key));
      await tester.pumpAndSettle();
    }

    final field = find.byKey(AppKeys.nodeIdField);
    await tap(AppKeys.nodeIdTile);
    expect(tester.widget<TextField>(field).controller!.text, _localId);
    await tap(AppKeys.nodeIdRandom);
    expect(tester.widget<TextField>(field).controller!.text, _backupId);
    expect(rpc.nodeId, _localId);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(rpc.nodeId, _localId);
    await tap(AppKeys.nodeIdTile);
    await tester.enterText(field, 'invalid');
    await tap(AppKeys.nodeIdConfirm);
    expect(find.textContaining('valid UUIDv4'), findsOneWidget);
    expect(rpc.nodeId, _localId);
    const manual = 'c3e68a89-a24c-4dc5-8bc5-78d369851b62';
    await tester.enterText(field, manual);
    await tap(AppKeys.nodeIdConfirm);
    expect(rpc.nodeId, manual);
    await tap(AppKeys.nodeIdTile);
    expect(tester.widget<TextField>(field).controller!.text, manual);
    await tap(AppKeys.nodeIdRandom);
    await tap(AppKeys.nodeIdConfirm);
    expect(rpc.nodeId, _backupId);
  });

  group('backup page', () {
    testWidgets('exports through SAF and shows the secrets note', (
      tester,
    ) async {
      final host = _FakeDataHost();
      await _pumpPage(tester, _ConfigRpc(), host);
      expect(find.textContaining('excluded from backups'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      expect(host.exported, isNotNull);
      expect(jsonDecode(host.exported!), _backup);
      expect(_status(tester), 'Backup saved (2 files).');
    });

    testWidgets(
      'a backup ID needs a separate choice, with help before confirmation',
      (tester) async {
        final rpc = _ConfigRpc();
        final host = _FakeDataHost()
          ..importContent = ' ${jsonEncode(_backup)}\n';
        await _pumpPage(tester, rpc, host);
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();
        expect(find.text('Restore node ID?'), findsOneWidget);
        expect(find.text(_backupId), findsOneWidget);
        await tester.tap(find.byKey(AppKeys.restoreNodeIdHelp));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            'replacing the old device or restoring it from a backup.\nDo not use the same ID on two devices.',
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(rpc.applied, isEmpty);
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
        await tester.pumpAndSettle();
        expect(rpc.applied.single['restore_id'], false);
        expect(rpc.applied.single['content'], host.importContent);
      },
    );

    testWidgets(
      'Chinese ID help keeps the warning separate and leaves the choice off',
      (tester) async {
        final rpc = _ConfigRpc();
        final host = _FakeDataHost()..importContent = jsonEncode(_backup);
        await _pumpPage(tester, rpc, host, locale: const Locale('zh'));
        tester.view.physicalSize = const Size(360, 740);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.restoreNodeIdHelp));
        await tester.pumpAndSettle();
        expect(
          find.textContaining(
            '置换旧设备或从备份还原原设备时，才需要恢复旧 ID。\n请勿让两台设备使用相同的 ID，否则会导致不可预测的行为。',
          ),
          findsOneWidget,
        );
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<CheckboxListTile>(find.byKey(AppKeys.restoreNodeId))
              .value,
          false,
        );
        expect(rpc.applied, isEmpty);
      },
    );

    testWidgets('restores from a picked file after confirmation', (
      tester,
    ) async {
      final rpc = _ConfigRpc()..previewId = null;
      final host = _FakeDataHost()
        ..importContent = jsonEncode({..._backup}..remove('node_id_file'));
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(find.text('Restore backup?'), findsOneWidget);
      expect(find.byKey(AppKeys.restoreNodeId), findsNothing);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.applied.single['content'], host.importContent);
      expect(_status(tester), 'Restored 1 files.');
    });

    testWidgets('invalid picked file shows a validation error', (tester) async {
      final host = _FakeDataHost()..importContent = 'garbage';
      await _pumpPage(tester, _ConfigRpc(), host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(_status(tester), contains('not a valid UpgradeAll backup'));
    });

    testWidgets('non-Android falls back to showing and pasting text', (
      tester,
    ) async {
      final rpc = _ConfigRpc();
      await _pumpPage(tester, rpc, _FakeDataHost(available: false));
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      expect(find.textContaining('only available on Android'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(AppKeys.backupPasteField),
        jsonEncode(_backup),
      );
      await tester.tap(find.byKey(AppKeys.backupPasteConfirm));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.applied.single['content'], jsonEncode(_backup));
    });

    testWidgets('WebDAV saves settings, tests, uploads and restores', (
      tester,
    ) async {
      final rpc = _ConfigRpc();
      final host = _FakeDataHost();
      await _pumpPage(tester, rpc, host);
      await tester.enterText(
        find.byKey(AppKeys.webdavUrl),
        'https://dav.example.com',
      );
      await tester.enterText(find.byKey(AppKeys.webdavPath), 'UpgradeAll');
      await tester.enterText(find.byKey(AppKeys.webdavUsername), 'alice');
      await tester.enterText(find.byKey(AppKeys.webdavPassword), 'pw');
      await tester.tap(find.byKey(AppKeys.webdavTest));
      await tester.pumpAndSettle();
      expect(host.settings.url, 'https://dav.example.com');
      expect(host.storedPassword, 'pw');
      expect(_status(tester), contains('Connected'));
      expect(find.text('upgradeall-backup.json'), findsWidgets);

      await tester.tap(find.byKey(AppKeys.webdavUpload));
      await tester.pumpAndSettle();
      expect(jsonDecode(host.uploaded!), _backup);
      expect(_status(tester), 'Backup uploaded.');

      host.downloadContent = host.uploaded;
      await tester.tap(find.byKey(AppKeys.webdavRestore));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.restoreNodeId));
      await tester.pumpAndSettle();
      expect(rpc.applied, isEmpty);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.applied.single['content'], host.downloadContent);
      expect(rpc.applied.single['restore_id'], true);
    });

    testWidgets('WebDAV errors are shown', (tester) async {
      final host = _FakeDataHost()
        ..testResult = <String, Object?>{
          'ok': false,
          'message':
              'Authentication failed: check the WebDAV username and password.',
        };
      await _pumpPage(tester, _ConfigRpc(), host);
      await tester.tap(find.byKey(AppKeys.webdavTest));
      await tester.pumpAndSettle();
      expect(_status(tester), contains('Authentication failed'));

      await tester.tap(find.byKey(AppKeys.webdavRestore));
      await tester.pumpAndSettle();
      expect(_status(tester), 'No backup named x.');
    });
  });

  group('remote getter endpoints', () {
    test('parses endpoint forms', () {
      final tcp = parseRemoteEndpoint('192.168.1.20:7420')!;
      expect(tcp.host, '192.168.1.20');
      expect(tcp.port, 7420);
      expect(tcp.httpUri, isNull);
      expect(parseRemoteEndpoint('tcp://pc.local:9000')!.port, 9000);
      final http = parseRemoteEndpoint('http://192.168.1.20:7420/rpc')!;
      expect(http.httpUri!.path, '/rpc');
      expect(parseRemoteEndpoint('https://pc.example')!.port, 443);
      expect(parseRemoteEndpoint('[::1]:7000')!.host, '::1');
      expect(parseRemoteEndpoint(''), isNull);
      expect(parseRemoteEndpoint('tcp://host-without-port'), isNull);
      expect(parseRemoteEndpoint('ftp://x:1'), isNull);
      expect(parseRemoteEndpoint('http://'), isNull);
    });

    test('line protocol round trip, rpc error and unreachable', () async {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((socket) {
        socket
            .cast<List<int>>()
            .transform(utf8.decoder)
            .transform(const LineSplitter())
            .listen((line) {
              final request = jsonDecode(line) as Map<String, Object?>;
              final response = request['method'] == 'world.list'
                  ? <String, Object?>{
                      'jsonrpc': '2.0',
                      'id': request['id'],
                      'result': <String, Object?>{
                        'entries': <Object?>[
                          <String, Object?>{
                            'package_id': 'cli/gentoo/foo',
                            'repository': 'gentoo',
                          },
                        ],
                      },
                    }
                  : <String, Object?>{
                      'jsonrpc': '2.0',
                      'id': request['id'],
                      'error': <String, Object?>{
                        'code': -32601,
                        'message': 'method not found',
                      },
                    };
              socket.write('${jsonEncode(response)}\n');
              socket.close();
            });
      });
      addTearDown(server.close);
      final endpoint = parseRemoteEndpoint('127.0.0.1:${server.port}')!;
      final client = RemoteGetterRpcClient(endpoint);
      final probe = await probeRemoteGetter(client);
      expect(probe.reachable, isTrue);
      expect(probe.trackedCount, 1);

      final snapshot = await RemoteGetterAdapter(
        client,
        displayName: 'pc',
      ).loadSnapshot();
      expect(snapshot.apps.single.id, 'cli/gentoo/foo');
      expect(snapshot.apps.single.name, 'gentoo/foo');

      await expectLater(
        client.jsonRpc('nope'),
        throwsA(isA<GetterRpcException>()),
      );

      final closed = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final closedPort = closed.port;
      await closed.close();
      final offline = RemoteGetterRpcClient(
        parseRemoteEndpoint('127.0.0.1:$closedPort')!,
        timeout: const Duration(seconds: 3),
      );
      final offlineProbe = await probeRemoteGetter(offline);
      expect(offlineProbe.reachable, isFalse);
      expect(offlineProbe.message, contains('Cannot reach'));
      final offlineSnapshot = await RemoteGetterAdapter(
        offline,
        displayName: 'pc',
      ).loadSnapshot();
      expect(offlineSnapshot.apps, isEmpty);
      expect(offlineSnapshot.status, contains('unreachable'));
    });

    test('registry persists, edits and uses remote adapters', () async {
      final host = _FakeDataHost()
        ..devices = <RemoteDeviceRecord>[
          const RemoteDeviceRecord(
            id: 'remote_3',
            name: 'pc',
            endpoint: 'tcp://10.0.0.2:7000',
          ),
        ];
      final registry = DeviceRegistry(
        DeviceEndpoint(
          device: const DeviceSummary(
            id: kLocalDeviceId,
            displayName: '',
            endpoint: 'local',
            local: true,
          ),
          getter: const FakeGetterAdapter(),
        ),
        persistence: _Persistence(host),
      );
      await registry.loadPersisted();
      expect(registry.endpoints.length, 2);
      expect(registry.endpoints[1].getter, isA<RemoteGetterAdapter>());
      final added = registry.addRemote('laptop', 'tcp://10.0.0.3:7000');
      expect(added.device.id, 'remote_4');
      registry.updateRemote(added.device.id, 'laptop2', 'tcp://10.0.0.4:7000');
      await Future<void>.delayed(Duration.zero);
      expect(host.devices.map((d) => d.name), <String>['pc', 'laptop2']);
      registry.remove('remote_3');
      await Future<void>.delayed(Duration.zero);
      expect(host.devices.single.name, 'laptop2');
      expect(
        DeviceRegistry.tokenRefFor('remote_4'),
        'remote.device_remote_4.token',
      );
    });

    testWidgets('devices section tests an unreachable remote gracefully', (
      tester,
    ) async {
      final closed = await tester.runAsync(
        () => ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
      );
      final port = closed!.port;
      await tester.runAsync(closed.close);
      final registry = DeviceRegistry(
        DeviceEndpoint(
          device: const DeviceSummary(
            id: kLocalDeviceId,
            displayName: '',
            endpoint: 'local',
            local: true,
          ),
          getter: const FakeGetterAdapter(),
        ),
      )..addRemote('offline-pc', 'tcp://127.0.0.1:$port');
      final id = registry.endpoints[1].device.id;
      tester.view.physicalSize = const Size(500, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ShellScope(
            controller: ShellController(
              const FakeGetterAdapter(),
              devices: registry,
            ),
            child: Scaffold(
              body: ListView(
                children: <Widget>[DevicesSection(dataHost: _FakeDataHost())],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.deviceTest(id)));
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pumpAndSettle();
      final status = tester.widget<Text>(find.byKey(AppKeys.deviceStatus(id)));
      expect(status.data, contains('Unreachable'));
    });
  });
}

class _Persistence implements DevicePersistence {
  _Persistence(this.host);

  final _FakeDataHost host;

  @override
  Future<List<RemoteDeviceRecord>?> load() => host.remoteDevices();

  @override
  Future<void> save(List<RemoteDeviceRecord> devices) async {
    await host.saveRemoteDevices(devices);
  }
}
