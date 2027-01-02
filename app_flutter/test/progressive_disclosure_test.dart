import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/settings/background_settings_section.dart';
import 'package:upgradeall/getter_adapter.dart';

/// Fake getter JSON-RPC: provider setup + permissions, where
/// allow_free_network is requested only by a package script (Clover),
/// exactly like the reported bug.
class _Backend implements GetterRpcClient {
  final Set<String> granted = <String>{};
  final List<String> calls = <String>[];

  static const Map<String, List<String>> requests = <String, List<String>>{
    'source:github': <String>['github'],
    'network:host:api.github.com': <String>['github'],
    'source:fdroid': <String>['fdroid'],
    'network:host:f-droid.org': <String>['fdroid'],
    'allow_free_network': <String>['script:android/ceui.lisa.slinky:9999.lua'],
  };

  Map<String, Object?> listJson() => <String, Object?>{
    'permissions': <Object?>[
      for (final entry in requests.entries)
        <String, Object?>{
          'id': entry.key,
          'requested': true,
          'granted': granted.contains(entry.key),
          'subjects': entry.value,
        },
    ],
    'pending': <String>[
      for (final id in requests.keys)
        if (!granted.contains(id)) id,
    ],
  };

  static Map<String, Object?> descriptor(String id, String name) =>
      <String, Object?>{
        'provider_id': id,
        'display_name': name,
        'modes': <Object?>[
          <String, Object?>{
            'id': 'anonymous',
            'title': 'No account',
            'privacy_level': 'none',
            'recommended': true,
            'one_tap': true,
            'capabilities': <String>['check_updates'],
          },
        ],
      };

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add(method);
    switch (method) {
      case 'local.settings':
        expect(params['action'], 'peer_list');
        return {'legacy_imported': true, 'peers': []};
      case 'permissions.list':
        return listJson();
      case 'permissions.grant':
        granted.add(params['id']! as String);
        return <String, Object?>{'id': params['id'], 'granted': true};
      case 'permissions.revoke':
        granted.remove(params['id']);
        return <String, Object?>{'id': params['id'], 'granted': false};
      case 'permissions.grantAllPending':
        granted.addAll(requests.keys);
        return listJson();
      case 'provider.setup.list':
        return <String, Object?>{
          'providers': <Object?>[
            descriptor('github', 'GitHub'),
            descriptor('fdroid', 'F-Droid'),
          ],
        };
      case 'provider.setup.status':
        return <String, Object?>{
          'provider_id': params['provider_id'],
          'state': params['provider_id'] == 'github' ? 'ready' : 'unconfigured',
          'active_mode': 'anonymous',
          'capabilities': <String>['check_updates'],
        };
      default:
        throw GetterRpcException(code: -32601, message: 'unknown: $method');
    }
  }
}

class _Getter extends FakeGetterAdapter implements LocalGetterRpcClient {
  _Getter(this.backend);

  final _Backend backend;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => backend.jsonRpc(method, params);
}

