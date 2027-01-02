import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';

const String _v2rayPackageId = 'android/github/2dust/v2rayNG/com.v2ray.ang';

/// Mirrors the Web UI backed by getter: the snapshot carries no diagnostics
/// and no free-network warning, so the detail permission card can only learn
/// about `allow_free_network` from `permissions.list` subjects
/// (`script:<package-id>:<file>`), which getter reports for repositories with
/// `packages-subdir` once its permission scan resolves the package root.
class _WebLikeV2rayGetter extends FakeGetterAdapter implements GetterRpcClient {
  final Set<String> granted = <String>{};
  int checks = 0;

  static const Map<String, List<String>> _requests = <String, List<String>>{
    'allow_free_network': <String>['script:$_v2rayPackageId:9999.lua'],
    'source:github': <String>['github'],
    'network:host:api.github.com': <String>['github'],
  };

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    return const GetterSnapshot(
      status: 'Getter already initialized',
      updateCount: 0,
      apps: <AppSummary>[
        AppSummary(
          id: _v2rayPackageId,
          name: 'V2rayNG',
          installedVersion: null,
          latestVersion: null,
          hasFreeNetworkWarning: false,
          updateStatus: 'unknown',
          repositoryId: 'upgradeall-official',
        ),
      ],
      repositories: <RepositorySummary>[
        RepositorySummary(id: 'upgradeall-official', priority: 50),
      ],
    );
  }

  List<String> _missing() => <String>[
    for (final id in _requests.keys)
      if (!granted.contains(id)) id,
  ];

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    checks++;
    final missing = _missing();
    if (missing.isNotEmpty) {
      throw GetterBridgeException(
        GetterError(
          code: 'permission_required',
          message:
              'permission required: getter.permission_required:${missing.join(',')}',
        ),
      );
    }
    return super.checkPackageForUpdate(
      packageId,
      repositoryId: repositoryId,
      installedVersion: installedVersion,
      pinVersion: pinVersion,
    );
  }

  Map<String, Object?> _list() => <String, Object?>{
    'permissions': <Object?>[
      for (final entry in _requests.entries)
        <String, Object?>{
          'id': entry.key,
          'requested': true,
          'granted': granted.contains(entry.key),
          'subjects': entry.value,
        },
    ],
    'pending': _missing(),
  };

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'permissions.list':
        return _list();
      case 'permissions.grant':
        final ids = params['ids'];
        if (ids is List) granted.addAll(ids.whereType<String>());
        final id = params['id'];
        if (id is String) granted.add(id);
        return _list();
      default:
        return <String, Object?>{};
    }
  }
}


/// Like [_WebLikeV2rayGetter], but the first `permissions.list` answer (loaded
/// once at startup, before the app source was synced) does not list
/// `allow_free_network` yet. Later answers include it with its script subject.
class _StaleFirstListV2rayGetter extends _WebLikeV2rayGetter {
  int listCalls = 0;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    if (method == 'permissions.list') {
      listCalls++;
      if (listCalls == 1) {
        final full = _list();
        final permissions = (full['permissions']! as List<Object?>)
            .whereType<Map<String, Object?>>()
            .where((entry) => entry['id'] != 'allow_free_network')
            .toList();
        return <String, Object?>{
          'permissions': permissions,
          'pending': _missing()
              .where((id) => id != 'allow_free_network')
              .toList(),
        };
      }
    }
    return super.jsonRpc(method, params);
  }
}

void main() {
  testWidgets(
    'initial detail permission card lists allow_free_network from permissions.list, so one Grant all covers Check update',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final getter = _WebLikeV2rayGetter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      await tester.tap(find.text('V2rayNG').first);
      await tester.pumpAndSettle();

      final banner = find.byKey(AppKeys.detailPermissionBanner);
      expect(banner, findsOneWidget);
      expect(find.text('3 permissions required'), findsOneWidget);
      expect(find.textContaining('Internet access for app scripts'), findsOneWidget);
      expect(find.textContaining('Connect to api.github.com'), findsOneWidget);
      expect(find.textContaining('Use the GitHub source'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.detailAuthorizePermission));
      await tester.pumpAndSettle();
      final sheet = find.byKey(AppKeys.grantConfirmSheet);
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('Internet access for app scripts'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();
      expect(
        getter.granted,
        containsAll(<String>[
          'allow_free_network',
          'source:github',
          'network:host:api.github.com',
        ]),
      );

      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_v2rayPackageId)));
      await tester.pumpAndSettle();
      expect(getter.checks, 1);
      // No second permission dialog or card after the single Grant all.
      expect(find.byKey(AppKeys.grantConfirmSheet), findsNothing);
      expect(find.text('3 permissions required'), findsNothing);
      expect(find.textContaining('Internet access for app scripts'), findsNothing);
    },
  );

  testWidgets(
    'detail opened after a stale first permissions.list re-reads it and shows allow_free_network right away',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final getter = _StaleFirstListV2rayGetter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      await tester.tap(find.text('V2rayNG').first);
      await tester.pumpAndSettle();

      expect(getter.listCalls, greaterThan(1));
      expect(find.byKey(AppKeys.detailPermissionBanner), findsOneWidget);
      expect(find.text('3 permissions required'), findsOneWidget);
      expect(
        find.textContaining('Internet access for app scripts'),
        findsOneWidget,
      );
      expect(find.text('2 permissions required'), findsNothing);
    },
  );
}
