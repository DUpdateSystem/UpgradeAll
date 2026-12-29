import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/web/web_getter_adapter.dart';
import 'package:upgradeall/web/web_session_gate.dart';
import 'package:upgradeall/web/web_storage.dart';

class _FakeWebRpcClient implements GetterRpcClient {
  _FakeWebRpcClient({required this.validToken, required this.token});

  final String validToken;
  final String token;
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
    return <String, Object?>{};
  }
}

void main() {
  test('defaultSameOriginRpcEndpoint preserves scheme and resolves /rpc', () {
    final httpEp = defaultSameOriginRpcEndpoint(
      Uri.parse('http://192.168.1.10:7420/library'),
    );
    expect(httpEp.httpUri.toString(), 'http://192.168.1.10:7420/rpc');
    expect(httpEp.port, 7420);

    final httpsEp = defaultSameOriginRpcEndpoint(
      Uri.parse('https://upa.example.com/'),
    );
    expect(httpsEp.httpUri.toString(), 'https://upa.example.com/rpc');
    expect(httpsEp.port, 443);
  });

  test('WebGetterAdapter caches non-secret package list and clears on sign-out', () async {
    final storage = InMemoryWebSessionStorage();
    final rpc = _FakeWebRpcClient(validToken: 'good', token: 'good');
    final adapter = WebGetterAdapter(
      client: rpc,
      storage: storage,
      displayName: 'server.local',
    );

    expect(adapter.readCachedSnapshot(), isNull);
    final snap = await adapter.loadSnapshot();
    expect(snap.apps.length, 2);
    expect(snap.apps.first.id, 'github/UpgradeAll');

    final cached = adapter.readCachedSnapshot();
    expect(cached, isNotNull);
    expect(cached!.apps.length, 2);

    adapter.clearCache();
    expect(adapter.readCachedSnapshot(), isNull);
  });

  testWidgets('WebSessionGate rejects wrong token, signs in, shows live packages, and clears on sign-out', (tester) async {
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

    // Wrong token shows error and does not persist token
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

    // Switch to Library tab and verify the live package from getter is displayed
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('UpgradeAll'), findsWidgets);

    // Sign out clears both token and cached package list
    await tester.tap(find.byKey(const ValueKey<String>('web-signout-button')));
    await tester.pumpAndSettle();
    expect(storage.readToken(), isNull);
    expect(storage.readCachedSnapshotJson(), isNull);
    expect(find.byKey(const ValueKey<String>('web-token-field')), findsOneWidget);
  });
}
