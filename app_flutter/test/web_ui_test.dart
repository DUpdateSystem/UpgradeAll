import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/web/web_getter_adapter.dart';
import 'package:upgradeall/web/web_session_gate.dart';
import 'package:upgradeall/web/web_storage.dart';

class _FakeWebRpcClient implements GetterRpcClient {
  _FakeWebRpcClient({required this.validToken, required this.token});

  final String validToken;
  final String token;
  bool failWorldList = false;
  int calls = 0;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls++;
    if (token != validToken) {
      throw const GetterRpcException(
        code: -32001,
        message: 'Unauthorized: invalid or missing token.',
      );
    }
    if (method == 'world.list') {
      if (failWorldList) {
        throw const GetterRpcException(
          code: -32603,
          message: 'Server temporarily unreachable',
        );
      }
      return <String, Object?>{
        'entries': <Map<String, Object?>>[
          <String, Object?>{
            'package_id': 'github/UpgradeAll',
            'repository': 'official',
          },
          <String, Object?>{
            'package_id': 'fdroid/org.fdroid.fdroid',
            'repository': 'fdroid',
          },
        ],
      };
    }
    if (method == 'repo.list') {
      return <String, Object?>{
        'repositories': <Map<String, Object?>>[
          <String, Object?>{
            'id': 'official',
            'name': 'official',
            'priority': 10,
            'api_version': '1',
          },
        ],
      };
    }
    if (method == 'permissions.list') {
      return <String, Object?>{'permissions': <Object?>[]};
    }
    return <String, Object?>{};
  }
}

class _CatalogWebRpcClient extends _FakeWebRpcClient {
  _CatalogWebRpcClient() : super(validToken: 'good', token: 'good');

  bool failCatalog = false;
  Completer<void>? checkGate;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    if (method == 'repo.packages') {
      if (failCatalog) {
        throw const GetterRpcException(
          code: -32603,
          message: 'Catalog unavailable',
        );
      }
      return <String, Object?>{
        'packages': <Object?>[
          <String, Object?>{
            'repo': 'other',
            'id': 'github/UpgradeAll',
            'display_name': 'Other repository name',
          },
          <String, Object?>{
            'repo': 'official',
            'id': 'github/UpgradeAll',
            'display_name': 'UpgradeAll Catalog',
          },
        ],
      };
    }
    if (method == 'package.check_update') {
      await checkGate?.future;
      return <String, Object?>{
        'package': <String, Object?>{
          'id': 'github/UpgradeAll',
          'name': 'UpgradeAll',
          'repository': 'official',
        },
        'update': <String, Object?>{
          'package_id': 'github/UpgradeAll',
          'status': 'update_available',
          'selected': <String, Object?>{
            'candidate': <String, Object?>{'version': '2.3.15'},
          },
          'actions': <Object?>[],
        },
      };
    }
    return super.jsonRpc(method, params);
  }
}

