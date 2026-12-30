import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/features/onboarding/fresh_install_setup_page.dart';
import 'package:upgradeall/getter_adapter.dart';

/// Minimal getter `permissions.*` RPC: a fresh install starts with nothing
/// granted, exactly like the real getter permission store.
class _PermissionRpc implements GetterRpcClient {
  _PermissionRpc({this.catalogFails = false});

  final bool catalogFails;
  final Set<String> granted = <String>{};

  static const Map<String, List<String>> _requests = <String, List<String>>{
    'source:github': <String>['github'],
    'network:host:api.github.com': <String>['github'],
    'source:fdroid': <String>['fdroid'],
    'network:host:f-droid.org': <String>['fdroid'],
  };

  Map<String, Object?> _listJson() => <String, Object?>{
    'path': '/tmp/getter/etc/permissions',
    'permissions': <Object?>[
      for (final id in _requests.keys)
        <String, Object?>{
          'id': id,
          'requested': true,
          'granted': granted.contains(id),
          'subjects': _requests[id]!,
        },
    ],
    'pending': <String>[
      for (final id in _requests.keys)
        if (!granted.contains(id)) id,
    ],
  };

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'permissions.list':
        if (catalogFails) {
          throw const GetterRpcException(code: -32603, message: 'unavailable');
        }
        return _listJson();
      case 'permissions.grant':
        granted.add(params['id']! as String);
        return <String, Object?>{'id': params['id'], 'granted': true};
      default:
        throw GetterRpcException(code: -32601, message: 'unknown: $method');
    }
  }
}

const String _permissionError =
    'GetterBridgeException: getter.permission_required: Getter permission '
    'grant is required: getter.permission_required:source:fdroid,'
    'network:host:f-droid.org';

const FreshInstallSetupPreview _preview = FreshInstallSetupPreview(
  opaquePreview: 'opaque-preview-perm',
  candidates: <FreshInstallSetupCandidate>[
    FreshInstallSetupCandidate(
      packageId: 'android/f-droid/app/org.fdroid.fdroid',
      category: 'fdroid',
      displayName: 'F-Droid',
    ),
    FreshInstallSetupCandidate(
      packageId: 'android/app/com.example',
      category: 'installed_fallback',
      displayName: 'Example',
    ),
  ],
  diagnostics: <GetterDiagnostic>[],
);

/// Fresh-install getter: `previewFreshInstallSetup` fails with
/// `permission_required` until `source:fdroid` has been granted, mirroring
/// getter's `onboarding::preview_setup`.
class _FreshInstallGetter extends FakeGetterAdapter implements GetterRpcClient {
  _FreshInstallGetter({
    this.alwaysFail = false,
    bool catalogFails = false,
    this.needsSetup = false,
  }) : rpc = _PermissionRpc(catalogFails: catalogFails);

  final _PermissionRpc rpc;
  final bool alwaysFail;
  final bool needsSetup;
  int previewCalls = 0;
  bool failNextGeneric = false;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => rpc.jsonRpc(method, params);

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'Getter initialized',
    updateCount: 0,
    apps: const <AppSummary>[],
    repositories: const <RepositorySummary>[],
    setup: GetterSetupState(
      state: needsSetup ? 'needs_package_setup' : 'ready',
    ),
  );

  @override
  Future<FreshInstallSetupPreview> previewFreshInstallSetup({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    previewCalls += 1;
    if (alwaysFail || failNextGeneric) {
      failNextGeneric = false;
      throw const GetterBridgeException(
        GetterError(code: 'autogen.error', message: 'catalog unavailable'),
      );
    }
    if (!rpc.granted.contains('source:fdroid')) {
      throw const GetterBridgeException(
        GetterError(
          code: 'getter.permission_required',
          message: 'Getter permission grant is required',
          detail:
              'getter.permission_required:source:fdroid,'
              'network:host:f-droid.org',
        ),
      );
    }
    return _preview;
  }
}

