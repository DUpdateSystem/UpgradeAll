import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/onboarding/fresh_install_setup_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/update_eligibility.dart';

import 'md3_updates_test.dart';

class _FakePermissionRpcClient implements GetterRpcClient {
  _FakePermissionRpcClient({Set<String>? initialGranted, this.failGrantFor})
    : granted = <String>{...?initialGranted};

  final Set<String> granted;
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  String? failGrantFor;

  static const Map<String, List<String>> _requests = <String, List<String>>{
    'source:github': <String>['github'],
    'source:github:accelerator': <String>['github:accelerator'],
    'network:host:api.github.com': <String>['github', 'github:accelerator'],
    'source:fdroid': <String>['fdroid'],
    'network:host:f-droid.org': <String>['fdroid'],
    'install:android/com.example': <String>['android/com.example'],
  };

  Map<String, Object?> _listJson() {
    final ids = _requests.keys.toList()..sort();
    final pending = <String>[
      for (final id in ids)
        if (!granted.contains(id)) id,
    ];
    return <String, Object?>{
      'path': '/tmp/getter/etc/permissions',
      'permissions': <Object?>[
        for (final id in ids)
          <String, Object?>{
            'id': id,
            'requested': true,
            'granted': granted.contains(id),
            'subjects': _requests[id]!,
          },
      ],
      'pending': pending,
    };
  }

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'permissions.list':
        return _listJson();
      case 'permissions.grant':
        final id = params['id'] as String?;
        if (id == null || id.isEmpty) {
          throw const GetterRpcException(code: -32602, message: 'invalid id');
        }
        if (id == failGrantFor) {
          throw const GetterRpcException(code: -32603, message: 'disk full');
        }
        granted.add(id);
        return <String, Object?>{
          'id': id,
          'requested': _requests.containsKey(id),
          'granted': true,
          'subjects': _requests[id] ?? const <String>[],
        };
      case 'permissions.revoke':
        final id = params['id'] as String?;
        if (id == null || id.isEmpty) {
          throw const GetterRpcException(code: -32602, message: 'invalid id');
        }
        granted.remove(id);
        return <String, Object?>{
          'id': id,
          'requested': _requests.containsKey(id),
          'granted': false,
          'subjects': _requests[id] ?? const <String>[],
        };
      case 'permissions.grantAllPending':
        granted.addAll(_requests.keys);
        return _listJson();
      default:
        throw GetterRpcException(code: -32601, message: 'unknown: $method');
    }
  }
}

class _RpcGetterAdapter extends FakeGetterAdapter implements GetterRpcClient {
  _RpcGetterAdapter(this.rpc);

  final _FakePermissionRpcClient rpc;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => rpc.jsonRpc(method, params);
}

