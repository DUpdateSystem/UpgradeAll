import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/backup_bundle.dart';
import 'package:upgradeall/data/data_host_client.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/features/settings/backup_messages.dart';
import 'package:upgradeall/features/settings/data_backup_page.dart';
import 'package:upgradeall/features/sources/sources_page.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/device_segments.dart';

/// In-memory getter config store speaking the config/file JSON-RPC subset.
class _ConfigRpc extends FakeGetterAdapter implements GetterRpcClient {
  _ConfigRpc(Map<String, String> files) : files = Map<String, String>.of(files);

  final Map<String, String> files;
  final Set<String> rejectWrites = <String>{};
  final List<String> writtenOrder = <String>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'config.classify':
        return <String, Object?>{
          'files': <Object?>[
            for (final path in <String>[...files.keys, kMakeGlobalsPath])
              <String, Object?>{
                'path': path,
                'kind': 'make_conf',
                'mode': 'simple',
                'exists': true,
                'readonly': path == kMakeGlobalsPath,
                'hidden': false,
              },
          ],
        };
      case 'file.read':
        final path = params['path'] as String;
        final content = files[path] ?? (path == kMakeGlobalsPath ? 'G' : null);
        return <String, Object?>{
          'path': path,
          'kind': 'make_conf',
          'mode': 'simple',
          'bytes': content ?? '',
          'base_hash': 'h${content ?? ''}',
          'exists': content != null,
          'readonly': path == kMakeGlobalsPath,
          'hidden': false,
        };
      case 'file.write':
        final path = params['path'] as String;
        if (rejectWrites.contains(path)) {
          throw GetterRpcException(code: -32000, message: 'invalid config');
        }
        writtenOrder.add(path);
        files[path] = params['bytes'] as String;
        return <String, Object?>{'path': path};
    }
    throw GetterRpcException(code: -32601, message: 'method not found');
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
  String? setConfigError;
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
    if (setConfigError != null) {
      return WebDavSettings.fromJson(<String, Object?>{
        'ok': false,
        'status': 'failure',
        'message': setConfigError,
      });
    }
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

String _bundle(Map<String, String> files) => jsonEncode(<String, Object?>{
  'format': kBackupFormat,
  'version': 1,
  'files': <Object?>[
    for (final e in files.entries)
      <String, Object?>{'path': e.key, 'content': e.value},
  ],
});

