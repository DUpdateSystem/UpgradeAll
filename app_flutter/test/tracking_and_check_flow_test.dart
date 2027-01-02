import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';

const String _v2rayId = 'android/github/2dust/v2rayNG/com.v2ray.ang';

Future<void> _openTab(WidgetTester tester, Key key) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'tracking a package from Discover refreshes Updates and Library without restarting',
    (tester) async {
      final getter = _DiscoverTrackingGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      // Initially nothing is tracked.
      expect(find.text('V2rayNG'), findsNothing);

      // Open Discover directly and track V2rayNG.
      await tester.tap(find.byKey(AppKeys.openDiscover).first);
      await tester.pumpAndSettle();

      if (find.text('V2rayNG').evaluate().isEmpty) {
        await tester.tap(
          find.descendant(
            of: find.byKey(AppKeys.discoverStoreRow('official')),
            matching: find.text('Official app source'),
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(find.text('V2rayNG'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(AppKeys.discoverTrackToggle(_v2rayId)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.discoverTrackToggle(_v2rayId)));
      await tester.pumpAndSettle();

      // Return to the unified Library shell and verify V2rayNG appears immediately (no restart).
      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('V2rayNG'), findsOneWidget);
    },
  );

  testWidgets(
    'detail Check update only checks, displays latest version, clears stale diagnostics, and requires explicit Download',
    (tester) async {
      final getter = _CheckFlowGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      // Initial Updates row shows stale permission diagnostic.
      expect(
        find.textContaining('Permission required: Use of the GitHub source'),
        findsOneWidget,
      );

      // Open V2rayNG detail page.
      await tester.tap(find.text('V2rayNG'));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
      expect(find.text('2.3.15'), findsNothing);

      // Tap Check update: must NOT start a download or jump to Tasks.
      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_v2rayId)));
      await tester.pumpAndSettle();

      expect(getter.checkCalls, 1);
      expect(getter.submittedActionIds, isEmpty);
      expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
      expect(find.byKey(AppKeys.downloadsRoute), findsNothing);
      expect(find.text('2.3.15'), findsWidgets);
      expect(
        find.textContaining('Permission required: Use of the GitHub source'),
        findsNothing,
      );
      expect(
        find.byKey(AppKeys.downloadPackageUpdate(_v2rayId)),
        findsOneWidget,
      );

      // Navigate back to Updates: stale permission diagnostic is cleared there too.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Permission required: Use of the GitHub source'),
        findsNothing,
      );

      // Re-open detail from Library, check again, and explicitly tap Download.
      await _openTab(tester, AppKeys.openApps);
      await tester.tap(find.text('V2rayNG'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_v2rayId)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.downloadPackageUpdate(_v2rayId)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(getter.submittedActionIds, <String>['action-v2ray-2.3.15']);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
      expect(find.byKey(AppKeys.downloadTaskRow('task-v2ray')), findsOneWidget);
    },
  );

  testWidgets(
    'detail Check update does not offer Download when the latest version is already installed',
    (tester) async {
      final getter = _InstalledCheckGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      await _openTab(tester, AppKeys.openApps);
      await tester.tap(find.text('V2rayNG'));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_v2rayId)));
      await tester.pumpAndSettle();

      expect(getter.checkCalls, 1);
      // The check used the installed version from the refreshed snapshot.
      expect(getter.checkedInstalledVersions, <String?>['2.3.15']);
      expect(find.byKey(AppKeys.downloadPackageUpdate(_v2rayId)), findsNothing);
      expect(find.text('Already up to date'), findsOneWidget);
      expect(find.textContaining('is ready to download'), findsNothing);
    },
  );
}