void main() {
  test(
    'defaultSameOriginRpcEndpoint derives rpc from document base (root and subpath)',
    () {
      final rootEp = defaultSameOriginRpcEndpoint(
        Uri.parse('http://192.168.1.10:7420/'),
      );
      expect(rootEp.httpUri.toString(), 'http://192.168.1.10:7420/rpc');
      expect(rootEp.port, 7420);

      final subpathEp = defaultSameOriginRpcEndpoint(
        Uri.parse('https://upa.example.com/upgradeall/'),
      );
      expect(
        subpathEp.httpUri.toString(),
        'https://upa.example.com/upgradeall/rpc',
      );
      expect(subpathEp.port, 443);
    },
  );

  test(
    'WebGetterAdapter implements real GetterAdapter (no FakeGetterAdapter), loads repos, uses unknown status, and fails honestly on unsupported ops',
    () async {
      final storage = InMemoryWebSessionStorage();
      final rpc = _FakeWebRpcClient(validToken: 'good', token: 'good');
      final adapter = WebGetterAdapter(
        client: rpc,
        storage: storage,
        displayName: 'server.local',
      );

      expect(adapter, isNot(isA<FakeGetterAdapter>()));
      expect(adapter.supportsLegacyRoomImport, isFalse);
      expect(adapter.supportsInstalledAutogen, isFalse);
      expect(adapter.supportsPlatformInstallPreparation, isFalse);

      expect(adapter.readCachedSnapshot(), isNull);
      final snap = await adapter.loadSnapshot();
      expect(snap.apps.length, 2);
      expect(snap.apps.first.id, 'github/UpgradeAll');
      expect(snap.apps.first.updateStatus, 'unknown');
      expect(snap.repositories.length, 1);
      expect(snap.repositories.first.id, 'official');

      // Cached snapshot preserves both apps and repositories.
      final cached = adapter.readCachedSnapshot();
      expect(cached, isNotNull);
      expect(cached!.apps.length, 2);
      expect(cached.repositories.length, 1);

      // Refresh error propagates honestly instead of silently returning stale cache.
      rpc.failWorldList = true;
      await expectLater(
        adapter.loadSnapshot(),
        throwsA(isA<GetterRpcException>()),
      );

      // Unsupported local/Android actions fail honestly.
      await expectLater(
        adapter.submitRuntimeAction('act-1'),
        throwsA(isA<GetterBridgeException>()),
      );
      await expectLater(
        adapter.previewInstalledAutogen(),
        throwsA(isA<GetterBridgeException>()),
      );
      await expectLater(
        adapter.prepareInstall('github/UpgradeAll'),
        throwsA(isA<UnsupportedError>()),
      );

      adapter.clearCache();
      expect(adapter.readCachedSnapshot(), isNull);
    },
  );

  test(
    'WebGetterAdapter uses catalog display names and preserves repository priority',
    () async {
      final rpc = _CatalogWebRpcClient();
      final adapter = WebGetterAdapter(
        client: rpc,
        storage: InMemoryWebSessionStorage(),
        displayName: 'server.local',
      );
      final snapshot = await adapter.loadSnapshot();
      expect(snapshot.apps.first.name, 'UpgradeAll Catalog');
      expect(snapshot.apps.last.name, 'org.fdroid.fdroid');

      rpc.failCatalog = true;
      final fallback = await adapter.loadSnapshot();
      expect(fallback.apps.first.name, 'UpgradeAll Catalog');
    },
  );

  test(
    'WebGetterAdapter clears checked versions and ignores responses after sign-out',
    () async {
      final rpc = _CatalogWebRpcClient();
      final storage = InMemoryWebSessionStorage();
      final adapter = WebGetterAdapter(
        client: rpc,
        storage: storage,
        displayName: 'server.local',
      );
      await adapter.loadSnapshot();
      await adapter.checkPackageForUpdate('github/UpgradeAll');
      expect(adapter.readCachedSnapshot()!.apps.first.latestVersion, '2.3.15');
      expect((await adapter.loadSnapshot()).apps.first.latestVersion, '2.3.15');

      rpc.checkGate = Completer<void>();
      final pendingCheck = adapter.checkPackageForUpdate('github/UpgradeAll');
      adapter.clearCache();
      expect(storage.readCachedSnapshotJson(), isNull);
      expect(adapter.listTrackedPackages(), isEmpty);
      rpc.checkGate!.complete();
      await pendingCheck;
      expect(storage.readCachedSnapshotJson(), isNull);

      await adapter.loadSnapshot();
      expect(storage.readCachedSnapshotJson(), isNull);
      final next = WebGetterAdapter(
        client: rpc,
        storage: storage,
        displayName: 'server.local',
      );
      expect((await next.loadSnapshot()).apps.first.latestVersion, isNull);
    },
  );

  testWidgets(
    'UpdatesPage renders cached snapshot immediately and shows stale banner when refresh fails',
    (tester) async {
      final storage = InMemoryWebSessionStorage();
      final rpc = _FakeWebRpcClient(validToken: 'good', token: 'good');
      final adapter = WebGetterAdapter(
        client: rpc,
        storage: storage,
        displayName: 'server.local',
      );
      // Populate cache first.
      await adapter.loadSnapshot();
      // Now make live refresh fail.
      rpc.failWorldList = true;

      await tester.pumpWidget(UpgradeAllApp(getter: adapter));
      await tester.pumpAndSettle();

      // Cached package is still visible AND stale banner is explicitly shown.
      expect(find.text('UpgradeAll'), findsWidgets);
      expect(
        find.byKey(const ValueKey<String>('web-stale-banner')),
        findsOneWidget,
      );
      expect(find.text('Showing saved data'), findsOneWidget);
    },
  );

  testWidgets(
    'WebSessionGate rejects wrong token, signs in, shows live packages with unknown status, and clears on sign-out',
    (tester) async {
      final storage = InMemoryWebSessionStorage();
      const endpoint = RemoteEndpoint(
        host: '127.0.0.1',
        port: 7420,
        httpUri: null,
      );

      await tester.pumpWidget(
        WebSessionGate(
          endpoint: endpoint,
          storage: storage,
          clientFactory: (ep, token) =>
              _FakeWebRpcClient(validToken: 'secret-token', token: token),
        ),
      );
      await tester.pumpAndSettle();

      // Wrong token shows localized error and does not persist token
      await tester.enterText(
        find.byKey(const ValueKey<String>('web-token-field')),
        'wrong-token',
      );
      await tester.tap(find.byKey(const ValueKey<String>('web-signin-submit')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('web-signin-error')),
        findsOneWidget,
      );
      expect(storage.readToken(), isNull);

      // Valid token signs in and renders UpgradeAllApp with packages from getter
      await tester.enterText(
        find.byKey(const ValueKey<String>('web-token-field')),
        'secret-token',
      );
      await tester.tap(find.byKey(const ValueKey<String>('web-signin-submit')));
      await tester.pumpAndSettle();

      expect(storage.readToken(), 'secret-token');
      expect(storage.readCachedSnapshotJson(), isNotNull);

      // Unified Library shows honest unknown status and live package from getter
      expect(find.text('Status unknown'), findsWidgets);
      expect(find.text('UpgradeAll'), findsWidgets);

      // Open Discover -> Sources and verify the real repository is displayed
      await tester.tap(find.byKey(AppKeys.openDiscover).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openSources));
      await tester.pumpAndSettle();
      expect(
        find.text('Official app catalog', skipOffstage: false),
        findsWidgets,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Sign out clears both token and cached package list
      await tester.tap(
        find.byKey(const ValueKey<String>('web-signout-button')),
      );
      await tester.pumpAndSettle();
      expect(storage.readToken(), isNull);
      expect(storage.readCachedSnapshotJson(), isNull);
      expect(
        find.byKey(const ValueKey<String>('web-token-field')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'WebSessionGate renders cached snapshot offline on reload and preserves token on network/403 errors',
    (tester) async {
      final storage = InMemoryWebSessionStorage()
        ..writeToken('good-token')
        ..writeCachedSnapshotJson(
          '{"cachedAt":"2026-12-29T00:00:00Z","apps":[{"id":"github/UpgradeAll","name":"UpgradeAll"}],"repositories":[{"id":"official","priority":10}]}',
        );
      final client = _FakeWebRpcClient(
        validToken: 'good-token',
        token: 'good-token',
      )..failWorldList = true;

      await tester.pumpWidget(
        WebSessionGate(
          endpoint: RemoteEndpoint(
            host: '127.0.0.1',
            port: 7420,
            httpUri: Uri.parse('http://127.0.0.1:7420/rpc'),
          ),
          storage: storage,
          clientFactory: (_, _) => client,
        ),
      );
      await tester.pumpAndSettle();

      // App renders cached snapshot immediately even though world.list failed.
      expect(find.text('UpgradeAll'), findsWidgets);
      // Saved token is preserved (not cleared on network failure).
      expect(storage.readToken(), 'good-token');
      // Cached snapshot is preserved too.
      expect(storage.readCachedSnapshotJson(), isNotNull);
    },
  );

  test(
    'WebGetterAdapter preserves cached repos on transient repo.list failure, retries idempotent reads, and never retries mutations',
    () async {
      final storage = InMemoryWebSessionStorage()
        ..writeCachedSnapshotJson(
          '{"cachedAt":"2026-12-29T00:00:00Z","apps":[],"repositories":[{"id":"official","priority":10}]}',
        );
      var worldCalls = 0;
      var repoListCalls = 0;
      var addCalls = 0;
      var unauthorizedFired = false;

      final fakeClient = _CallbackRpcClient((method, params) async {
        if (method == 'world.list') {
          worldCalls++;
          if (worldCalls == 1) {
            throw const GetterRpcException(
              code: -32603,
              message: 'transient timeout',
            );
          }
          return <String, Object?>{'entries': <Object?>[]};
        }
        if (method == 'repo.list') {
          repoListCalls++;
          throw const GetterRpcException(code: -32603, message: 'network drop');
        }
        if (method == 'world.add') {
          addCalls++;
          throw const GetterRpcException(
            code: -32603,
            message: 'lost response',
          );
        }
        if (method == 'permissions.list') {
          throw const GetterRpcException(
            code: -32003,
            message: 'Access denied by IP allowlist',
          );
        }
        return <String, Object?>{};
      });

      final adapter = WebGetterAdapter(
        client: fakeClient,
        storage: storage,
        displayName: '127.0.0.1',
        onUnauthorized: () => unauthorizedFired = true,
        retryBackoff: const <Duration>[Duration.zero, Duration.zero],
      );

      final snap = await adapter.loadSnapshot();
      // world.list failed once and succeeded on retry (2 calls).
      expect(worldCalls, 2);
      // repo.list retried (1 + 2 = 3 calls) and failed transiently -> cached repo preserved!
      expect(repoListCalls, 3);
      expect(snap.repositories.map((r) => r.id), <String>['official']);

      // 403 (-32003) does NOT trigger onUnauthorized.
      await expectLater(
        () => adapter.jsonRpc('permissions.list'),
        throwsA(isA<GetterRpcException>()),
      );
      expect(unauthorizedFired, isFalse);

      // Mutations are NEVER auto-retried.
      await expectLater(
        () => adapter.jsonRpc('world.add', <String, Object?>{
          'package_id': 'a/b',
        }),
        throwsA(isA<GetterRpcException>()),
      );
      expect(addCalls, 1);

      // HTTP timeout setting persists and rejects < 1.
      expect(adapter.httpTimeoutSeconds, 30);
      adapter.setHttpTimeoutSeconds(60);
      expect(adapter.httpTimeoutSeconds, 60);
      adapter.setHttpTimeoutSeconds(0);
      expect(adapter.httpTimeoutSeconds, 60);
    },
  );

  test(
    'WebGetterAdapter signs out only on a real HTTP 401, not on other -32001 errors',
    () async {
      var unauthorizedFired = 0;
      final fakeClient = _CallbackRpcClient((method, params) async {
        if (method == 'config.get') {
          // getter reports configuration failures with -32001 over HTTP 200.
          throw const GetterRpcException(
            code: -32001,
            message:
                'config path conflict: etc/portage/make.conf exists but is not a directory',
          );
        }
        if (method == 'telegram.sign_in') {
          throw const GetterRpcException(
            code: -32001,
            message: 'invalid Telegram login code; please check and try again',
          );
        }
        throw const GetterRpcException(
          code: -32001,
          message: 'Unauthorized: invalid or missing token.',
        );
      });
      final adapter = WebGetterAdapter(
        client: fakeClient,
        storage: InMemoryWebSessionStorage(),
        displayName: '127.0.0.1',
        onUnauthorized: () => unauthorizedFired++,
      );
      for (final method in <String>['config.get', 'telegram.sign_in']) {
        await expectLater(
          () => adapter.jsonRpc(method),
          throwsA(isA<GetterRpcException>()),
        );
      }
      expect(unauthorizedFired, 0);
      await expectLater(
        () => adapter.jsonRpc('world.list'),
        throwsA(isA<GetterRpcException>()),
      );
      expect(unauthorizedFired, 1);
    },
  );
}

class _CallbackRpcClient implements GetterRpcClient {
  _CallbackRpcClient(this._handler);
  final Future<Object?> Function(String method, Map<String, Object?> params)
  _handler;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => _handler(method, params);
}