Future<void> _openSetupPage(
  WidgetTester tester,
  _FreshInstallGetter getter, {
  Locale? locale,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (locale != null) {
    tester.platformDispatcher.localeTestValue = locale;
    tester.platformDispatcher.localesTestValue = <Locale>[locale];
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }
  final nav = GlobalKey<NavigatorState>();
  await tester.pumpWidget(UpgradeAllApp(getter: getter, navigatorKey: nav));
  await tester.pumpAndSettle();
  nav.currentState!.push(
    MaterialPageRoute<void>(
      builder: (_) => FreshInstallSetupPage(getter: getter),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  // Sanity check that the fake reproduces the bridge error text.
  test('fake permission error carries the permission_required marker', () {
    const error = GetterBridgeException(
      GetterError(
        code: 'getter.permission_required',
        message: 'Getter permission grant is required',
        detail:
            'getter.permission_required:source:fdroid,network:host:f-droid.org',
      ),
    );
    expect('$error', _permissionError);
  });

  for (final locale in const <Locale>[Locale('en'), Locale('zh')]) {
    final zh = locale.languageCode == 'zh';
    final hidden = zh ? '请稍后重试。' : 'Please try again.';
    final grantAll = zh ? '全部授予' : 'Grant all';
    final authorize = zh ? '授权' : 'Authorize';
    final retry = zh ? '重试' : 'Retry';
    final permissionText = zh
        ? '需要授予权限：使用源 F-Droid 的权限、访问 f-droid.org 的网络权限'
        : 'Permission required: Use of the F-Droid source, Network access to f-droid.org';

    testWidgets(
      'fresh install needing source:fdroid shows localized permission '
      'explanation and grant action (${locale.languageCode})',
      (tester) async {
        final getter = _FreshInstallGetter();
        await _openSetupPage(tester, getter, locale: locale);

        expect(getter.previewCalls, 1);
        expect(find.textContaining(hidden), findsNothing);
        expect(find.textContaining(permissionText), findsOneWidget);
        expect(find.textContaining('getter.permission_required'), findsNothing);
        expect(find.byKey(AppKeys.grantBuiltinSources), findsOneWidget);
        expect(find.text(grantAll), findsOneWidget);
      },
    );

    testWidgets('granting the built-in source permission reloads the preview '
        '(${locale.languageCode})', (tester) async {
      final getter = _FreshInstallGetter();
      await _openSetupPage(tester, getter, locale: locale);

      await tester.tap(find.byKey(AppKeys.grantBuiltinSources));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();

      expect(getter.rpc.granted, contains('source:fdroid'));
      expect(getter.previewCalls, 2);
      expect(
        find.byKey(
          AppKeys.setupCandidate('android/f-droid/app/org.fdroid.fdroid'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(AppKeys.setupCandidate('android/app/com.example')),
        findsOneWidget,
      );
      expect(find.textContaining(hidden), findsNothing);
    });

    testWidgets(
      'permission error still offers Authorize when the permission catalog '
      'is unavailable (${locale.languageCode})',
      (tester) async {
        final getter = _FreshInstallGetter(catalogFails: true);
        await _openSetupPage(tester, getter, locale: locale);

        expect(find.textContaining(hidden), findsNothing);
        expect(find.textContaining(permissionText), findsOneWidget);
        expect(find.byKey(AppKeys.grantBuiltinSources), findsOneWidget);
        expect(find.text(authorize), findsOneWidget);

        await tester.tap(find.byKey(AppKeys.grantBuiltinSources));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(AppKeys.confirmGrant));
        await tester.pumpAndSettle();

        expect(getter.rpc.granted, contains('source:fdroid'));
        expect(
          find.byKey(
            AppKeys.setupCandidate('android/f-droid/app/org.fdroid.fdroid'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'non-permission preview error shows Retry that reloads the preview '
      '(${locale.languageCode})',
      (tester) async {
        final getter = _FreshInstallGetter(alwaysFail: true);
        await _openSetupPage(tester, getter, locale: locale);

        expect(getter.previewCalls, 1);
        expect(find.byKey(AppKeys.retryFreshInstallSetup), findsOneWidget);
        expect(find.text(retry), findsOneWidget);

        await tester.tap(find.byKey(AppKeys.retryFreshInstallSetup));
        await tester.pumpAndSettle();
        expect(getter.previewCalls, 2);
      },
    );
  }

  testWidgets('Retry recovers once the preview succeeds', (tester) async {
    final getter = _FreshInstallGetter()..failNextGeneric = true;
    getter.rpc.granted.addAll(<String>[
      'source:fdroid',
      'network:host:f-droid.org',
    ]);
    await _openSetupPage(tester, getter);
    expect(find.byKey(AppKeys.retryFreshInstallSetup), findsOneWidget);
    await tester.tap(find.byKey(AppKeys.retryFreshInstallSetup));
    await tester.pumpAndSettle();
    expect(
      find.byKey(AppKeys.setupCandidate('android/app/com.example')),
      findsOneWidget,
    );
  });

  testWidgets('Updates hides fresh-install setup without the Android host '
      'bridge', (tester) async {
    final getter = _FreshInstallGetter(needsSetup: true);
    await tester.pumpWidget(UpgradeAllApp(getter: getter, hostBridge: null));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.openFreshInstallSetup), findsNothing);
    expect(find.text('Set up installed apps'), findsNothing);
  });

  testWidgets('Updates shows fresh-install setup with the Android host '
      'bridge', (tester) async {
    final getter = _FreshInstallGetter(needsSetup: true);
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.openFreshInstallSetup), findsOneWidget);
  });
}