class _DiscoverTrackingGetterAdapter extends FakeGetterAdapter
    implements GetterRpcClient {
  final List<String> _world = <String>[];
  int _hash = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    return GetterSnapshot(
      status: 'Getter already initialized',
      updateCount: 0,
      apps: <AppSummary>[
        for (final id in _world)
          if (id.split('::').first == _v2rayId)
            const AppSummary(
              id: _v2rayId,
              name: 'V2rayNG',
              installedVersion: null,
              latestVersion: null,
              hasFreeNetworkWarning: true,
              updateStatus: 'not_installed',
              repositoryId: 'upgradeall-official',
              diagnostics: <GetterDiagnostic>[
                GetterDiagnostic(
                  code: 'permission_required',
                  message: 'getter.permission_required:allow_free_network',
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
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'repo.packages':
        return <String, Object?>{
          'repos': <Object?>[
            <String, Object?>{
              'repo': 'upgradeall-official',
              'synced': true,
              'package_count': 1,
            },
          ],
          'packages': <Object?>[
            <String, Object?>{
              'repo': 'upgradeall-official',
              'id': _v2rayId,
              'display_name': 'V2rayNG',
              'type': 'android:app',
            },
          ],
          'invalid_packages': <Object?>[],
        };
      case 'world.list':
        return <String, Object?>{
          'entries': <Object?>[
            for (final id in _world)
              <String, Object?>{'atom': id, 'package_id': id},
          ],
          'selected_sets': <String>[],
        };
      case 'config.list_entries':
        return <String, Object?>{
          'file': 'world',
          'path': 'var/lib/portage/world',
          'kind': 'world',
          'mode': 'simple',
          'exists': true,
          'base_hash': 'w$_hash',
          'entries': <Object?>[
            for (var i = 0; i < _world.length; i++)
              <String, Object?>{
                'line': i + 1,
                'kind': 'atom',
                'atom': _world[i],
                'package_id': _world[i],
              },
          ],
        };
      case 'atom.add':
        _world.add(params['atom'] as String);
        _hash++;
        return <String, Object?>{'base_hash': 'w$_hash'};
      case 'atom.remove':
        _world.remove(params['atom'] as String);
        _hash++;
        return <String, Object?>{'base_hash': 'w$_hash'};
      case 'permissions.list':
        return <String, Object?>{
          'permissions': <Object?>[],
          'pending': <Object?>[],
          'granted': <Object?>[],
        };
      default:
        return <String, Object?>{};
    }
  }
}

class _CheckFlowGetterAdapter extends FakeGetterAdapter {
  bool _checked = false;
  int checkCalls = 0;
  final List<String> submittedActionIds = <String>[];
  final List<RuntimeTaskSnapshot> _tasks = <RuntimeTaskSnapshot>[];

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    return GetterSnapshot(
      status: 'Getter already initialized',
      updateCount: 0,
      apps: <AppSummary>[
        AppSummary(
          id: _v2rayId,
          name: 'V2rayNG',
          installedVersion: null,
          latestVersion: _checked ? '2.3.15' : null,
          hasFreeNetworkWarning: true,
          updateStatus: 'not_installed',
          repositoryId: 'upgradeall-official',
          diagnostics: _checked
              ? const <GetterDiagnostic>[]
              : const <GetterDiagnostic>[
                  GetterDiagnostic(
                    code: 'permission_required',
                    message:
                        'getter.permission_required:source:github,network:host:api.github.com',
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
    checkCalls++;
    _checked = true;
    return RuntimeUpdateCheckResult.fromJson(<String, Object?>{
      'package': <String, Object?>{
        'id': packageId,
        'name': 'V2rayNG',
        'repository': 'upgradeall-official',
      },
      'update': <String, Object?>{
        'package_id': packageId,
        'status': 'update_available',
        'installed_version': installedVersion,
        'effective_local_version': installedVersion,
        'selected': <String, Object?>{
          'candidate': <String, Object?>{
            'version': '2.3.15',
            'artifacts': <Object?>[
              <String, Object?>{
                'name': 'v2rayNG_2.3.15_arm64-v8a.apk',
                'url':
                    'https://github.com/2dust/v2rayNG/releases/download/2.3.15/v2rayNG_2.3.15_arm64-v8a.apk',
              },
            ],
          },
        },
        'actions': <Object?>[],
      },
      'action': <String, Object?>{
        'action_id': 'action-v2ray-2.3.15',
        'package_id': packageId,
      },
    });
  }

  @override
  Future<RuntimeTaskSnapshot> submitRuntimeAction(String actionId) async {
    submittedActionIds.add(actionId);
    final task = RuntimeTaskSnapshot(
      taskId: 'task-v2ray',
      packageId: _v2rayId,
      status: 'running',
      phase: const RuntimeTaskPhase(category: 'downloading', reason: null),
      progress: const RuntimeTaskProgress(
        current: 512,
        total: 1024,
        unit: 'bytes',
      ),
      capabilities: const RuntimeTaskCapabilities(
        pause: true,
        resume: false,
        cancel: true,
        retry: false,
      ),
      currentDiagnostic: null,
      downloadedFile: null,
      updatedAt: 1766980800,
    );
    _tasks
      ..clear()
      ..add(task);
    return task;
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async {
    return List<RuntimeTaskSnapshot>.unmodifiable(_tasks);
  }
}

/// Snapshot says 2.3.15 is installed, but the check still returns an action
/// for 2.3.15 (as getter does when it is not told the installed version).
class _InstalledCheckGetterAdapter extends FakeGetterAdapter {
  int checkCalls = 0;
  final List<String?> checkedInstalledVersions = <String?>[];

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    return const GetterSnapshot(
      status: 'Getter already initialized',
      updateCount: 0,
      apps: <AppSummary>[
        AppSummary(
          id: _v2rayId,
          name: 'V2rayNG',
          installedVersion: '2.3.15',
          latestVersion: '2.3.15',
          hasFreeNetworkWarning: false,
          updateStatus: 'up_to_date',
          repositoryId: 'upgradeall-official',
        ),
      ],
      repositories: <RepositorySummary>[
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
    checkCalls++;
    checkedInstalledVersions.add(installedVersion);
    return RuntimeUpdateCheckResult.fromJson(<String, Object?>{
      'package': <String, Object?>{
        'id': packageId,
        'name': 'V2rayNG',
        'repository': 'upgradeall-official',
      },
      'update': <String, Object?>{
        'package_id': packageId,
        'status': 'update_available',
        'installed_version': installedVersion,
        'effective_local_version': installedVersion,
        'selected': <String, Object?>{
          'candidate': <String, Object?>{'version': '2.3.15'},
        },
        'actions': <Object?>[],
      },
      'action': <String, Object?>{
        'action_id': 'action-v2ray-2.3.15',
        'package_id': packageId,
      },
    });
  }
}
