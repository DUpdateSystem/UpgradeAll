import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/web/web_getter_adapter.dart';
import 'package:upgradeall/web/web_session_gate.dart';
import 'package:upgradeall/web/web_storage.dart';

class _FakeWebRpcClient implements GetterRpcClient {
  _FakeWebRpcClient({
    required this.validToken,
    required this.token,
  });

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
  test('defaultSameOriginRpcEndpoint derives rpc from document base (root and subpath)', () {
    final rootEp = defaultSameOriginRpcEndpoint(
      Uri.parse('http://192.168.1.10:7420/'),
    );
    expect(rootEp.httpUri.toString(), 'http://192.168.1.10:7420/rpc');
    expect(rootEp.port, 7420);

    final subpathEp = defaultSameOriginRpcEndpoint(
      Uri.parse('https://upa.example.com/upgradeall/'),
    );
    expect(subpathEp.httpUri.toString(), 'https://upa.example.com/upgradeall/rpc');
    expect(subpathEp.port, 443);
  });

  test('WebGetterAdapter implements real GetterAdapter (no FakeGetterAdapter), loads repos, uses unknown status, and fails honestly on unsupported ops', () async {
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
    await expectLater(adapter.loadSnapshot(), throwsA(isA<GetterRpcException>()));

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
  });

  test('WebGetterAdapter uses catalog display names and preserves repository priority', () async {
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
  });

  test('WebGetterAdapter clears checked versions and ignores responses after sign-out', () async {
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
  });

  testWidgets('UpdatesPage renders cached snapshot immediately and shows stale banner when refresh fails', (tester) async {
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
    expect(find.byKey(const ValueKey<String>('web-stale-banner')), findsOneWidget);
    expect(find.text('Showing cached data'), findsOneWidget);
  });

  testWidgets('WebSessionGate rejects wrong token, signs in, shows live packages with unknown status, and clears on sign-out', (tester) async {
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
    expect(find.byKey(const ValueKey<String>('web-signin-error')), findsOneWidget);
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

    // Updates tab shows honest unknown status (not "All up to date")
    expect(find.text('Status unknown'), findsWidgets);
    expect(find.text('2 packages have unknown status'), findsOneWidget);

    // Switch to Library tab and verify the live package from getter is displayed
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('UpgradeAll'), findsWidgets);

    // Switch to Sources tab and verify the real repository is displayed
    await tester.tap(find.text('Sources'));
    await tester.pumpAndSettle();
    expect(find.text('official', skipOffstage: false), findsWidgets);

    // Sign out clears both token and cached package list
    await tester.tap(find.byKey(const ValueKey<String>('web-signout-button')));
    await tester.pumpAndSettle();
    expect(storage.readToken(), isNull);
    expect(storage.readCachedSnapshotJson(), isNull);
    expect(find.byKey(const ValueKey<String>('web-token-field')), findsOneWidget);
  });
}