Future<void> _pumpSources(
  WidgetTester tester,
  _Backend backend, {
  ShellDestination destination = ShellDestination.sources,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final grants = SourcePermissionGrantStore(rpcClient: backend);
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: _Getter(backend),
      grants: grants,
      initialDestination: destination,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Sources overview is compact and drills down', (tester) async {
    final backend = _Backend();
    await _pumpSources(tester, backend);

    // Compact provider rows, no expanded setup cards on the overview.
    expect(find.byKey(AppKeys.providerSetupRow('github')), findsOneWidget);
    expect(find.byKey(AppKeys.providerSetupRow('fdroid')), findsOneWidget);
    expect(find.byKey(AppKeys.providerSetupCard('github')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.providerSetupRow('github')),
        matching: find.text('Ready'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.providerSetupRow('fdroid')),
        matching: find.text('Needs setup'),
      ),
      findsOneWidget,
    );

    // Permissions and devices are single summary rows.
    expect(find.byKey(AppKeys.sourcesPermissionsRow), findsOneWidget);
    expect(find.byKey(AppKeys.sourcesDevicesRow), findsOneWidget);
    expect(find.byKey(AppKeys.providerRow('github')), findsNothing);
    expect(find.text('Add device'), findsNothing);
    // 5 pending including allow_free_network.
    expect(find.text('5 waiting for your approval'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.providerSetupRow('github')));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.providerDetailRoute), findsOneWidget);
    expect(find.byKey(AppKeys.providerSetupCard('github')), findsOneWidget);
    expect(find.byKey(AppKeys.providerSetupCard('fdroid')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.sourcesDevicesRow));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.devicesRoute), findsOneWidget);
    expect(find.text('Add device'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.sourcesPermissionsRow));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.permissionsRoute), findsOneWidget);
  });

  testWidgets(
    'allow_free_network requested by a script is listed and grantable',
    (tester) async {
      final backend = _Backend();
      await _pumpSources(tester, backend);
      await tester.tap(find.byKey(AppKeys.sourcesPermissionsRow));
      await tester.pumpAndSettle();

      final row = find.byKey(AppKeys.globalPermissionRow('allow_free_network'));
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: row,
          matching: find.text('Internet access for app scripts'),
        ),
        findsOneWidget,
      );
      expect(find.text('allow_free_network'), findsNothing);

      await tester.tap(
        find.byKey(AppKeys.grantPermission('allow_free_network')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();
      expect(backend.granted, contains('allow_free_network'));

      // Still listed once granted, and can be revoked.
      expect(row, findsOneWidget);
      await tester.tap(
        find.byKey(AppKeys.revokePermission('allow_free_network')),
      );
      await tester.pumpAndSettle();
      expect(backend.granted.contains('allow_free_network'), isFalse);
    },
  );

  testWidgets('grant all pending also grants allow_free_network', (
    tester,
  ) async {
    final backend = _Backend();
    await _pumpSources(tester, backend);
    await tester.tap(find.byKey(AppKeys.sourcesPermissionsRow));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.grantAllPermissions));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(AppKeys.grantConfirmSheet),
        matching: find.text('Internet access for app scripts'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(AppKeys.confirmGrant));
    await tester.pumpAndSettle();
    expect(backend.granted, containsAll(_Backend.requests.keys));
  });

  testWidgets('Settings overview drills down to background, installation and '
      'devices', (tester) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.settingsBackgroundRow), findsOneWidget);
    expect(find.byKey(AppKeys.settingsInstallationRow), findsOneWidget);
    expect(find.byKey(AppKeys.settingsDevicesRow), findsOneWidget);
    expect(find.byKey(AppKeys.backgroundChecksSwitch), findsNothing);
    expect(find.byKey(AppKeys.installerMethodTile), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.settingsShell),
        matching: find.byType(ListView),
      ),
      findsNothing,
    );

    await tester.tap(find.byKey(AppKeys.settingsBackgroundRow));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.backgroundSettingsRoute), findsOneWidget);
    expect(find.byType(BackgroundSettingsSection), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.settingsInstallationRow));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.installationSettingsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.installerMethodTile), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.settingsDevicesRow));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.devicesRoute), findsOneWidget);
  });

  testWidgets('tapping the detail permission banner grants network access', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(420, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: DemoGetterAdapter(),
        initialDestination: ShellDestination.library,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppKeys.appRow('android/app/org.schabi.newpipe')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
    final banner = find.byKey(AppKeys.detailPermissionBanner);
    expect(banner, findsOneWidget);
    expect(find.text('Network access required'), findsOneWidget);

    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.grantConfirmSheet), findsOneWidget);
    await tester.tap(find.byKey(AppKeys.confirmGrant));
    await tester.pumpAndSettle();
    expect(find.text('Internet access allowed'), findsWidgets);

    // Once granted, tapping opens permissions management.
    await tester.tap(banner);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.permissionsRoute), findsOneWidget);
  });

  testWidgets(
    'detail permission banner grants all package permissions in one confirmation and clears stale errors',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final getter = _V2rayPermissionGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      // Updates initially shows the stale permission diagnostic in plain language.
      expect(
        find.textContaining('getter.permission_required:'),
        findsNothing,
      );
      expect(
        find.textContaining('Network access permission required'),
        findsWidgets,
      );

      // Open V2rayNG detail page.
      await tester.tap(find.text('V2rayNG'));
      await tester.pumpAndSettle();

      // Banner should advertise all 3 missing permissions (allow_free_network + source:github + network:host:api.github.com).
      final banner = find.byKey(AppKeys.detailPermissionBanner);
      expect(banner, findsOneWidget);
      expect(find.text('3 permissions required'), findsOneWidget);

      // Tapping opens ONE ADR-0015 confirmation sheet listing all 3 permissions.
      await tester.tap(banner);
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
      expect(
        find.descendant(of: sheet, matching: find.text('Use the GitHub source')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: sheet,
          matching: find.text('Connect to api.github.com'),
        ),
        findsOneWidget,
      );

      // Declining grants nothing (ADR-0015).
      await tester.tap(find.byKey(AppKeys.cancelGrant));
      await tester.pumpAndSettle();
      expect(getter.granted, isEmpty);

      // Confirming grants all 3 and clears stale diagnostics on Detail and Updates.
      await tester.tap(banner);
      await tester.pumpAndSettle();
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
      expect(find.text('Internet access allowed'), findsWidgets);
      expect(
        find.textContaining('getter.permission_required:'),
        findsNothing,
      );

      // Navigating back to Updates shows the stale permission error is cleared.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.textContaining('getter.permission_required:'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'detail Check update permission_required error renders plain language and clears after granting',
    (tester) async {
      tester.view.physicalSize = const Size(420, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final getter = _V2rayPermissionGetterAdapter(
        initialGranted: <String>{'allow_free_network'},
      );
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: getter,
          initialDestination: ShellDestination.library,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('V2rayNG'));
      await tester.pumpAndSettle();

      // Trigger Check update while source:github & network:host:api.github.com are still missing.
      await tester.tap(
        find.byKey(AppKeys.checkPackageUpdate(_v2rayPackageId)),
      );
      await tester.pumpAndSettle();

      // Raw GetterBridgeException must NOT be shown; plain-language prompt IS shown.
      expect(find.textContaining('GetterBridgeException'), findsNothing);
      expect(find.textContaining('Use the GitHub source'), findsWidgets);
      expect(find.textContaining('Connect to api.github.com'), findsWidgets);

      // Granting from the detail banner clears the check error.
      await tester.tap(find.byKey(AppKeys.detailPermissionBanner));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.confirmGrant));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.updateCheckError), findsNothing);
      expect(
        getter.granted,
        containsAll(<String>['source:github', 'network:host:api.github.com']),
      );
    },
  );
}

