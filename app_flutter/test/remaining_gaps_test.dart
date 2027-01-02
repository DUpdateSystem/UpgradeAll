import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/backup_bundle.dart';
import 'package:upgradeall/data/data_host_client.dart';
import 'package:upgradeall/data/desktop_data_host_client_io.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/data/server_tls_rpc.dart';
import 'package:upgradeall/features/settings/data_backup_page.dart';
import 'package:upgradeall/features/settings/network_tls_settings_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeRpc implements GetterRpcClient {
  _FakeRpc({
    this.serverControlAvailable = true,
    this.deviceInstalledResponse,
  });

  final bool serverControlAvailable;
  final Map<String, Object?>? deviceInstalledResponse;
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];

  String tlsPriority = 'system';
  String tlsExtraCa = '';
  bool expose = false;
  String bind = '';
  bool allowlistEnabled = false;
  List<String> allowIps = <String>[];
  bool running = false;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, Map<String, Object?>.of(params)));
    switch (method) {
      case 'config.get':
        final name = params['name'];
        return <String, Object?>{
          'variable': <String, Object?>{
            'name': name,
            'value': name == 'TLS_CERT_PRIORITY' ? tlsPriority : tlsExtraCa,
          },
        };
      case 'file.read':
        return <String, Object?>{
          'path': params['path'],
          'exists': true,
          'readonly': false,
          'bytes': '',
          'base_hash': 'hash-1',
        };
      case 'config.set':
        if (params['name'] == 'TLS_CERT_PRIORITY') {
          tlsPriority = params['value'] as String? ?? 'system';
        } else if (params['name'] == 'TLS_EXTRA_CA_CERTS') {
          final v = params['value'];
          tlsExtraCa = v is List ? v.join(':') : (v as String? ?? '');
        }
        return <String, Object?>{'ok': true, 'path': 'etc/portage/make.conf.lua'};
      case 'rpc.server.status':
        if (!serverControlAvailable) {
          throw const GetterRpcException(code: -32601, message: 'method not found');
        }
        return <String, Object?>{
          'running': running,
          'local_addr': running ? '127.0.0.1:7420' : null,
          'settings': <String, Object?>{
            'expose': expose,
            'bind': bind.isEmpty ? null : bind,
            'effective_bind': expose ? '0.0.0.0:7420' : '127.0.0.1:7420',
            'allowlist_enabled': allowlistEnabled,
            'allow_ips': allowIps,
            'token_set': false,
          },
        };
      case 'rpc.server.config.set':
        expose = params['expose'] == true;
        bind = params['bind'] as String? ?? '';
        allowlistEnabled = params['allowlist_enabled'] == true;
        final rawIps = params['allow_ips'];
        allowIps = rawIps is List ? rawIps.cast<String>() : <String>[];
        return <String, Object?>{'ok': true};
      case 'world.list':
        return <String, Object?>{
          'entries': <Object?>[
            <String, Object?>{
              'package_id': 'android/com.example.app',
              'repository': 'official',
            },
          ],
        };
      case 'device.installed':
        if (deviceInstalledResponse == null) {
          throw const GetterRpcException(code: -32601, message: 'method not found');
        }
        return deviceInstalledResponse;
      case 'backup.restore':
        final replace = params['replace'] == true;
        return <String, Object?>{
          'restored': <String>['var/lib/portage/world'],
          'skipped': <String>[],
          'removed': replace ? <String>['etc/portage/package.mask/old.mask'] : <String>[],
          'warnings': <Object?>[],
          'permissions_restored': false,
        };
      default:
        throw GetterRpcException(code: -32601, message: 'unknown $method');
    }
  }
}

class _FakeRemoteClient extends RemoteGetterRpcClient {
  _FakeRemoteClient(this._rpc)
    : super(parseRemoteEndpoint('127.0.0.1:7420')!);

  final _FakeRpc _rpc;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => _rpc.jsonRpc(method, params);
}

class _StubDataHost implements DataHostClient {
  _StubDataHost({this.importContent});

