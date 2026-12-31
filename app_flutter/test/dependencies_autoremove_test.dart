import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/runtime_tasks_store.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/features/dependencies/package_dependencies_section.dart';
import 'package:upgradeall/features/dependencies/unused_dependencies_section.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/legacy_migration_platform.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeDepsGetter extends FakeGetterAdapter implements GetterRpcClient {
  _FakeDepsGetter({
    required this.unused,
    Map<String, Map<String, Object?>>? depsByPkg,
  }) : depsByPkg = depsByPkg ?? <String, Map<String, Object?>>{};

  final List<Map<String, Object?>> unused;
  final Map<String, Map<String, Object?>> depsByPkg;
  final List<String> keptAtoms = <String>[];
  final List<List<String>?> autoremoveCalls = <List<String>?>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'package.autoremove_plan':
        return <String, Object?>{
          'unused_dependencies': List<Map<String, Object?>>.from(unused),
          'world_packages': <String>[],
          'vdb_packages': unused.map((e) => e['package_id'] as String).toList(),
        };
      case 'package.autoremove':
        final rawIds = params['package_ids'] as List<Object?>?;
        final ids = rawIds?.whereType<String>().toList();
        autoremoveCalls.add(ids);
        final targets = ids == null || ids.isEmpty
            ? unused.map((e) => e['package_id'] as String).toList()
            : ids;
        final removed = <String>[];
        unused.removeWhere((e) {
          final id = e['package_id'] as String;
          if (targets.contains(id)) {
            removed.add(id);
            return true;
          }
          return false;
        });
        return <String, Object?>{
          'removed': removed,
          'skipped': <Object?>[],
          'results': removed
              .map(
                (id) => <String, Object?>{
                  'package_id': id,
                  'removed': true,
                },
              )
              .toList(),
        };
      case 'world.add':
      case 'world.select':
        final atom = params['atom'] as String;
        keptAtoms.add(atom);
        unused.removeWhere((e) => e['package_id'] == atom);
        final detail = depsByPkg[atom];
        if (detail != null) {
          detail['is_world'] = true;
        }
        return <String, Object?>{'atom': atom, 'in_world': true};
      case 'package.dependencies':
        final pkgId = params['package_id'] as String;
        return depsByPkg[pkgId] ??
            <String, Object?>{
              'package_id': pkgId,
              'installed_version': null,
              'is_world': true,
              'dependencies': <Object?>[],
              'required_by': <Object?>[],
              'transitive_order': <String>[pkgId],
              'cycles': <Object?>[],
              'conflicts': <Object?>[],
            };
      default:
        throw GetterRpcException(code: -32601, message: 'unknown $method');
    }
  }
}