const String _v2rayPackageId = 'android/github/2dust/v2rayNG/com.v2ray.ang';

class _V2rayPermissionGetterAdapter extends FakeGetterAdapter
    implements GetterRpcClient {
  _V2rayPermissionGetterAdapter({Set<String>? initialGranted})
    : granted = <String>{...?initialGranted};

  final Set<String> granted;

  static const Map<String, List<String>> _requests = <String, List<String>>{
    'allow_free_network': <String>['script:$_v2rayPackageId:9999.lua'],
    'source:github': <String>['github'],
    'network:host:api.github.com': <String>['github'],
  };

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    final missing = <String>[
      if (!granted.contains('allow_free_network')) 'allow_free_network',
      if (granted.contains('allow_free_network') &&
          !granted.contains('source:github'))
        'source:github',
      if (granted.contains('allow_free_network') &&
          !granted.contains('network:host:api.github.com'))
        'network:host:api.github.com',
    ];
    return GetterSnapshot(
      status: 'Getter already initialized',
      updateCount: 0,
      apps: <AppSummary>[
        AppSummary(
          id: _v2rayPackageId,
          name: 'V2rayNG',
          installedVersion: null,
          latestVersion: null,
          hasFreeNetworkWarning: true,
          updateStatus: 'not_installed',
          repositoryId: 'upgradeall-official',
          diagnostics: missing.isEmpty
              ? const <GetterDiagnostic>[]
              : <GetterDiagnostic>[
                  GetterDiagnostic(
                    code: 'permission_required',
                    message: 'getter.permission_required:${missing.join(',')}',
                  ),
                ],
        ),
      ],
      repositories: const <RepositorySummary>[
        RepositorySummary(id: 'upgradeall-official', priority: 50),
      ],
    );
  }

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    final missing = <String>[
      if (!granted.contains('source:github')) 'source:github',
      if (!granted.contains('network:host:api.github.com'))
        'network:host:api.github.com',
    ];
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

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'permissions.list':
        return <String, Object?>{
          'permissions': <Object?>[
            for (final entry in _requests.entries)
              <String, Object?>{
                'id': entry.key,
                'requested': true,
                'granted': granted.contains(entry.key),
                'subjects': entry.value,
              },
          ],
          'pending': <String>[
            for (final id in _requests.keys)
              if (!granted.contains(id)) id,
          ],
          'granted': granted.toList(),
        };
      case 'permissions.grant':
        final ids = params['ids'];
        if (ids is List) granted.addAll(ids.whereType<String>());
        final id = params['id'];
        if (id is String) granted.add(id);
        return jsonRpc('permissions.list');
      case 'permissions.revoke':
        final id = params['id'];
        if (id is String) granted.remove(id);
        return jsonRpc('permissions.list');
      default:
        return <String, Object?>{};
    }
  }
}