  final String? importContent;

  @override
  Future<Map<String, Object?>> exportBackupDocument({
    required String content,
    required String suggestedName,
  }) async => const <String, Object?>{'status': 'success'};

  @override
  Future<Map<String, Object?>> importBackupDocument() async =>
      importContent == null
          ? const <String, Object?>{'status': 'cancelled'}
          : <String, Object?>{'status': 'success', 'content': importContent};

  @override
  Future<WebDavSettings> webdavConfig() async => const WebDavSettings();

  @override
  Future<WebDavSettings> setWebdavConfig({
    required String url,
    required String path,
    required String filename,
    required String username,
    String? password,
  }) async => const WebDavSettings();

  @override
  Future<Map<String, Object?>> webdavTest() async => const <String, Object?>{'ok': true};

  @override
  Future<Map<String, Object?>> webdavUpload({
    required String content,
    String? filename,
  }) async => const <String, Object?>{'ok': true};

  @override
  Future<Map<String, Object?>> webdavDownload({String? filename}) async =>
      const <String, Object?>{'ok': false};

  @override
  Future<Map<String, Object?>> webdavList() async =>
      const <String, Object?>{'ok': true, 'files': <String>[]};

  @override
  Future<List<RemoteDeviceRecord>?> remoteDevices() async =>
      const <RemoteDeviceRecord>[];

  @override
  Future<bool> saveRemoteDevices(List<RemoteDeviceRecord> devices) async => true;

  @override
  Future<void> putSecret(String ref, String value) async {}

  @override
  Future<void> deleteSecret(String ref) async {}

  @override
  Future<bool> hasSecret(String ref) async => false;
}