void main() {
  test(
    'builtin sources start with nothing granted (in-memory test mode)',
    () async {
      final store = SourcePermissionGrantStore();
      const github = SourcePermissionProfile(
        id: 'github',
        name: 'GitHub',
        builtin: true,
        requested: <String>[SourcePermissionIds.network],
      );
      expect(github.pending(store), <String>[SourcePermissionIds.network]);
      expect(
        store.isSourceGranted(
          sourceId: 'github',
          id: SourcePermissionIds.network,
        ),
        isFalse,
      );
      await store.apply(<PendingGrant>[
        const PendingGrant(
          sectionId: 'github',
          sectionTitle: 'GitHub',
          permissionId: SourcePermissionIds.network,
        ),
      ]);
      expect(github.pending(store), isEmpty);
      await store.revokeSource(
        sourceId: 'github',
        permissionId: SourcePermissionIds.network,
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github',
          id: SourcePermissionIds.network,
        ),
        isFalse,
      );
    },
  );

  test(
    'RPC-backed store persists solely via permissions.* RPC and enforces ADR-0015',
    () async {
      final rpc = _FakePermissionRpcClient();
      final getter = _RpcGetterAdapter(rpc);
      final store = SourcePermissionGrantStore();

      await store.ensureCatalog(getter);
      expect(store.hasRpc, isTrue);
      expect(store.permissionsFilePath, '/tmp/getter/etc/permissions');
      expect(store.hasPending, isTrue);
      expect(store.builtinHasPending, isTrue);

      final github = store.profileFor('github')!;
      expect(github.builtin, isTrue);
      expect(github.requestsNetwork, isTrue);
      expect(
        github.requested,
        containsAll(<String>['source:github', 'network:host:api.github.com']),
      );
      expect(
        store.isSourceGranted(sourceId: 'github', id: 'source:github'),
        isFalse,
      );

      const app = AppSummary(
        id: 'android/com.example',
        name: 'Example',
        installedVersion: '1.0.0',
        latestVersion: '2.0.0',
        hasFreeNetworkWarning: false,
        updateStatus: 'available',
      );
      final index = UpdateEligibilityIndex(
        <String, PackageFacts>{
          app.id: const PackageFacts(
            packageId: 'android/com.example',
            sourceId: 'github',
          ),
        },
        grants: store,
        sources: <String, SourcePermissionProfile>{
          for (final p in store.profiles) p.id: p,
        },
      );
      expect(index.of(app).needsPermissions, isTrue);
      expect(index.of(app).includedInUpdateAll, isFalse);

      final lines = store.pendingForProfiles(<SourcePermissionProfile>[github]);
      await store.apply(lines);
      expect(
        store.isSourceGranted(sourceId: 'github', id: 'source:github'),
        isTrue,
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github',
          id: 'network:host:api.github.com',
        ),
        isTrue,
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github:accelerator',
          id: 'network:host:api.github.com',
        ),
        isTrue,
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github:accelerator',
          id: 'source:github:accelerator',
        ),
        isFalse,
      );
      expect(index.of(app).needsPermissions, isFalse);
      expect(index.of(app).includedInUpdateAll, isTrue);

      await store.revokeSource(
        sourceId: 'github',
        permissionId: 'network:host:api.github.com',
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github',
          id: 'network:host:api.github.com',
        ),
        isFalse,
      );
      expect(
        store.isSourceGranted(
          sourceId: 'github:accelerator',
          id: 'network:host:api.github.com',
        ),
        isFalse,
      );
      expect(index.of(app).needsPermissions, isTrue);

      await store.grantAllPending();
      expect(store.pendingIds, isEmpty);
      expect(store.hasPending, isFalse);
      expect(
        rpc.calls.map((c) => c.$1),
        containsAll(<String>[
          'permissions.list',
          'permissions.grant',
          'permissions.revoke',
          'permissions.grantAllPending',
        ]),
      );
    },
  );

  test(
    'RPC grant failure throws and never optimistically marks granted',
    () async {
      final rpc = _FakePermissionRpcClient(failGrantFor: 'source:github');
      final store = SourcePermissionGrantStore(rpcClient: rpc);
      await store.refresh();

      final github = store.profileFor('github')!;
      final lines = store.pendingForProfiles(<SourcePermissionProfile>[github]);
      await expectLater(
        store.apply(lines),
        throwsA(
          isA<GetterRpcException>().having((e) => e.code, 'code', -32603),
        ),
      );
      expect(
        store.isSourceGranted(sourceId: 'github', id: 'source:github'),
        isFalse,
      );
    },
  );

  testWidgets('Sources lists requested vs granted and revokes one permission', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
    await tester.pumpAndSettle();
    await openShellDestination(tester, AppKeys.openRepositories);
    await tester.tap(find.byKey(AppKeys.sourcesPermissionsRow));
    await tester.pumpAndSettle();

    expect(find.text('Pending'), findsWidgets);
    expect(find.text('Granted'), findsNothing);
    expect(find.byKey(AppKeys.grantBuiltinSources), findsOneWidget);

    await tapVisible(tester, find.byKey(AppKeys.sourceGrantAll('github')));
    expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.grantConfirmSheet),
        matching: find.text('GitHub Releases'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.grantConfirmSheet),
        matching: find.text('PyPI'),
      ),
      findsNothing,
    );
    await tester.tap(find.byKey(AppKeys.confirmGrant));
    await tester.pumpAndSettle();

    // allow_free_network shows in "App scripts" and under GitHub Releases.
    expect(find.text('Granted'), findsNWidgets(2));
    await tester.tap(
      find.byKey(
        AppKeys.revokeSourcePermission('github', SourcePermissionIds.network),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Granted'), findsNothing);
  });

  testWidgets(
    'Sources uses permissions.* RPC when getter implements GetterRpcClient',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final rpc = _FakePermissionRpcClient();
      final getter = _RpcGetterAdapter(rpc);
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();
      await openShellDestination(tester, AppKeys.openRepositories);
      await tester.tap(find.byKey(AppKeys.sourcesPermissionsRow));
      await tester.pumpAndSettle();

      // Raw ids are replaced by plain-language names.
      expect(find.text('source:github'), findsNothing);
      expect(find.text('Use the GitHub source'), findsOneWidget);
      expect(find.text('Connect to api.github.com'), findsNWidgets(2));
      expect(find.text('Granted'), findsNothing);

      await tapVisible(tester, find.byKey(AppKeys.sourceGrantAll('github')));
      expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();

      expect(rpc.granted, contains('source:github'));
      expect(rpc.granted, contains('network:host:api.github.com'));
      // source:github + shared network:host:api.github.com on github & github:accelerator
      expect(find.text('Granted'), findsNWidgets(3));

      await tester.tap(
        find.byKey(AppKeys.revokeSourcePermission('github', 'source:github')),
      );
      await tester.pumpAndSettle();
      expect(rpc.granted.contains('source:github'), isFalse);
      expect(rpc.granted.contains('network:host:api.github.com'), isTrue);
      // Shared network:host:api.github.com remains granted on both sources
      expect(find.text('Granted'), findsNWidgets(2));
    },
  );

  testWidgets(
    'Authorize and update grants the listed permissions then starts updates',
    (tester) async {
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final grants = SourcePermissionGrantStore();
      await tester.pumpWidget(
        UpgradeAllApp(getter: DemoGetterAdapter(), grants: grants),
      );
      await tester.pumpAndSettle();

      await tapVisible(tester, find.byKey(AppKeys.updateAll));
      expect(find.text('Grant these permissions?'), findsOneWidget);
      expect(find.text('F-Droid'), findsWidgets);
      expect(find.text('READ_CONTACTS'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await pumpFrames(tester, 800);

      expect(grants.isSourceGranted(sourceId: 'fdroid', id: SourcePermissionIds.network), isTrue);
      await pumpFrames(tester, 8000);
    },
  );

  testWidgets('first-run setup offers built-in grant and does not pre-grant', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final nav = GlobalKey<NavigatorState>();
    final getter = DemoGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter, navigatorKey: nav));
    await tester.pumpAndSettle();
    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => FreshInstallSetupPage(getter: getter),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Grant built-in sources'), findsWidgets);
    expect(find.text('Granted'), findsNothing);
    expect(find.textContaining('PyPI'), findsNothing);
    await tester.tap(find.byKey(AppKeys.grantBuiltinSources).last);
    await tester.pumpAndSettle();
    expect(find.text('GitHub Releases'), findsOneWidget);
    expect(find.text('F-Droid'), findsOneWidget);
    expect(find.text('PyPI'), findsNothing);
    await tester.tap(find.byKey(AppKeys.cancelGrant));
    await tester.pumpAndSettle();
    expect(find.text('Granted'), findsNothing);
  });
}
