import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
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
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/data/backup_bundle.dart';
import 'package:upgradeall/features/settings/backup_messages.dart';

const _backupId = 'db041104-5c80-450b-bcc9-c76814beae68';
const _localId = 'b2899534-5483-4aab-990e-e202c09e7d01';
const _world = 'var/lib/portage/world';
const _backup = {
  'format': 'upgradeall-getter-backup',
  'version': 2,
  'created_at': '2026-12-29T10:00:00Z',
  'secrets_excluded': true,
  'files': [
    {'path': _world, 'content': 'android/app/a'},
  ],
  'node_id_file': {
    'path': 'var/lib/getter/peer/node-id',
    'content': '$_backupId\n',
  },
};

const _available = ['inventory', 'cache', 'forward', 'control'];

class _LocalRpc extends FakeGetterAdapter implements LocalGetterRpcClient {
  List<String> selection = _available;
  int presetWrites = 0;
  final applied = <Map<String, Object?>>[];
  final previews = <String>[];
  Completer<void>? previewGate;
  Map<String, Object?>? restoreReport;
  String? previewId = _backupId;
  String nodeId = _localId;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    expect(method, 'local.settings');
    switch (params['action']) {
      case 'peer_list':
        return {'peers': [], 'legacy_imported': true};
      case 'pairing_permissions':
        return {'available': _available, 'permissions': selection};
      case 'set_pairing_permissions':
        presetWrites++;
        selection = (params['permissions'] as List).cast<String>();
        return {'available': _available, 'permissions': selection};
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
      case 'restore_backup':
        if (params['confirm'] == false) {
          expect(params['restore_id'], isFalse);
          previews.add(params['content'] as String);
          await previewGate?.future;
        }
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
        expect(params['content'], previews.last);
        applied.add(params);
        return restoreReport ??
            {
              'restored': [_world],
              'failed': <String, String>{},
            };
    }
    throw StateError('Unexpected settings request: $params');
  }
}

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

  int legacyReads = 0;

  @override
  Future<List<RemoteDeviceRecord>?> remoteDevices() async {
    legacyReads++;
    return available ? devices : null;
  }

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
  GetterRpcClient rpc,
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
    test(
      'local CLI previews keep the exact input, recipes and separate choices',
      () async {
        final rpc = _LocalRpc();
        final service = GetterBackupService(rpc);
        final bundle = {
          ..._backup,
          'app_preferences': {'locale': 'zh', 'password': 'ignored'},
          'files': [
            {'path': 'repo/local/android/x.lua', 'content': 'return {}'},
            {'path': kPermissionsPath, 'content': 'source:github'},
          ],
        };
        for (final command in ['config backup', 'backup export']) {
          final raw = jsonEncode({
            'ok': true,
            'command': command,
            'data': command == 'config backup' ? bundle : {'bundle': bundle},
          });
          final text = ' $raw\n';
          final preview = await service.previewBundle(text);
          expect(rpc.previews.last, text);
          expect(preview.localPreview?.nodeId, _backupId);
          expect(preview.appPreferences, {'locale': 'zh'});
          final inspection = inspectBackupBundle(preview);
          expect(inspection.localRepoFiles, ['repo/local/android/x.lua']);
          expect(inspection.permissions, ['source:github']);
          await service.restoreBundle(
            preview,
            restorePermissions: true,
            replace: true,
          );
          expect(rpc.applied.last, {
            'action': 'restore_backup',
            'content': text,
            'confirm': true,
            'restore_id': false,
            'restore_permissions': true,
            'replace': true,
          });
        }
      },
    );

    test(
      'ID-only local backup, partial report and no fallback on missing method',
      () async {
        final raw = {..._backup, 'files': <Object?>[]};
        final text = jsonEncode(raw);
        const missing = GetterRpcException(code: -32601, message: 'missing');
        final rpc = _PeerRpc([
          raw,
          {'preview': true, 'node_id': _backupId, 'file_count': 1},
          {
            'restored': [],
            'failed': {'node-id': 'write failed'},
            'warnings': ['check ID'],
          },
          missing,
          missing,
          missing,
        ]);
        final service = GetterBackupService(rpc);
        final exported = (await service.exportBundle()).withAppPreferences({
          'theme_mode': 'dark',
        });
        expect(exported.fileCount, 1);
        expect(
          jsonDecode(exported.encode())['node_id_file'],
          _backup['node_id_file'],
        );
        final preview = await service.previewBundle(text);
        expect(preview.fileCount, 1);
        expect(preview.files, isEmpty);
        final report = await service.restoreBundle(preview, restoreId: true);
        expect(report.failed, {'node-id': 'write failed'});
        expect(report.warnings.single.message, 'check ID');
        await expectLater(
          service.exportBundle(),
          throwsA(isA<GetterRpcException>()),
        );
        await expectLater(
          service.previewBundle(text),
          throwsA(isA<GetterRpcException>()),
        );
        expect((await service.restoreBundle(preview)).ok, isFalse);
        expect(rpc.calls, hasLength(6));
      },
    );

    test('local size cap counts UTF-8 bytes before RPC', () async {
      final rpc = _PeerRpc([]);
      await expectLater(
        GetterBackupService(
          rpc,
        ).previewBundle('é' * (kMaxBackupBytes ~/ 2 + 1)),
        throwsA(
          isA<BackupValidationException>().having(
            (e) => e.code,
            'code',
            BackupValidationCode.tooLarge,
          ),
        ),
      );
      expect(rpc.calls, isEmpty);
    });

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

  testWidgets('settings only saves a typed or random ID on confirmation', (
    tester,
  ) async {
    final rpc = _LocalRpc();
    tester.view.physicalSize = const Size(480, 2800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UpgradeAllApp(getter: rpc, hostBridge: null));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.openBackup), findsOneWidget);
    expect(find.byKey(AppKeys.settingsDevicesRow), findsOneWidget);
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

  testWidgets(
    'pairing presets start selected, survive reopening and allow none',
    (tester) async {
      final rpc = _LocalRpc();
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

      bool selected(String id) => tester
          .widget<CheckboxListTile>(find.byKey(AppKeys.pairingPermission(id)))
          .value!;
      await tap(AppKeys.pairingDefaults);
      for (final id in _available) {
        expect(selected(id), isTrue);
        await tap(AppKeys.pairingPermission(id));
      }
      final submit = tester
          .widget<FilledButton>(find.byKey(AppKeys.pairingContinue))
          .onPressed!;
      submit();
      submit();
      await tester.pumpAndSettle();
      expect(rpc.presetWrites, 1);
      expect(rpc.selection, isEmpty);
      await tap(AppKeys.pairingDefaults);
      for (final id in _available) {
        expect(selected(id), isFalse);
      }
      await tap(AppKeys.pairingPermission('control'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(rpc.selection, isEmpty);
    },
  );

  group('local backup page', () {
    testWidgets('exports through SAF and shows the secrets note', (
      tester,
    ) async {
      final host = _FakeDataHost();
      await _pumpPage(tester, _LocalRpc(), host);
      expect(find.textContaining('left out of backups'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      expect(host.exported, isNotNull);
      expect(jsonDecode(host.exported!), _backup);
      expect(_status(tester), 'Backup saved (2 files).');
    });

    testWidgets(
      'a backup ID needs a separate choice, with help before confirmation',
      (tester) async {
        final rpc = _LocalRpc();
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
      'replace needs a second confirmation independent of ID and permissions',
      (tester) async {
        final rpc = _LocalRpc()
          ..restoreReport = {
            'restored': ['repo/local/android/x.lua'],
            'removed': [_world],
            'failed': {'var/lib/getter/peer/node-id': 'ID write failed'},
          };
        final host = _FakeDataHost()
          ..importContent = jsonEncode({
            ..._backup,
            'files': [
              {'path': 'repo/local/android/x.lua', 'content': 'return {}'},
              {'path': kPermissionsPath, 'content': 'source:github'},
            ],
          });
        await _pumpPage(tester, rpc, host);
        await tester.tap(find.byKey(AppKeys.backupImport));
        await tester.pumpAndSettle();
        expect(find.textContaining('repo/local/android/x.lua'), findsOneWidget);
        expect(find.byType(CheckboxListTile), findsNWidgets(2));
        await tester.tap(find.byKey(AppKeys.restoreNodeId));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.backupReplaceSwitch));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
        await tester.pumpAndSettle();
        expect(rpc.applied, isEmpty);
        await tester.tap(find.byKey(AppKeys.backupReplaceConfirm));
        await tester.pumpAndSettle();
        expect(rpc.applied.single['restore_id'], isTrue);
        expect(rpc.applied.single['restore_permissions'], isFalse);
        expect(rpc.applied.single['replace'], isTrue);
        expect(_status(tester), contains('ID write failed'));
        expect(_status(tester), contains('Removed 1 extra file.'));
      },
    );

    testWidgets(
      'Chinese ID help keeps the warning separate and leaves the choice off',
      (tester) async {
        final rpc = _LocalRpc();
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
      final rpc = _LocalRpc()..previewId = null;
      final host = _FakeDataHost()
        ..importContent = _bundle({_world: 'android/app/a'});
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(find.text('Restore backup?'), findsOneWidget);
      expect(find.byKey(AppKeys.restoreNodeId), findsNothing);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.applied.single['content'], host.importContent);
      expect(_status(tester), 'Restored 1 file.');
    });

    testWidgets('invalid picked file shows a validation error', (tester) async {
      final host = _FakeDataHost()..importContent = 'garbage';
      final rpc = _LocalRpc();
      await _pumpPage(tester, rpc, host);
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(rpc.previews, ['garbage']);
      expect(_status(tester), contains('not a valid UpgradeAll backup'));
    });

    testWidgets('non-Android falls back to showing and pasting text', (
      tester,
    ) async {
      final rpc = _LocalRpc();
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
      final rpc = _LocalRpc();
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
      final gate = rpc.previewGate = Completer<void>();
      final restore = find.byKey(AppKeys.webdavRestore);
      await tester.tap(restore);
      await tester.pump();
      expect(rpc.previews, [host.downloadContent]);
      expect(tester.widget<OutlinedButton>(restore).onPressed, isNull);
      gate.complete();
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
      await _pumpPage(tester, _LocalRpc(), host);
      await tester.tap(find.byKey(AppKeys.webdavTest));
      await tester.pumpAndSettle();
      expect(_status(tester), contains('Authentication failed'));

      await tester.tap(find.byKey(AppKeys.webdavRestore));
      await tester.pumpAndSettle();
      expect(_status(tester), 'No backup named x.');
    });
  });

  group('backup page', () {
    testWidgets('remote backup never advertises or sends a local node ID', (
      tester,
    ) async {
      final rpc = _BackupRpc();
      final host = _FakeDataHost()..importContent = jsonEncode(_backup);
      await _pumpPage(tester, rpc, host);
      expect(find.textContaining('node ID'), findsNothing);
      await tester.tap(find.byKey(AppKeys.backupExport));
      await tester.pumpAndSettle();
      expect(host.exported, isNot(contains('node_id_file')));
      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.restoreNodeId), findsNothing);
      expect(find.text(_backupId), findsNothing);
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();
      expect(rpc.restorePermissions, isFalse);
    });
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
  });

  group('pending devices', () {
    const peer = {
      'key': 'row',
      'id': null,
      'name': 'pc',
      'seeds': ['pc:7420'],
    };
    const withoutAddress = {
      'key': 'paired-$_backupId',
      'name': _backupId,
      'id': _backupId,
      'permissions': <String>[],
      'seeds': <String>[],
      'manual': <Object>[],
    };
    const empty = {'peers': [], 'legacy_imported': true};
    const saved = {
      'peers': [peer],
      'legacy_imported': true,
    };
    const storageError = GetterRpcException(code: -32603, message: 'storage');

    test(
      'imports names and addresses only, never merges or writes legacy data',
      () async {
        const legacy = RemoteDeviceRecord(
          id: 'remote_3',
          name: 'pc',
          endpoint: 'tcp://pc:7420',
          hasToken: true,
        );
        final host = _FakeDataHost()
          ..devices = [legacy]
          ..secrets['remote.device_remote_3.token'] = 'old';
        final rpc = _PeerRpc([
          {...empty, 'legacy_imported': false},
          {
            'peers': [
              peer,
              {...peer, 'key': 'broken', 'seeds': []},
            ],
            'legacy_imported': true,
          },
          saved,
          storageError,
          empty,
        ]);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        final registry = shell.devices;
        await registry.loadPersisted(host);
        expect(rpc.calls, [
          {'action': 'peer_list'},
          {
            'action': 'peer_list',
            'legacy': [
              {'name': 'pc', 'endpoint': 'tcp://pc:7420'},
            ],
          },
        ]);
        expect(registry.stored.first.addresses.single.address, 'pc:7420');
        expect(registry.stored.last.addresses.single.address, isEmpty);
        expect(registry.endpoints, [registry.local]);
        expect((await shell.segmentContext).hasRemoteHosts, isFalse);
        expect(await shell.snapshot, same(await rpc.loadSnapshot()));
        await registry.loadPersisted(host);
        expect(host.legacyReads, 1);
        await expectLater(registry.remove('row'), throwsA(storageError));
        expect(registry.stored.single.key, 'row');
        await registry.remove('row');
        expect(host.devices, [legacy]);
        expect(host.secrets, {'remote.device_remote_3.token': 'old'});
      },
    );

    test(
      'reopening a pairing without a dial address creates no endpoint',
      () async {
        final rpc = _PeerRpc([
          {
            'legacy_imported': true,
            'peers': [withoutAddress],
          },
        ]);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        await shell.devices.loadPersisted(_FakeDataHost());
        expect(shell.devices.stored.single.id, _backupId);
        expect(shell.devices.stored.single.addresses, isEmpty);
        expect(shell.devices.endpoints, [shell.devices.local]);
        expect((await shell.segmentContext).hasRemoteHosts, isFalse);
        expect(rpc.calls.single, {'action': 'peer_list'});
      },
    );

    test('in-flight loads block writes and stop at disposal', () async {
      final rpc = _PeerRpc([
        {...saved, 'legacy_imported': false},
      ]);
      final shell = ShellController(rpc);
      final host = _FakeDataHost();
      final load = shell.devices.loadPersisted(host);
      final blocked = expectLater(
        shell.devices.remove('row'),
        throwsStateError,
      );
      shell.dispose();
      await load;
      await blocked;
      expect(rpc.calls.single, {'action': 'peer_list'});
      expect(host.legacyReads, 0);
      expect(shell.devices.stored, isEmpty);
    });

    testWidgets('a failed device read can retry before an empty import', (
      tester,
    ) async {
      const channel = MethodChannel('net.xzos.upgradeall/host_bridge');
      final messenger = tester.binding.defaultBinaryMessenger;
      var stored = '[/* damaged */]';
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'devices.remote.list');
        expect(call.arguments, {'migration': true});
        return jsonEncode({'ok': true, 'devices_json': stored});
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final initial = {...saved, 'legacy_imported': false};
      final rpc = _PeerRpc([initial, initial, saved]);
      final shell = ShellController(rpc);
      addTearDown(shell.dispose);
      const host = MethodChannelDataHostClient();
      await shell.devices.loadPersisted(host);
      expect(rpc.calls.single, {'action': 'peer_list'});
      expect(shell.devices.loadFailed, isTrue);
      expect(shell.devices.stored.single.name, 'pc');
      const valid = '{"id":"remote_1","name":"Desk","endpoint":"bad address"}';
      for (stored in ['broken', '[]junk', '[null]', '[$valid,null]', '[{}]']) {
        await expectLater(host.remoteDevices(), throwsFormatException);
      }
      stored = '[$valid]';
      expect((await host.remoteDevices())!.single.endpoint, 'bad address');
      stored = '[]';
      await shell.devices.loadPersisted(host);
      expect(rpc.calls.last, {'action': 'peer_list', 'legacy': []});
      expect(shell.devices.loadFailed, isFalse);
    });

    testWidgets(
      'retry imports pending addresses after the local daemon recovers',
      (tester) async {
        final rpc = _PeerRpc([
          storageError,
          empty,
          {...empty, 'legacy_imported': false},
          saved,
        ]);
        final host = _FakeDataHost()
          ..devices = [
            const RemoteDeviceRecord(
              id: 'remote_1',
              name: 'pc',
              endpoint: 'pc:7420',
            ),
          ];
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        await shell.devices.loadPersisted(host);
        expect(shell.devices.loadFailed, isTrue);
        await shell.devices.remove('old');
        expect(shell.devices.loadFailed, isTrue);
        await tester.pumpWidget(
          UpgradeAllApp(
            devices: shell.devices,
            initialDestination: ShellDestination.sources,
          ),
        );
        await tester.pumpAndSettle();
        final row = find.byKey(AppKeys.sourcesDevicesRow);
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(host.legacyReads, 1);
        expect(rpc.calls.last, {
          'action': 'peer_list',
          'legacy': [
            {'name': 'pc', 'endpoint': 'pc:7420'},
          ],
        });
        expect(find.text('Retry'), findsNothing);
        expect(find.byKey(AppKeys.deviceRow('row')), findsOneWidget);
      },
    );

    test('unavailable legacy host differs from an empty import', () async {
      final initial = {...saved, 'legacy_imported': false};
      final rpc = _PeerRpc([initial, initial, saved]);
      final shell = ShellController(rpc);
      addTearDown(shell.dispose);
      await shell.devices.loadPersisted(_FakeDataHost(available: false));
      expect(shell.devices.stored.single.name, 'pc');
      expect(rpc.calls.single, {'action': 'peer_list'});
      await shell.devices.loadPersisted(_FakeDataHost());
      expect(rpc.calls.last, {'action': 'peer_list', 'legacy': []});
    });

    final fingerprint = 'cd' * 32;
    final current = {
      'peer_id': _backupId,
      'peer_fingerprint': fingerprint,
      'revision': 1,
      'base_hash': 'first',
      'available': _available,
      'permissions': ['inventory'],
    };
    final revoked = {
      ...current,
      'revision': 2,
      'base_hash': 'second',
      'permissions': <String>[],
    };
    const readGrant = {'action': 'peer_permissions', 'peer_id': _backupId};
    final edit = find.byKey(AppKeys.devicePermissions(_backupId));
    final inventory = find.byKey(AppKeys.pairingPermission('inventory'));
    final submit = find.byKey(AppKeys.pairingContinue);
    Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    void expectSelection(WidgetTester tester, Set<String> selected) {
      for (final id in _available) {
        final box = find.byKey(AppKeys.pairingPermission(id));
        expect(
          tester.widget<CheckboxListTile>(box).value,
          selected.contains(id),
        );
      }
    }

    Future<_PeerRpc> settings(WidgetTester tester, List<Object> replies) async {
      final rpc = _PeerRpc([
        {
          'legacy_imported': true,
          'peers': [peer, withoutAddress],
        },
        ...replies,
      ]);
      tester.view.physicalSize = const Size(480, 2800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(UpgradeAllApp(getter: rpc));
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byKey(AppKeys.openSettings).first);
      expect(find.byKey(AppKeys.settingsDevicesRow), findsOneWidget);
      return rpc;
    }

    Future<_PeerRpc> devices(WidgetTester tester, List<Object> replies) async {
      final rpc = await settings(tester, replies);
      await tapAndSettle(tester, find.byKey(AppKeys.settingsDevicesRow));
      expect(find.byKey(AppKeys.devicesRoute), findsOneWidget);
      expect(find.text('Paired · Connection unknown'), findsOneWidget);
      expect(find.text('Unavailable · Pairing pending'), findsOneWidget);
      expect(find.text('Device permissions'), findsOneWidget);
      return rpc;
    }

    final interval = find.byKey(AppKeys.peerReconcile);
    final seconds = find.byKey(AppKeys.peerReconcileSeconds);
    final saveInterval = find.byKey(AppKeys.peerReconcileSave);
    const readInterval = {'action': 'peer_reconcile'};

    testWidgets('edit the local inventory interval or disable it with zero', (
      tester,
    ) async {
      final rpc = await settings(tester, [
        {'seconds': 0},
        {'seconds': 120},
        {'seconds': 120},
        {'seconds': 120},
        {'seconds': 0},
      ]);
      expect(rpc.calls.single, {'action': 'peer_list'});
      await tapAndSettle(tester, interval);
      expect(tester.widget<TextField>(seconds).controller!.text, '0');
      // A pending tap must not save the previous frame's value after the text changes.
      final pending = tester.widget<FilledButton>(saveInterval).onPressed!;
      await tester.enterText(seconds, '-1');
      pending();
      expect(rpc.calls.last, readInterval);
      for (final invalid in ['', '-1', '1.5', '0x10', '4294967296']) {
        await tester.enterText(seconds, invalid);
        await tester.pump();
        expect(tester.widget<FilledButton>(saveInterval).onPressed, isNull);
      }
      await tester.enterText(seconds, '120');
      await tester.pump();
      final save = tester.widget<FilledButton>(saveInterval).onPressed!;
      save();
      save();
      await tester.pumpAndSettle();
      expect(seconds, findsNothing);
      await tapAndSettle(tester, interval);
      expect(tester.widget<TextField>(seconds).controller!.text, '120');
      await tester.enterText(seconds, '60');
      await tapAndSettle(tester, find.text('Cancel'));
      await tapAndSettle(tester, interval);
      await tester.enterText(seconds, '0');
      await tester.pump();
      await tapAndSettle(tester, saveInterval);
      expect(seconds, findsNothing);
      expect(rpc.calls, [
        {'action': 'peer_list'},
        readInterval,
        {'action': 'set_peer_reconcile', 'seconds': 120},
        readInterval,
        readInterval,
        {'action': 'set_peer_reconcile', 'seconds': 0},
      ]);
    });

    testWidgets(
      'interval input keeps focus when the keyboard shrinks the dialog',
      (tester) async {
        final rpc = await settings(tester, [
          {'seconds': 0},
          {'seconds': 120},
        ]);
        await tapAndSettle(tester, interval);
        tester.view.physicalSize = const Size(360, 600);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        await tester.showKeyboard(seconds);
        tester.testTextInput.enterText('12');
        await tester.pump();
        tester.view.viewInsets = const FakeViewPadding(bottom: 250);
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .focusNode
              .hasFocus,
          isTrue,
        );
        expect(tester.widget<TextField>(seconds).controller!.text, '12');
        tester.testTextInput.enterText('120');
        await tester.pump();
        await tester.ensureVisible(saveInterval);
        await tester.pumpAndSettle();
        await tapAndSettle(tester, saveInterval);
        expect(rpc.calls.last, {
          'action': 'set_peer_reconcile',
          'seconds': 120,
        });
        expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);
      },
    );

    testWidgets('only the first interval action in a frame takes effect', (
      tester,
    ) async {
      final rpc = await settings(tester, [
        {'seconds': 0},
        {'seconds': 120},
        {'seconds': 120},
      ]);
      for (final saveFirst in [true, false]) {
        await tapAndSettle(tester, interval);
        await tester.enterText(seconds, saveFirst ? '120' : '0');
        await tester.pump();
        final save = tester.widget<FilledButton>(saveInterval).onPressed!;
        final cancel = tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Cancel'))
            .onPressed!;
        if (saveFirst) {
          save();
          cancel();
        } else {
          cancel();
          save();
        }
        await tester.pumpAndSettle();
        expect(seconds, findsNothing);
        expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);
      }
      expect(rpc.calls, [
        {'action': 'peer_list'},
        readInterval,
        {'action': 'set_peer_reconcile', 'seconds': 120},
        readInterval,
      ]);
    });

    testWidgets('a failed or malformed interval is not a saved setting', (
      tester,
    ) async {
      const error = GetterRpcException(code: -32603, message: 'storage');
      final badReads = [
        error,
        {'seconds': -1},
        {'seconds': '10'},
        {'seconds': 4294967296},
      ];
      final badWrites = [
        error,
        {'seconds': 0},
        {'seconds': 120.0},
      ];
      final rpc = await settings(tester, [
        ...badReads,
        for (final reply in badWrites) ...[
          {'seconds': 4294967295},
          reply,
        ],
      ]);
      for (var i = 0; i < badReads.length + badWrites.length; i++) {
        await tapAndSettle(tester, interval);
        expect(rpc.calls.last, readInterval);
        if (i >= badReads.length) {
          expect(
            tester.widget<TextField>(seconds).controller!.text,
            '4294967295',
          );
          await tester.enterText(seconds, '120');
          await tester.pump();
          tester.view.physicalSize = const Size(480, 480);
          await tester.pumpAndSettle();
          await tapAndSettle(tester, saveInterval);
          expect(rpc.calls.last, {
            'action': 'set_peer_reconcile',
            'seconds': 120,
          });
        }
        expect(find.textContaining('Reopen').hitTestable(), findsOneWidget);
        expect(saveInterval, findsNothing);
        await tapAndSettle(tester, find.text('Cancel'));
        tester.view.physicalSize = const Size(480, 2800);
        await tester.pumpAndSettle();
      }
      expect(rpc.calls, hasLength(1 + badReads.length + 2 * badWrites.length));
    });

    final showCopy = find.byKey(AppKeys.deviceInventory(_backupId));
    const readCopy = {'action': 'peer_inventory', 'peer_id': _backupId};
    final unknownCopy = <String, Object?>{
      'peer_id': _backupId,
      'peer_fingerprint': fingerprint,
      'cached_inventory': null,
    };
    const emptyCopy = {
      'generation': '5aeba147-f41c-4572-bb8f-bec9afa759de',
      'revision': 1,
      'captured_at_unix': 1798749100,
      'apps': <Object>[],
    };
    const app = {
      'package_id': 'android/app.one',
      'name': null,
      'installed_version': null,
      'effective_installed_version': null,
      'latest_version': null,
      'update_status': 'not_installed',
    };
    Map<String, Object?> copyWith(List<Object> apps) => {
      ...unknownCopy,
      'cached_inventory': {...emptyCopy, 'apps': apps},
    };

    testWidgets(
      'saved inventory opens on demand for a paired peer without an address',
      (tester) async {
        final rpc = await devices(tester, [
          copyWith([
            app,
            {
              ...app,
              'package_id': 'android/app.two',
              'name': 'Example',
              'installed_version': '1.0',
              'effective_installed_version': '1.1',
              'latest_version': '2.0',
              'update_status': 'available',
            },
          ]),
        ]);
        expect(find.text('Saved inventory'), findsOneWidget);
        expect(rpc.calls.single, {'action': 'peer_list'});
        await tapAndSettle(tester, showCopy);
        expect(find.text(_backupId), findsOneWidget);
        expect(find.text(fingerprint), findsOneWidget);
        expect(find.textContaining('may be out of date'), findsOneWidget);
        expect(
          find.text('Captured 2026-12-31 20:31:40 UTC · Revision 1'),
          findsOneWidget,
        );
        expect(find.text('android/app.one'), findsOneWidget);
        expect(find.text('Not installed'), findsOneWidget);
        expect(find.text('Example'), findsOneWidget);
        expect(find.text('android/app.two'), findsOneWidget);
        expect(find.text('Update available'), findsOneWidget);
        expect(find.text('Installed: 1.0 · Latest: 2.0'), findsOneWidget);
        expect(find.text('Effective installed version: 1.1'), findsOneWidget);
        tester.view.physicalSize = const Size(300, 360);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('android/app.two'),
          160,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.takeException(), isNull);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(rpc.calls, [
          {'action': 'peer_list'},
          readCopy,
        ]);
      },
    );

    testWidgets(
      'Sources shows saved inventory only with a local Getter and ignores a late read',
      (tester) async {
        const sources = ShellDestination.sources;
        await tester.pumpWidget(
          const UpgradeAllApp(initialDestination: sources),
        );
        await tester.pumpAndSettle();
        final row = find.byKey(AppKeys.sourcesDevicesRow);
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tapAndSettle(tester, row);
        expect(find.byType(DevicesSection), findsOneWidget);
        expect(find.text('Saved inventory'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());

        final first = Completer<Object>();
        final longName = 'Long name ' * 20;
        final rpc = _PeerRpc([
          {
            'legacy_imported': true,
            'peers': [peer, withoutAddress],
          },
          first.future,
          copyWith([
            {...app, 'name': longName, 'update_status': 'no_candidates'},
            {
              ...app,
              'package_id': 'android/app.two',
              'update_status': 'up_to_date',
            },
          ]),
        ]);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        await shell.devices.loadPersisted(_FakeDataHost());
        tester.view.physicalSize = const Size(320, 480);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          UpgradeAllApp(devices: shell.devices, initialDestination: sources),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tapAndSettle(tester, row);
        await tester.ensureVisible(showCopy);
        await tester.pumpAndSettle();
        expect(find.text('Saved inventory'), findsOneWidget);
        await tester.tap(showCopy);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tapAndSettle(tester, showCopy);
        first.complete(unknownCopy);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Up to date'),
          180,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Up to date').hitTestable(), findsOneWidget);
        expect(find.text('No newer version found'), findsOneWidget);
        expect(find.text(longName.trim()), findsOneWidget);
        expect(tester.takeException(), isNull);
        expect(rpc.calls, [
          {'action': 'peer_list'},
          readCopy,
          readCopy,
        ]);
      },
    );

    testWidgets(
      'saved inventory stays available while Sources loads or fails',
      (tester) async {
        final startup = Completer<GetterSnapshot>();
        final rpc = _PeerRpc([
          {
            'legacy_imported': true,
            'peers': [withoutAddress],
          },
          copyWith([app]),
          copyWith([app]),
        ], snapshot: startup.future);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        await shell.devices.loadPersisted(_FakeDataHost());
        await tester.pumpWidget(
          UpgradeAllApp(
            devices: shell.devices,
            initialDestination: ShellDestination.sources,
          ),
        );
        await tester.pump();
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        final row = find.byKey(AppKeys.sourcesDevicesRow);
        await tester.tap(row);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.ensureVisible(showCopy);
        await tester.pump();
        await tester.tap(showCopy);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('android/app.one'), findsOneWidget);
        startup.completeError(StateError('no startup snapshot'));
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Could not load your app list'), findsOneWidget);
        expect(find.byKey(AppKeys.repositoriesList), findsNothing);
        await tapAndSettle(tester, row);
        await tapAndSettle(tester, showCopy);
        expect(find.text('android/app.one'), findsOneWidget);
        expect(rpc.calls, [
          {'action': 'peer_list'},
          readCopy,
          readCopy,
        ]);
      },
    );

    testWidgets(
      'saved inventory preserves Unix seconds beyond the calendar range',
      (tester) async {
        const id = 'generic/vendor/app+1';
        await devices(tester, [
          {
            ...unknownCopy,
            'cached_inventory': {
              ...emptyCopy,
              'captured_at_unix': 8640000000001,
              'apps': [
                {...app, 'package_id': id},
              ],
            },
          },
        ]);
        await tapAndSettle(tester, showCopy);
        expect(
          find.textContaining('Unix 8640000000001 s (UTC)'),
          findsOneWidget,
        );
        expect(find.text(id), findsOneWidget);
      },
    );

    testWidgets(
      'saved inventory distinguishes missing, empty and unreadable copies',
      (tester) async {
        final invalid = [
          const GetterRpcException(code: -32603, message: 'storage'),
          {...unknownCopy}..remove('cached_inventory'),
          {
            ...copyWith([app]),
            'peer_id': _localId,
          },
          {
            ...copyWith([app]),
            'peer_fingerprint': 'bad',
          },
          {
            ...unknownCopy,
            'cached_inventory': {...emptyCopy, 'captured_at_unix': -1},
          },
          {
            ...unknownCopy,
            'cached_inventory': {...emptyCopy, 'revision': 0},
          },
          {
            ...unknownCopy,
            'cached_inventory': {...emptyCopy, 'generation': 'bad'},
          },
          copyWith([app, app]),
          for (final id in ['bad', 'android/', '/app', 'android//app'])
            copyWith([
              app,
              {...app, 'package_id': id},
            ]),
          copyWith([
            app,
            {...app, 'package_id': 'android/app.two', 'repository': 'local'},
          ]),
          copyWith([
            {...app}..remove('installed_version'),
          ]),
          copyWith([
            app,
            {...app, 'package_id': 'android/bad', 'update_status': 'invalid'},
          ]),
        ];
        final rpc = await devices(tester, [
          unknownCopy,
          copyWith([]),
          ...invalid,
          copyWith([app]),
        ]);
        for (final message in [
          'No inventory has been saved for this device.',
          'The saved inventory is empty.',
          for (final _ in invalid) 'Could not read the saved inventory.',
          'android/app.one',
        ]) {
          await tapAndSettle(tester, showCopy);
          expect(find.text(message), findsOneWidget);
          if (message != 'android/app.one') {
            expect(find.text('android/app.one'), findsNothing);
          }
          await tester.pageBack();
          await tester.pumpAndSettle();
        }
        expect(rpc.calls.skip(1), List.filled(invalid.length + 3, readCopy));
      },
    );

    final unpair = find.byKey(AppKeys.deviceUnpair(_backupId));
    final confirmUnpair = find.widgetWithText(FilledButton, 'Unpair');
    final keepAddresses = find.widgetWithText(
      CheckboxListTile,
      'Keep addresses as pending devices',
    );
    const readUnpair = {'action': 'peer_unpair', 'peer_id': _backupId};
    final preview = {
      'peer_id': _backupId,
      'peer_fingerprint': fingerprint,
      'base_hash': 'ab' * 32,
      'addresses': ['desk:7420', 'lan:7420'],
    };
    Map<String, Object?> unpairWrite(bool keep) => {
      ...readUnpair,
      'base_hash': preview['base_hash'],
      'confirm': true,
      'keep_addresses': keep,
    };

    testWidgets(
      'unpair without addresses supports cancellation and dismissal',
      (tester) async {
        final rpc = await devices(tester, [
          for (var i = 0; i < 3; i++) {...preview, 'addresses': []},
          saved,
        ]);
        expect(find.text('Unpair'), findsOneWidget);
        await tapAndSettle(tester, unpair);
        expect(keepAddresses, findsNothing);
        expect(find.text(fingerprint), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(_backupId),
          ),
          findsOneWidget,
        );
        await tapAndSettle(tester, find.text('Cancel'));
        await tapAndSettle(tester, unpair);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tapAndSettle(tester, unpair);
        await tapAndSettle(tester, confirmUnpair);
        expect(rpc.calls, [
          {'action': 'peer_list'},
          readUnpair,
          readUnpair,
          readUnpair,
          unpairWrite(false),
        ]);
        expect(unpair, findsNothing);
        expect(find.byKey(AppKeys.deviceRow('row')), findsOneWidget);
      },
    );

    for (final keep in [false, true]) {
      testWidgets('unpair uses the reviewed addresses with keep=$keep', (
        tester,
      ) async {
        final rpc = await devices(tester, [
          preview,
          {
            ...saved,
            'peers': [
              peer,
              if (keep)
                for (final host in ['desk', 'lan'])
                  {
                    ...peer,
                    'key': host,
                    'name': host,
                    'seeds': ['$host:7420'],
                  },
            ],
          },
        ]);
        await tapAndSettle(tester, unpair);
        expect(find.text('desk:7420'), findsOneWidget);
        expect(find.text('lan:7420'), findsOneWidget);
        expect(tester.widget<CheckboxListTile>(keepAddresses).value, isFalse);
        if (keep) await tapAndSettle(tester, keepAddresses);
        final confirm = tester.widget<FilledButton>(confirmUnpair).onPressed!;
        confirm();
        confirm();
        await tester.pumpAndSettle();
        expect(rpc.calls, [
          {'action': 'peer_list'},
          readUnpair,
          unpairWrite(keep),
        ]);
        expect(unpair, findsNothing);
        for (final host in ['desk', 'lan']) {
          expect(find.text('$host:7420'), keep ? findsOneWidget : findsNothing);
        }
        expect(find.text('Unpair'), findsNothing);
        expect(find.byKey(AppKeys.devicesRoute), findsOneWidget);
      });
    }

    testWidgets(
      'unpair rejects malformed previews and never retries stale writes',
      (tester) async {
        final invalid = [
          {...preview, 'peer_id': _localId},
          {...preview, 'peer_fingerprint': 'AB' * 32},
          {...preview, 'base_hash': 'short'},
          {
            ...preview,
            'addresses': [42],
          },
          {
            ...preview,
            'addresses': [' '],
          },
          storageError,
        ];
        final rpc = await devices(tester, [
          ...invalid,
          preview,
          const GetterRpcException(code: -32602, message: 'stale'),
        ]);
        for (final _ in invalid) {
          await tapAndSettle(tester, unpair);
          expect(confirmUnpair, findsNothing);
        }
        await tapAndSettle(tester, unpair);
        await tapAndSettle(tester, confirmUnpair);
        expect(find.text('Could not save device changes.'), findsOneWidget);
        expect(unpair, findsOneWidget);
        expect(confirmUnpair, findsNothing);
        expect(rpc.calls, [
          {'action': 'peer_list'},
          for (final _ in invalid) readUnpair,
          readUnpair,
          unpairWrite(false),
        ]);
      },
    );

    test(
      'unpair holds the registry busy and rejects an unchanged pairing',
      () async {
        final rpc = _PeerRpc([
          preview,
          {
            'peers': [withoutAddress],
          },
        ]);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        final registry = shell.devices;
        await expectLater(
          registry.unpair(_backupId, (_) async {
            expect(registry.busy, isTrue);
            await expectLater(registry.remove('row'), throwsStateError);
            return false;
          }),
          throwsFormatException,
        );
        expect(registry.busy, isFalse);
        expect(registry.stored, isEmpty);
        expect(rpc.calls, [readUnpair, unpairWrite(false)]);
      },
    );

    final subscription = find.byKey(AppKeys.deviceSubscription(_backupId));
    final unsubscribed = {
      'peer_id': _backupId,
      'peer_fingerprint': fingerprint,
      'base_hash': 'first',
      'inventory': false,
    };
    final subscribed = {
      ...unsubscribed,
      'base_hash': 'second',
      'inventory': true,
    };
    const readSubscription = {
      'action': 'peer_subscription',
      'peer_id': _backupId,
    };

    testWidgets('only a paired device can subscribe, even without an address', (
      tester,
    ) async {
      final rpc = await devices(tester, [
        unsubscribed,
        subscribed,
        subscribed,
        subscribed,
        {...unsubscribed, 'base_hash': 'third'},
      ]);
      expect(find.text('Inventory subscription'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(AppKeys.deviceRow('paired-$_backupId')),
          matching: subscription,
        ),
        findsOneWidget,
      );
      expect(rpc.calls.single, {'action': 'peer_list'});
      await tapAndSettle(tester, subscription);
      expect(find.text('Not subscribed'), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(_backupId),
        ),
        findsOneWidget,
      );
      final confirm = tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Subscribe'))
          .onPressed!;
      confirm();
      confirm();
      await tester.pumpAndSettle();
      await tapAndSettle(tester, subscription);
      expect(find.text('Subscribed'), findsOneWidget);
      await tapAndSettle(tester, find.text('Cancel'));
      await tapAndSettle(tester, subscription);
      await tapAndSettle(tester, find.text('Unsubscribe'));
      expect(find.byType(AlertDialog), findsNothing);
      expect(rpc.calls, [
        {'action': 'peer_list'},
        readSubscription,
        {
          'action': 'set_peer_subscription',
          'peer_id': _backupId,
          'base_hash': 'first',
          'inventory': true,
        },
        readSubscription,
        readSubscription,
        {
          'action': 'set_peer_subscription',
          'peer_id': _backupId,
          'base_hash': 'second',
          'inventory': false,
        },
      ]);
    });

    testWidgets(
      'invalid reads and stale or unconfirmed subscriptions require reopening',
      (tester) async {
        final badReads = [
          {...unsubscribed, 'peer_id': _localId},
          {...unsubscribed, 'peer_fingerprint': 'zz' * 32},
          {...unsubscribed, 'base_hash': ''},
          {...unsubscribed, 'inventory': 'false'},
        ];
        final badWrites = [
          const GetterRpcException(code: -32602, message: 'stale'),
          {...subscribed, 'peer_id': _localId},
          {...subscribed, 'peer_fingerprint': 'ab' * 32},
          {...subscribed, 'inventory': false},
          {...subscribed, 'base_hash': 'first'},
        ];
        final rpc = await devices(tester, [
          ...badReads,
          for (final reply in badWrites) ...[unsubscribed, reply],
        ]);
        for (var i = 0; i < badReads.length + badWrites.length; i++) {
          await tapAndSettle(tester, subscription);
          expect(rpc.calls.last, readSubscription);
          if (i >= badReads.length) {
            tester.view.physicalSize = const Size(480, 480);
            await tester.pumpAndSettle();
            await tapAndSettle(tester, find.text('Subscribe'));
            expect(rpc.calls.last['action'], 'set_peer_subscription');
          }
          expect(find.textContaining('Reopen').hitTestable(), findsOneWidget);
          expect(find.text('Subscribe'), findsNothing);
          await tapAndSettle(tester, find.text('Cancel'));
          tester.view.physicalSize = const Size(480, 2800);
          await tester.pumpAndSettle();
        }
        expect(
          rpc.calls,
          hasLength(1 + badReads.length + 2 * badWrites.length),
        );
      },
    );

    testWidgets('revoke all access without an address or a change to presets', (
      tester,
    ) async {
      final rpc = await devices(tester, [
        current,
        revoked,
        revoked,
        {'available': _available, 'permissions': _available},
      ]);
      await tapAndSettle(tester, edit);
      expect(rpc.calls.last, readGrant);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(_backupId),
        ),
        findsOneWidget,
      );
      expect(find.text(fingerprint), findsOneWidget);
      expect(find.byKey(AppKeys.pairingVerified), findsNothing);
      expectSelection(tester, {'inventory'});
      await tapAndSettle(tester, inventory);
      final save = tester.widget<FilledButton>(submit).onPressed!;
      save();
      save();
      await tester.pumpAndSettle();
      expect(rpc.calls.last, {
        'action': 'set_peer_permissions',
        'peer_id': _backupId,
        'base_hash': 'first',
        'permissions': <String>[],
      });
      expect(find.text('Paired · Connection unknown'), findsOneWidget);
      await tapAndSettle(tester, edit);
      expect(rpc.calls.last, readGrant);
      expectSelection(tester, {});
      await tester.tap(inventory);
      await tapAndSettle(tester, find.text('Cancel'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapAndSettle(tester, find.byKey(AppKeys.pairingDefaults));
      expectSelection(tester, _available.toSet());
      expect(rpc.calls.map((call) => call['action']), [
        'peer_list',
        'peer_permissions',
        'set_peer_permissions',
        'peer_permissions',
        'pairing_permissions',
      ]);
    });

    testWidgets(
      'a stale permission edit needs a new review, never an automatic retry',
      (tester) async {
        final rpc = await devices(tester, [
          current,
          const GetterRpcException(code: -32602, message: 'stale'),
          revoked,
          {...current, 'peer_id': _localId},
        ]);
        await tapAndSettle(tester, edit);
        await tapAndSettle(
          tester,
          find.byKey(AppKeys.pairingPermission('cache')),
        );
        await tapAndSettle(tester, submit);
        expect(rpc.calls.last, {
          'action': 'set_peer_permissions',
          'peer_id': _backupId,
          'base_hash': 'first',
          'permissions': ['inventory', 'cache'],
        });
        expect(find.textContaining('Reopen'), findsOneWidget);
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        await tapAndSettle(tester, find.text('Cancel'));
        await tapAndSettle(tester, edit);
        expect(rpc.calls.last, readGrant);
        expectSelection(tester, {});
        await tapAndSettle(tester, find.text('Cancel'));
        await tapAndSettle(tester, edit);
        expect(
          find.text('Could not load pairing permissions.'),
          findsOneWidget,
        );
        expect(tester.widget<FilledButton>(submit).onPressed, isNull);
        expect(
          rpc.calls.where((c) => c['action'] == 'set_peer_permissions'),
          hasLength(1),
        );
      },
    );

    testWidgets('a save reply for a different key cannot confirm revocation', (
      tester,
    ) async {
      final rpc = await devices(tester, [
        current,
        {...revoked, 'peer_fingerprint': 'ab' * 32},
      ]);
      await tapAndSettle(tester, edit);
      await tapAndSettle(tester, inventory);
      tester.view.physicalSize = const Size(480, 480);
      await tester.pumpAndSettle();
      expect(submit.hitTestable(), findsOneWidget);
      await tapAndSettle(tester, submit);
      expect(find.textContaining('Reopen').hitTestable(), findsOneWidget);
      expect(find.text(fingerprint), findsOneWidget);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      expect(rpc.calls.last['action'], 'set_peer_permissions');
    });

    testWidgets(
      'only a live pairing asks for a fingerprint check; saving for later stays separate',
      (tester) async {
        final here = 'ab' * 32;
        final there = 'cd' * 32;
        Map<String, Object> offer(String id) => {
          'pairing': {
            'pairing_id': id,
            'address': 'pc:7420',
            'peer_id': _backupId,
            'local_fingerprint': here,
            'peer_fingerprint': there,
            'available': _available,
            'permissions': ['inventory'],
          },
        };
        // The device label can be identical to a different address on the device.
        const desk = (key: 'row', name: 'pc-lan:7420', address: 'pc:7420');
        const lan = (key: 'lan', name: 'pc-lan:7420', address: 'pc-lan:7420');
        Map<String, Object> paired({bool alternate = false}) => {
          'legacy_imported': true,
          'peers': [
            {
              ...peer,
              'name': desk.name,
              'id': _backupId,
              'permissions': <String>[],
              'seeds': [desk.address, if (alternate) lan.address],
              'manual': [
                for (final hint in [desk, if (alternate) lan])
                  {'key': hint.key, 'name': hint.name, 'address': hint.address},
              ],
            },
          ],
        };
        final rpc = _PeerRpc([
          const GetterRpcException(code: -32602, message: 'invalid'),
          const GetterRpcException(code: -32001, message: 'unavailable'),
          const GetterRpcException(code: -32010, message: 'unreachable'),
          const GetterRpcException(code: -32011, message: 'wrong key'),
          const GetterRpcException(code: -32012, message: 'one-sided'),
          offer('first'),
          const GetterRpcException(code: -32013, message: 'cancelled'),
          offer('second'),
          const GetterRpcException(code: -32014, message: 'unconfirmed'),
          saved,
          const GetterRpcException(code: -32602, message: 'invalid'),
          {
            'peers': [
              {...peer, 'name': 'laptop'},
            ],
            'legacy_imported': true,
          },
          empty,
          offer('third'),
          {'paired': true},
          paired(),
          {'paired': true},
          paired(alternate: true),
          paired(),
          {'paired': true},
          storageError,
          saved,
        ]);
        final shell = ShellController(rpc);
        addTearDown(shell.dispose);
        tester.view.physicalSize = const Size(500, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ShellScope(
              controller: shell,
              child: Scaffold(
                body: ListView(children: const [DevicesSection()]),
              ),
            ),
          ),
        );
        Future<void> tap(Key key) async {
          await tester.tap(find.byKey(key));
          await tester.pumpAndSettle();
        }

        Future<void> add() async {
          await tester.tap(find.text('Add device'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byKey(AppKeys.deviceNameField), 'pc');
          await tester.enterText(find.byKey(AppKeys.deviceUrlField), 'pc:7420');
        }

        await tester.pumpAndSettle();
        await add();
        const request = {
          'action': 'peer_save',
          'name': 'pc',
          'address': 'pc:7420',
          'force': false,
        };
        final cache = AppKeys.pairingPermission('cache');
        for (final text in [
          'Check the device name',
          'unavailable',
          'reach',
          'does not match',
          'Pairing records differ',
        ]) {
          await tap(AppKeys.deviceDialogSave);
          expect(rpc.calls.last, request);
          expect(find.byKey(cache), findsNothing);
          expect(find.textContaining(text), findsOneWidget);
        }
        await tap(AppKeys.deviceDialogSave);
        expect(find.text(_backupId), findsOneWidget);
        expect(find.text(here), findsOneWidget);
        expect(find.text(there), findsOneWidget);
        expect(
          tester
              .widget<FilledButton>(find.byKey(AppKeys.pairingContinue))
              .onPressed,
          isNull,
        );
        expect(
          tester.widget<CheckboxListTile>(find.byKey(cache)).value,
          isFalse,
        );
        await tap(cache);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(rpc.calls.last, {
          'action': 'peer_decide',
          'pairing_id': 'first',
        });
        expect(find.byKey(AppKeys.deviceDialogStatus), findsNothing);
        await tap(AppKeys.deviceDialogSave);
        expect(
          tester.widget<CheckboxListTile>(find.byKey(cache)).value,
          isFalse,
        );
        await tap(cache);
        await tap(AppKeys.pairingVerified);
        await tap(AppKeys.pairingContinue);
        expect(rpc.calls.last, {
          'action': 'peer_decide',
          'pairing_id': 'second',
          'peer_fingerprint': there,
          'permissions': ['inventory', 'cache'],
        });
        expect(shell.devices.stored, isEmpty);
        expect(find.byKey(AppKeys.deviceDialogStatus), findsOneWidget);
        await tap(AppKeys.deviceSaveLater);
        expect(rpc.calls.last, {...request, 'force': true});
        expect(find.text('Unavailable · Pairing pending'), findsOneWidget);
        await tap(AppKeys.deviceEdit('row'));
        await tester.enterText(find.byKey(AppKeys.deviceNameField), '');
        await tap(AppKeys.deviceDialogSave);
        expect(shell.devices.stored.single.name, 'pc');
        expect(find.byKey(AppKeys.deviceDialogStatus), findsOneWidget);
        await tester.enterText(find.byKey(AppKeys.deviceNameField), 'laptop');
        await tap(AppKeys.deviceDialogSave);
        expect(rpc.calls.last, {
          ...request,
          'name': 'laptop',
          'force': true,
          'key': 'row',
        });
        expect(find.text('laptop'), findsOneWidget);
        await tap(AppKeys.deviceRemove('row'));
        expect(rpc.calls.last, {'action': 'peer_remove', 'key': 'row'});
        expect(find.byKey(AppKeys.deviceRow('row')), findsNothing);
        await add();
        await tester.enterText(find.byKey(AppKeys.deviceNameField), desk.name);
        await tap(AppKeys.deviceDialogSave);
        await tap(AppKeys.pairingPermission('inventory'));
        await tap(AppKeys.pairingVerified);
        final confirm = tester
            .widget<FilledButton>(find.byKey(AppKeys.pairingContinue))
            .onPressed!;
        confirm();
        confirm();
        await tester.pumpAndSettle();
        expect(rpc.calls[rpc.calls.length - 2], {
          'action': 'peer_decide',
          'pairing_id': 'third',
          'peer_fingerprint': there,
          'permissions': <String>[],
        });
        expect(rpc.calls.last, {'action': 'peer_list'});
        expect(find.byKey(AppKeys.deviceNameField), findsNothing);
        expect(find.text('Paired · Connection unknown'), findsOneWidget);
        expect(find.text(_backupId), findsOneWidget);
        expect(find.text('pc:7420'), findsOneWidget);
        expect(shell.devices.endpoints, [shell.devices.local]);
        await add();
        await tester.enterText(find.byKey(AppKeys.deviceNameField), lan.name);
        await tester.enterText(find.byKey(AppKeys.deviceUrlField), lan.address);
        await tap(AppKeys.deviceDialogSave);
        expect(rpc.calls[rpc.calls.length - 2], {
          ...request,
          'name': lan.name,
          'address': lan.address,
        });
        expect(rpc.calls.last, {'action': 'peer_list'});
        expect(find.byKey(AppKeys.pairingVerified), findsNothing);
        expect(find.byKey(AppKeys.deviceNameField), findsNothing);
        expect(find.text(_backupId), findsOneWidget);
        expect(
          find.text(lan.address),
          findsNWidgets(2),
          reason:
              'Show the address by its own controls, not only as the device title',
        );
        expect(find.text(desk.address), findsOneWidget);
        await tap(AppKeys.deviceRemove(lan.key));
        expect(rpc.calls.last, {'action': 'peer_remove', 'key': lan.key});
        expect(find.byKey(AppKeys.deviceRemove(lan.key)), findsNothing);
        expect(find.text(desk.name), findsOneWidget);
        expect(find.text(desk.address), findsOneWidget);
        await add();
        await tap(AppKeys.deviceDialogSave);
        expect(rpc.calls.last, {'action': 'peer_list'});
        expect(find.byKey(AppKeys.deviceNameField), findsNothing);
        expect(find.text('Could not load the device list.'), findsOneWidget);
        expect(find.text(desk.address), findsOneWidget);
        await add();
        await tap(AppKeys.deviceSaveLater);
        expect(
          rpc.calls.where((call) => call['action'] == 'peer_decide'),
          hasLength(3),
        );
        expect(rpc.calls.last, {...request, 'force': true});
        expect(find.text('Could not load the device list.'), findsOneWidget);
        expect(find.byKey(AppKeys.deviceRow('row')), findsOneWidget);
      },
    );
  });
}

class _PeerRpc extends FakeGetterAdapter implements LocalGetterRpcClient {
  _PeerRpc(this.results, {this.snapshot});
  final List<Object> results;
  final Future<GetterSnapshot>? snapshot;

  @override
  Future<GetterSnapshot> loadSnapshot() => snapshot ?? super.loadSnapshot();
  final calls = <Map<String, Object?>>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const {},
  ]) async {
    expect(method, 'local.settings');
    calls.add(params);
    final result = results.removeAt(0);
    if (result is Exception) throw result;
    return result;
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
    expect(method, isNot('local.settings'));
    if (method == 'backup.restore') {
      expect(jsonEncode(params), isNot(contains('node_id_file')));
      expect(jsonEncode(params), isNot(contains(_backupId)));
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
          'node_id_file': _backup['node_id_file'],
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