Widget _wrap(Widget child, {AppSettings? settings, Locale locale = const Locale('en')}) {
  final appSettings = settings ?? AppSettings();
  return AppSettingsScope(
    settings: appSettings,
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  group('Item 1: Server expose, IP allowlist, TLS policy & custom CA', () {
    test('IP/CIDR and bind address validation', () {
      expect(isValidIpOrCidr('127.0.0.1'), isTrue);
      expect(isValidIpOrCidr('192.168.1.0/24'), isTrue);
      expect(isValidIpOrCidr('::1'), isTrue);
      expect(isValidIpOrCidr('fd00::/8'), isTrue);
      expect(isValidIpOrCidr('192.168.1.1/33'), isFalse);
      expect(isValidIpOrCidr('not-an-ip'), isFalse);
      expect(isValidIpOrCidr(''), isFalse);

      expect(isValidBindAddress(''), isTrue);
      expect(isValidBindAddress('127.0.0.1:7420'), isTrue);
      expect(isValidBindAddress('0.0.0.0:8080'), isTrue);
      expect(isValidBindAddress('[::1]:7420'), isTrue);
      expect(isValidBindAddress('127.0.0.1:99999'), isFalse);
      expect(isValidBindAddress('bad-bind'), isFalse);
    });

    testWidgets('NetworkTlsSettingsPage saves TLS policy and server expose settings', (
      tester,
    ) async {
      final rpc = _FakeRpc();
      await tester.pumpWidget(_wrap(NetworkTlsSettingsPage(rpc: rpc)));
      await tester.pumpAndSettle();

      // Switch TLS priority to Built-in first
      await tester.tap(find.text('Built-in first'));
      await tester.pumpAndSettle();

      // Add custom CA cert path
      await tester.tap(find.byKey(AppKeys.tlsAddCaButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '/etc/ssl/custom-ca.pem');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      // Save TLS settings
      await tester.tap(find.text('Save TLS settings'));
      await tester.pumpAndSettle();
      expect(rpc.tlsPriority, 'builtin');
      expect(rpc.tlsExtraCa, '/etc/ssl/custom-ca.pem');

      // Enable server expose & allowlist
      await tester.ensureVisible(find.byKey(AppKeys.serverExposeSwitch));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.serverExposeSwitch));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(AppKeys.serverAllowlistSwitch));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.serverAllowlistSwitch));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(AppKeys.serverAddIpButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.serverAddIpButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '10.0.0.0/24');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(AppKeys.serverSaveButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.serverSaveButton));
      await tester.pumpAndSettle();
      expect(rpc.expose, isTrue);
      expect(rpc.allowlistEnabled, isTrue);
      expect(rpc.allowIps, <String>['10.0.0.0/24']);
    });
    testWidgets('NetworkTlsSettingsPage handles unavailable local RPC server gracefully', (
      tester,
    ) async {
      final rpc = _FakeRpc(serverControlAvailable: false);
      await tester.pumpWidget(_wrap(NetworkTlsSettingsPage(rpc: rpc)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.serverExposeSwitch), findsNothing);
      expect(
        find.textContaining('only available when running against a local getter'),
        findsOneWidget,
      );
    });
  });

  group('Item 2: Real remote device installed-status API', () {
    test('RemoteGetterAdapter shows real installed version when available', () async {
      final rpc = _FakeRpc(
        deviceInstalledResponse: <String, Object?>{
          'available': true,
          'installed_versions': <String, Object?>{
            'android/com.example.app': '2.3.4',
          },
        },
      );
      final adapter = RemoteGetterAdapter(
        _FakeRemoteClient(rpc),
        displayName: 'Phone',
      );
      final snap = await adapter.loadSnapshot();
      expect(snap.apps, hasLength(1));
      expect(snap.apps.first.installedVersion, '2.3.4');
    });

    test('RemoteGetterAdapter honestly reports unknown when server has no inventory', () async {
      final rpc = _FakeRpc(
        deviceInstalledResponse: <String, Object?>{
          'available': false,
          'installed_versions': <String, Object?>{},
        },
      );
      final adapter = RemoteGetterAdapter(
        _FakeRemoteClient(rpc),
        displayName: 'Headless',
      );
      final snap = await adapter.loadSnapshot();
      expect(snap.apps, hasLength(1));
      expect(snap.apps.first.installedVersion, isNull);
      expect(snap.apps.first.updateStatus, 'unknown');
      expect(snap.updateStatusKnown, isFalse);
    });
  });

  group('Item 3: Backup enhancements', () {
    test('sanitizeBackupAppPreferences keeps non-secret UI prefs and strips secrets', () {
      final cleaned = sanitizeBackupAppPreferences(<String, Object?>{
        'theme_mode': 'dark',
        'use_dynamic_color': false,
        'locale': 'zh',
        'http_timeout_seconds': 45,
        'webdav_password': 'secret!',
        'auth_token': 'tok_123',
        'unknown_key': 'drop_me',
      });
      expect(cleaned, <String, Object?>{
        'theme_mode': 'dark',
        'use_dynamic_color': false,
        'locale': 'zh',
        'http_timeout_seconds': 45,
      });
    });

    test(
      'desktop legacy address migration rejects malformed rows and ignores token state',
      () async {
        final dir = await Directory.systemTemp.createTemp('upa_devices_test_');
        addTearDown(() => dir.delete(recursive: true));
        final host = DesktopDataHostClient(configDir: dir);
        expect(await host.remoteDevices(), isEmpty);
        final file = File('${dir.path}/remote_devices.json');
        const row =
            '{"id":"old","name":"work","endpoint":"desk:7420","has_token":true}';
        for (final data in ['{}', '[$row, null]', '[{"name":"broken"}]']) {
          await file.writeAsString(data);
          await expectLater(host.remoteDevices(), throwsFormatException);
        }
        await file.writeAsString('[$row]');
        final device = (await host.remoteDevices())!.single;
        expect(device.endpoint, 'desk:7420');
        expect(device.hasToken, isFalse);
        expect(await file.readAsString(), '[$row]');
      },
    );

    test('DesktopDataHostClient performs WebDAV PROPFIND, PUT, GET with Basic auth', () async {
      final prevOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = prevOverrides);
      String? stored;
      String? seenAuth;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((req) async {
        seenAuth = req.headers.value(HttpHeaders.authorizationHeader);
        if (req.method == 'PUT') {
          stored = await utf8.decoder.bind(req).join();
          req.response.statusCode = 201;
          await req.response.close();
        } else if (req.method == 'GET') {
          req.response.statusCode = stored == null ? 404 : 200;
          if (stored != null) req.response.write(stored);
          await req.response.close();
        } else if (req.method == 'PROPFIND') {
          req.response.statusCode = 207;
          req.response.write(
            '<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">'
            '<d:response><d:href>/dav/upgradeall-backup.json</d:href></d:response>'
            '</d:multistatus>',
          );
          await req.response.close();
        } else {
          req.response.statusCode = 405;
          await req.response.close();
        }
      });

      final tempDir = await Directory.systemTemp.createTemp('upa_webdav_test_');
      addTearDown(() => tempDir.delete(recursive: true));

      final host = DesktopDataHostClient(configDir: tempDir);
      final saved = await host.setWebdavConfig(
        url: 'http://127.0.0.1:${server.port}',
        path: 'dav',
        filename: 'upgradeall-backup.json',
        username: 'alice',
        password: 'pw',
      );
      expect(saved.ok, isTrue);
      expect(saved.hasPassword, isTrue);

      final upload = await host.webdavUpload(content: '{"ok":true}');
      expect(upload['ok'], isTrue);
      expect(seenAuth, startsWith('Basic '));

      final listed = await host.webdavList();
      expect(listed['ok'], isTrue);
      expect(listed['files'], <String>['upgradeall-backup.json']);

      final download = await host.webdavDownload();
      expect(download['ok'], isTrue);
      expect(download['content'], '{"ok":true}');
    });

    testWidgets('DataBackupPage opt-in Replace mode requires confirmation and restores prefs', (
      tester,
    ) async {
      final rpc = _FakeRpc();
      final settings = AppSettings();
      final bundle = const BackupBundle(
        files: <BackupFile>[
          BackupFile(path: 'var/lib/portage/world', content: 'android/com.a\n'),
        ],
        appPreferences: <String, Object?>{
          'theme_mode': 'dark',
          'locale': 'zh',
        },
      );
      final host = _StubDataHost(importContent: bundle.encode());

      await tester.pumpWidget(
        _wrap(DataBackupPage(getter: rpc, host: host), settings: settings),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppKeys.backupImport));
      await tester.pumpAndSettle();

      // Enable opt-in Replace mode
      await tester.tap(find.byKey(AppKeys.backupReplaceSwitch));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.backupRestoreConfirm));
      await tester.pumpAndSettle();

      // Explicit destructive confirmation dialog must appear
      expect(find.byKey(AppKeys.backupReplaceConfirm), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.backupReplaceConfirm));
      await tester.pumpAndSettle();

      final restoreCall = rpc.calls.firstWhere((c) => c.$1 == 'backup.restore');
      expect(restoreCall.$2['replace'], isTrue);
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.localeOverride, const Locale('zh'));
      expect(find.textContaining('Removed 1 extra file.'), findsOneWidget);
      expect(find.textContaining('App preferences restored.'), findsOneWidget);
    });
  });

  group('Item 4: setupQuickStart wording cleanup', () {
    testWidgets('replaces 一键启用 / Quick enable with clear wording', (tester) async {
      late AppLocalizations en;
      late AppLocalizations zh;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) {
              en = AppLocalizations.of(ctx);
              return const SizedBox.shrink();
            },
          ),
          locale: const Locale('en'),
        ),
      );
      expect(en.setupQuickStart, 'Enable without sign-in');

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) {
              zh = AppLocalizations.of(ctx);
              return const SizedBox.shrink();
            },
          ),
          locale: const Locale('zh'),
        ),
      );
      expect(zh.setupQuickStart, '免登录直接启用');
      expect(zh.setupQuickStart.contains('一键启用'), isFalse);
    });
  });
}