Future<void> _pumpPage(
  WidgetTester tester,
  _ConfigRpc rpc,
  _FakeDataHost host, {
  Locale locale = const Locale('en'),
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
  group('backup bundle', () {
    test('round trips and excludes make.globals', () async {
      final rpc = _ConfigRpc(<String, String>{
        'etc/portage/make.conf.lua': 'a',
        'var/lib/portage/world': 'android/x',
        'etc/portage/env/hooks/pre.lua': 'h',
      });
      final bundle = await GetterBackupService(rpc).exportBundle();
      expect(bundle.files.map((f) => f.path), <String>[
        'etc/portage/env/hooks/pre.lua',
        'etc/portage/make.conf.lua',
        'var/lib/portage/world',
      ]);
      final parsed = parseBackupBundle(bundle.encode());
      expect(parsed.files.length, 3);
      expect(bundle.encode(), contains('"secrets_excluded": true'));
    });

    test('rejects invalid bundles', () {
      expect(
        () => parseBackupBundle(''),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => parseBackupBundle('not json'),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => parseBackupBundle('{"format":"other","version":1,"files":[]}'),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => parseBackupBundle(
          '{"format":"$kBackupFormat","version":99,"files":[]}',
        ),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () =>
            parseBackupBundle(_bundle(<String, String>{'../etc/passwd': 'x'})),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => parseBackupBundle(
          _bundle(<String, String>{'var/cache/secret': 'x'}),
        ),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () =>
            parseBackupBundle(_bundle(<String, String>{kMakeGlobalsPath: 'x'})),
        throwsA(isA<BackupValidationException>()),
      );
      expect(
        () => parseBackupBundle(_bundle(<String, String>{})),
        throwsA(isA<BackupValidationException>()),
      );
    });

    test('path allow-list', () {
      expect(isBackupPathAllowed('etc/portage/repos.conf'), isTrue);
      expect(isBackupPathAllowed('etc/permissions'), isTrue);
      expect(isBackupPathAllowed('var/lib/portage/world_sets'), isTrue);
      expect(isBackupPathAllowed('/etc/portage/x'), isFalse);
      expect(isBackupPathAllowed('etc/portage/../../x'), isFalse);
      expect(isBackupPathAllowed('etc\\portage\\x'), isFalse);
    });

    test('rejects zero, negative, and non-integer backup versions', () {
      for (final v in <Object?>[0, -1, 1.5, kBackupVersion + 1, '1']) {
        final raw = jsonEncode(<String, Object?>{
          'format': kBackupFormat,
          'version': v,
          'files': <Object?>[
            <String, Object?>{
              'path': 'var/lib/portage/world',
              'content': 'a\n',
            },
          ],
        });
        expect(
          () => parseBackupBundle(raw),
          throwsA(isA<BackupValidationException>()),
          reason: 'version $v should be rejected',
        );
      }
    });

    test(
      'restore writes package.env before env/*.lua and sets/* before world_sets',
      () async {
        final rpc = _ConfigRpc(<String, String>{});
        final bundle = parseBackupBundle(
          _bundle(<String, String>{
            'etc/portage/env/fast.lua': 'ALLOW_FREE_NETWORK = false\n',
            'etc/portage/package.env': 'android/org.example.app fast\n',
            'var/lib/portage/world_sets': '@daily\n',
            'etc/portage/sets/daily': 'android/org.example.app\n',
          }),
        );
        final report = await GetterBackupService(rpc).restoreBundle(bundle);
        expect(report.ok, isTrue);
        expect(
          rpc.writtenOrder.indexOf('etc/portage/package.env'),
          lessThan(rpc.writtenOrder.indexOf('etc/portage/env/fast.lua')),
        );
        expect(
          rpc.writtenOrder.indexOf('etc/portage/sets/daily'),
          lessThan(rpc.writtenOrder.indexOf('var/lib/portage/world_sets')),
        );
      },
    );

    test('restore writes files and reports per-file failures', () async {
      final rpc = _ConfigRpc(<String, String>{
        'etc/portage/make.conf.lua': 'old',
        'var/lib/portage/world': 'same',
      })..rejectWrites.add('etc/portage/bad.conf');
      final bundle = parseBackupBundle(
        _bundle(<String, String>{
          'etc/portage/make.conf.lua': 'new',
          'var/lib/portage/world': 'same',
          'etc/portage/bad.conf': 'x',
        }),
      );
      final report = await GetterBackupService(rpc).restoreBundle(bundle);
      expect(rpc.files['etc/portage/make.conf.lua'], 'new');
      expect(
        report.restored,
        containsAll(<String>[
          'etc/portage/make.conf.lua',
          'var/lib/portage/world',
        ]),
      );
      expect(report.failed.keys, <String>['etc/portage/bad.conf']);
      expect(report.ok, isFalse);
    });
  });

  group('backup page', () {
    testWidgets('exports through SAF and shows the secrets note', (
      tester,
    ) async {
      final host = _FakeDataHost();
      await _pumpPage(
        tester,
        _ConfigRpc(<String, String>{'var/lib/portage/world': 'android/x'}),
        host,
      );
      expect(find.textContaining('left out of backups'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      expect(host.exported, isNotNull);
      expect(
        parseBackupBundle(host.exported!).files.single.path,
        'var/lib/portage/world',
      );
      expect(_status(tester), 'Backup saved (1 file).');
    });

    testWidgets('restores from a picked file after confirmation', (
      tester,
    ) async {
      final rpc = _ConfigRpc(<String, String>{'var/lib/portage/world': 'old'});
      final host = _FakeDataHost()
        ..importContent = _bundle(<String, String>{
          'var/lib/portage/world': 'restored',
        });
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(find.text('Restore backup?'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.files['var/lib/portage/world'], 'restored');
      expect(_status(tester), 'Restored 1 file.');
    });

    testWidgets('invalid picked file shows a validation error', (tester) async {
      final host = _FakeDataHost()..importContent = 'garbage';
      await _pumpPage(tester, _ConfigRpc(<String, String>{}), host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(_status(tester), contains('not a valid UpgradeAll backup'));
    });

    testWidgets('non-Android falls back to showing and pasting text', (
      tester,
    ) async {
      final rpc = _ConfigRpc(<String, String>{'var/lib/portage/world': 'old'});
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
        _bundle(<String, String>{'var/lib/portage/world': 'pasted'}),
      );
      await tester.tap(find.byKey(AppKeys.backupPasteConfirm));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.files['var/lib/portage/world'], 'pasted');
    });

    testWidgets('WebDAV saves settings, tests, uploads and restores', (
      tester,
    ) async {
      final rpc = _ConfigRpc(<String, String>{
        'var/lib/portage/world': 'local',
      });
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
      expect(parseBackupBundle(host.uploaded!).files.single.content, 'local');
      expect(_status(tester), 'Backup uploaded.');

      host.downloadContent = _bundle(<String, String>{
        'var/lib/portage/world': 'remote',
      });
      await tester.tap(find.byKey(AppKeys.webdavRestore));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.files['var/lib/portage/world'], 'remote');
    });

    testWidgets('WebDAV save error is surfaced instead of claiming saved', (
      tester,
    ) async {
      final rpc = _ConfigRpc(<String, String>{});
      final host = _FakeDataHost()
        ..setConfigError = 'Backup filename must not contain path separators';
      await _pumpPage(tester, rpc, host);

      await tester.enterText(
        find.byKey(AppKeys.webdavUrl),
        'https://dav.example.com',
      );
      await tester.enterText(
        find.byKey(AppKeys.webdavFilename),
        '../evil.json',
      );
      await tester.tap(find.byKey(AppKeys.webdavSave));
      await tester.pumpAndSettle();

      expect(_status(tester), contains('path separators'));
      expect(_status(tester), isNot(contains('saved')));
    });

    testWidgets('WebDAV errors are shown', (tester) async {
      final host = _FakeDataHost()
        ..testResult = <String, Object?>{
          'ok': false,
          'message':
              'Authentication failed: check the WebDAV username and password.',
        };
      await _pumpPage(tester, _ConfigRpc(<String, String>{}), host);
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
      expect(status.data, contains('Could not connect'));
    });

    testWidgets(
      'restore confirm lists permissions and hooks and skips etc/permissions unless checked',
      (tester) async {
        final rpc = _ConfigRpc(<String, String>{});
        final host = _FakeDataHost()
          ..importContent = _bundle(<String, String>{
            'var/lib/portage/world': 'android/org.example.app\n',
            'etc/permissions': 'source:github\nallow_free_network\n',
            'etc/portage/hooks/pre.lua': 'return {}\n',
          });
        await _pumpPage(tester, rpc, host);
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();

        expect(find.text('Restore backup?'), findsOneWidget);
        // Permission IDs are shown as localized labels, never raw IDs.
        expect(find.textContaining('source:github'), findsNothing);
        expect(find.textContaining('allow_free_network'), findsNothing);
        expect(find.textContaining('Use the GitHub source'), findsOneWidget);
        expect(
          find.textContaining('Internet access for app scripts'),
          findsOneWidget,
        );
        expect(
          find.textContaining('etc/portage/hooks/pre.lua'),
          findsOneWidget,
        );

        // Confirm without checking the permissions opt-in checkbox.
        await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
        await tester.pumpAndSettle();
        expect(rpc.files['var/lib/portage/world'], 'android/org.example.app\n');
        expect(rpc.files.containsKey('etc/permissions'), isFalse);
      },
    );
  });

  group('restore confirm permission labels', () {
    for (final language in <String>['en', 'zh']) {
      testWidgets('lists localized permission labels, not raw IDs ($language)', (
        tester,
      ) async {
        final l10n = lookupAppLocalizations(Locale(language));
        final rpc = _ConfigRpc(<String, String>{});
        final host = _FakeDataHost()
          ..importContent = _bundle(<String, String>{
            'var/lib/portage/world': 'android/org.example.app\n',
            'etc/permissions':
                'allow_free_network\nnetwork:host:api.github.com\nsource:github\n',
          });
        await _pumpPage(tester, rpc, host, locale: Locale(language));
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();

        for (final raw in <String>[
          'allow_free_network',
          'network:host:api.github.com',
          'source:github',
        ]) {
          expect(find.textContaining(raw), findsNothing, reason: raw);
        }
        expect(find.textContaining(l10n.freeNetworkPermission), findsOneWidget);
        expect(
          find.textContaining(l10n.permissionConnectHost('api.github.com')),
          findsOneWidget,
        );
        expect(
          find.textContaining(l10n.permissionUseSource('GitHub')),
          findsOneWidget,
        );
      });
    }
  });

  group('readable backup display', () {
    String timedBundle(String? created) => jsonEncode(<String, Object?>{
      'format': kBackupFormat,
      'version': 2,
      'created_at': created,
      'files': <Object?>[
        <String, Object?>{
          'path': 'var/lib/portage/world',
          'content': 'android/x',
        },
        <String, Object?>{
          'path': 'etc/permissions',
          'content': 'source:github\n',
        },
      ],
    });

    for (final language in <String>['en', 'zh']) {
      final l10n = lookupAppLocalizations(Locale(language));

      testWidgets('default restore explains skipped permissions in $language', (
        tester,
      ) async {
        const created = '2026-12-29T20:50:35.557700Z';
        final rpc = _BackupRpc();
        final host = _FakeDataHost()..importContent = timedBundle(created);
        await _pumpPage(tester, rpc, host, locale: Locale(language));
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();

        final context = tester.element(find.byType(AlertDialog));
        final material = MaterialLocalizations.of(context);
        final local = DateTime.utc(2026, 12, 29, 20, 50, 35).toLocal();
        final expectedTime = l10n.backupDateTime(
          material.formatShortDate(local),
          material.formatTimeOfDay(TimeOfDay.fromDateTime(local)),
        );
        expect(find.textContaining(expectedTime), findsOneWidget);
        expect(find.textContaining('2026'), findsWidgets);
        expect(find.textContaining('20:50:35'), findsNothing);
        expect(find.textContaining(created), findsNothing);

        await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
        await tester.pumpAndSettle();
        expect(rpc.restorePermissions, isFalse);
        expect(
          _status(tester),
          '${l10n.backupRestored(1)}${l10n.backupSentenceSeparator}'
          '${l10n.backupPermissionsNotRestored}',
        );
        expect(_status(tester), isNot(contains('etc/permissions')));
        expect(_status(tester), isNot(contains('restore_permissions')));
      });

      testWidgets(
        'restoring permissions keeps genuine and unknown warnings in $language',
        (tester) async {
          final rpc = _BackupRpc()
            ..extraWarnings = <Object?>[
              <String, Object?>{
                'code': 'backup.possible_secret_token',
                'path': 'repo/local/example.lua',
                'message': 'Possible token',
              },
              <String, Object?>{
                'code': 'backup.future_warning',
                'path': 'etc/permissions',
                'message': 'Some entries in etc/permissions need review_later',
              },
              'Another warning from a newer version.',
              <String, Object?>{'code': 'backup.file_was_truncated'},
            ];
          final host = _FakeDataHost()
            ..importContent = timedBundle('2026-12-30T04:50:35+08:00');
          await _pumpPage(tester, rpc, host, locale: Locale(language));
          await tester.tap(find.byKey(AppKeys.backupImport));
          await tester.pumpAndSettle();
          await tester.tap(find.byType(CheckboxListTile));
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
          await tester.pumpAndSettle();

          expect(rpc.restorePermissions, isTrue);
          final status = _status(tester);
          expect(status, contains(l10n.backupRestored(2)));
          expect(status, isNot(contains(l10n.backupPermissionsNotRestored)));
          expect(
            status,
            contains(
              l10n.backupWarningItem(
                'repo/local/example.lua',
                l10n.backupPossibleSecret,
              ),
            ),
          );
          expect(
            status,
            contains(
              'Some entries in ${l10n.backupFilePermissions} need review later',
            ),
          );
          expect(status, contains('Another warning from a newer version.'));
          expect(status, contains('File was truncated'));
          expect(status, contains(l10n.backupWarningsTitle(4)));
          expect(status, isNot(contains('backup.')));
        },
      );
    }

    testWidgets('legacy restore and invalid backup dates remain readable', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final rpc = _ConfigRpc(<String, String>{});
      final host = _FakeDataHost()
        ..importContent = timedBundle('2026-02-31T07:50:35Z');
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(l10n.backupConfirmCreated(l10n.backupUnknownDate)),
        findsOneWidget,
      );
      expect(find.textContaining('2026-02-31'), findsNothing);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(
        _status(tester),
        '${l10n.backupRestored(1)} ${l10n.backupPermissionsNotRestored}',
      );
    });

    testWidgets('export shows localized credential and skipped-file warnings', (
      tester,
    ) async {
      final l10n = lookupAppLocalizations(const Locale('zh'));
      final rpc = _BackupRpc();
      await _pumpPage(tester, rpc, _FakeDataHost(), locale: const Locale('zh'));
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      final status = _status(tester);
      expect(status, contains(l10n.backupRemovedCredentials));
      expect(status, contains(l10n.backupSkippedLink));
      expect(status, contains(l10n.backupFileSources));
    });

    test('other skipped files and failed restores retain their warnings', () {
      final en = lookupAppLocalizations(const Locale('en'));
      final text = backupRestoreStatus(
        en,
        const RestoreReport(
          restored: <String>['var/lib/portage/world'],
          failed: <String, String>{},
          skipped: <String>['etc/permissions', 'repo/local/other.lua'],
          warnings: <BackupWarning>[
            BackupWarning(
              code: 'backup.permissions_skipped',
              path: 'etc/permissions',
              message: 'internal',
            ),
            BackupWarning(
              code: 'future',
              path: '',
              message:
                  'Check https://example.com/a_b and repo/local/my_file.lua.',
            ),
            BackupWarning(code: '', path: '', message: ''),
          ],
        ),
      );
      expect(text, contains('Skipped: repo/local/other.lua.'));
      expect(text, contains('https://example.com/a_b'));
      expect(text, contains('repo/local/my_file.lua.'));
      expect(text, contains(en.backupWarningUnknown));
      expect(text.split(en.backupPermissionsNotRestored).length - 1, 1);
    });

    testWidgets('partial restore still shows warnings', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('en'));
      final rpc = _ConfigRpc(<String, String>{'var/lib/portage/world': 'old'})
        ..rejectWrites.add('var/lib/portage/world');
      final host = _FakeDataHost()..importContent = timedBundle(null);
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(_status(tester), contains('1 failed'));
      expect(_status(tester), contains(l10n.backupPermissionsNotRestored));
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

class _BackupRpc extends _ConfigRpc {
  _BackupRpc() : super(<String, String>{});

  List<Object?> extraWarnings = <Object?>[];
  bool? restorePermissions;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    if (method == 'backup.restore') {
      final permissions = params['restore_permissions'] == true;
      restorePermissions = permissions;
      return <String, Object?>{
        'restored': <String>[
          'var/lib/portage/world',
          if (permissions) 'etc/permissions',
        ],
        'skipped': <String>[if (!permissions) 'etc/permissions'],
        'warnings': <Object?>[
          if (!permissions)
            <String, Object?>{
              'code': 'backup.permissions_skipped',
              'path': 'etc/permissions',
              'message':
                  'Skipped etc/permissions because restore_permissions was not explicitly confirmed.',
            },
          ...extraWarnings,
        ],
        'permissions_restored': permissions,
      };
    }
    if (method == 'backup.export') {
      return <String, Object?>{
        'bundle': <String, Object?>{
          'format': kBackupFormat,
          'version': 2,
          'files': <Object?>[
            <String, Object?>{
              'path': 'var/lib/portage/world',
              'content': 'android/x',
            },
          ],
        },
        'warnings': <Object?>[
          <String, Object?>{
            'code': 'backup.redacted_url_credentials',
            'path': 'etc/portage/repos.conf',
            'message': 'Stripped URL credentials',
          },
          <String, Object?>{
            'code': 'backup.skipped_symlink',
            'path': 'repo/local/link',
            'message': 'Skipped symlink',
          },
        ],
      };
    }
    return super.jsonRpc(method, params);
  }
}