Widget _wrap(_FakeDepsGetter getter, Widget child, {Locale? locale}) {
  return AppServices(
    getter: getter,
    legacyMigrationPlatform: const NoopLegacyMigrationPlatform(),
    tasks: RuntimeTasksStore(getter),
    grants: SourcePermissionGrantStore(),
    hostBridge: null,
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  testWidgets('UnusedDependenciesSection hides when empty', (tester) async {
    final getter = _FakeDepsGetter(unused: <Map<String, Object?>>[]);
    await tester.pumpWidget(_wrap(getter, const UnusedDependenciesSection()));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.unusedDependenciesSection), findsNothing);
  });

  testWidgets(
    'UnusedDependenciesSection supports Keep, single Uninstall, and Uninstall all with confirmation',
    (tester) async {
      final getter = _FakeDepsGetter(
        unused: <Map<String, Object?>>[
          <String, Object?>{
            'package_id': 'android/lib.alpha',
            'installed_version': '1.2.0',
            'name': 'Alpha Runtime',
            'reason': 'unused',
          },
          <String, Object?>{
            'package_id': 'android/lib.beta',
            'installed_version': '2.0.1',
            'name': 'Beta Helper',
            'reason': 'unused',
          },
          <String, Object?>{
            'package_id': 'android/lib.gamma',
            'installed_version': '0.9.0',
            'name': 'Gamma Core',
            'reason': 'unused',
          },
        ],
      );

      await tester.pumpWidget(
        _wrap(
          getter,
          const UnusedDependenciesSection(),
          locale: const Locale('zh'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('闲置依赖 (3)'), findsOneWidget);
      expect(find.text('一键卸载'), findsOneWidget);
      expect(find.text('Alpha Runtime'), findsOneWidget);
      expect(find.text('Beta Helper'), findsOneWidget);
      expect(find.text('Gamma Core'), findsOneWidget);

      // Keep Alpha Runtime -> promotes to @world
      await tester.tap(
        find.byKey(AppKeys.keepUnusedDependency('android/lib.alpha')),
      );
      await tester.pumpAndSettle();
      expect(getter.keptAtoms, <String>['android/lib.alpha']);
      expect(find.text('闲置依赖 (2)'), findsOneWidget);
      expect(find.text('Alpha Runtime'), findsNothing);

      // Uninstall Beta Helper individually
      await tester.tap(
        find.byKey(AppKeys.uninstallUnusedDependency('android/lib.beta')),
      );
      await tester.pumpAndSettle();
      expect(getter.autoremoveCalls.last, <String>['android/lib.beta']);
      expect(find.text('闲置依赖 (1)'), findsOneWidget);
      expect(find.text('Beta Helper'), findsNothing);

      // Uninstall all remaining (Gamma Core) with confirmation dialog
      await tester.tap(find.byKey(AppKeys.unusedDependenciesUninstallAll));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.uninstallAllConfirmDialog), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.confirmUninstallAll));
      await tester.pumpAndSettle();
      expect(getter.autoremoveCalls.last, isNull);
      expect(find.byKey(AppKeys.unusedDependenciesSection), findsNothing);
    },
  );

  testWidgets(
    'PackageDependenciesSection renders constraints, conflicts, required_by, and Keep as manual',
    (tester) async {
      final getter = _FakeDepsGetter(
        unused: <Map<String, Object?>>[],
        depsByPkg: <String, Map<String, Object?>>{
          'android/lsposed': <String, Object?>{
            'package_id': 'android/lsposed',
            'installed_version': '1.9.2',
            'is_world': false,
            'dependencies': <Map<String, Object?>>[
              <String, Object?>{
                'atom': '>=android/zygisk-1.0.0',
                'package_id': 'android/zygisk',
                'constraint': '>=1.0.0',
                'installed_version': '1.2.0',
                'satisfied': true,
                'status': 'satisfied',
                'reason': null,
              },
              <String, Object?>{
                'atom': '>=android/riru-26.0',
                'package_id': 'android/riru',
                'constraint': '>=26.0',
                'installed_version': '25.4',
                'satisfied': false,
                'status': 'version_mismatch',
                'reason': 'installed version 25.4 does not satisfy >=26.0',
              },
            ],
            'required_by': <Map<String, Object?>>[
              <String, Object?>{
                'package_id': 'android/lspmodule',
                'atom': '<android/lsposed-2.0.0',
                'constraint': '<2.0.0',
                'installed_version': '3.0.0',
                'satisfied': true,
                'status': 'conflict',
                'reason':
                    'candidate version 2.0.0 of android/lsposed violates <2.0.0 required by android/lspmodule',
              },
            ],
            'conflicts': <Map<String, Object?>>[
              <String, Object?>{
                'target_package_id': 'android/lsposed',
                'candidate_version': '2.0.0',
                'required_by': 'android/lspmodule',
                'atom': '<android/lsposed-2.0.0',
                'constraint': '<2.0.0',
                'reason':
                    'candidate version 2.0.0 of android/lsposed violates <2.0.0 required by android/lspmodule',
              },
            ],
          },
        },
      );

      const app = AppSummary(
        id: 'android/lsposed',
        name: 'LSPosed',
        repositoryId: 'main',
        installedVersion: '1.9.2',
        latestVersion: '2.0.0',
        updateStatus: 'available',
        hasFreeNetworkWarning: false,
      );

      await tester.pumpWidget(
        _wrap(
          getter,
          const PackageDependenciesSection(app: app),
          locale: const Locale('zh'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.detailAutoInstalledBanner), findsOneWidget);
      expect(find.text('作为依赖自动安装'), findsOneWidget);
      expect(find.text('版本依赖冲突'), findsOneWidget);
      expect(find.text('依赖项'), findsOneWidget);
      expect(find.text('>=1.0.0'), findsOneWidget);
      expect(find.text('>=26.0'), findsOneWidget);
      expect(find.text('被以下应用依赖'), findsOneWidget);
      expect(find.text('<2.0.0'), findsOneWidget);

      // Promote to @world
      await tester.tap(find.byKey(AppKeys.detailKeepAsManual));
      await tester.pumpAndSettle();
      expect(getter.keptAtoms, <String>['android/lsposed']);
      expect(find.byKey(AppKeys.detailAutoInstalledBanner), findsNothing);
    },
  );
}
