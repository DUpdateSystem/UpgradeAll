import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
import 'package:upgradeall/getter_adapter.dart';

const String _termux = 'android/f-droid/app/com.termux';
const String _newpipe = 'android/github/TeamNewPipe/NewPipe';
const String _coolapk = 'android/coolapk/mark.via';
const String _magisk = 'android/github/LSPosed/LSPosed/magisk/zygisk_lsposed';

class _Backend implements GetterRpcClient {
  _Backend({this.reposConf = '', this.reposConfIsDirectory = false});

  String reposConf;
  bool reposConfIsDirectory;
  final Map<String, String> members = <String, String>{};
  final List<String> world = <String>[];
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  int _hash = 0;
  Map<String, Object?>? repoPackages;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'config.classify':
        return <String, Object?>{
          'files': <Object?>[
            <String, Object?>{
              'path': 'etc/portage/repos.conf',
              'kind': 'repos.conf',
              'mode': 'simple',
              'exists': true,
              'is_directory': reposConfIsDirectory,
            },
            if (reposConfIsDirectory)
              for (final m in members.keys)
                <String, Object?>{
                  'path': m,
                  'kind': 'repos.conf',
                  'mode': 'simple',
                  'exists': true,
                },
          ],
        };
      case 'file.read':
        final path = params['path'] as String;
        final exists = path == 'etc/portage/repos.conf'
            ? !reposConfIsDirectory
            : members.containsKey(path);
        final bytes = path == 'etc/portage/repos.conf'
            ? reposConf
            : members[path] ?? '';
        return <String, Object?>{
          'path': path,
          'kind': 'repos.conf',
          'mode': 'simple',
          'bytes': exists ? bytes : '',
          'base_hash': 'h$_hash',
          'exists': exists,
        };
      case 'file.write':
        final path = params['path'] as String;
        final bytes = params['bytes'] as String;
        if (path == 'etc/portage/repos.conf') {
          reposConf = bytes;
        } else {
          members[path] = bytes;
        }
        _hash++;
        return <String, Object?>{
          'path': path,
          'kind': 'repos.conf',
          'mode': 'simple',
          'bytes': bytes,
          'base_hash': 'h$_hash',
        };
      case 'repo.packages':
        return repoPackages ??
            <String, Object?>{
              'repos': <Object?>[],
              'packages': <Object?>[],
              'invalid_packages': <Object?>[],
            };
      case 'repo.sync':
        final repos = (params['repos'] as List?)?.cast<String>() ?? <String>[];
        return <String, Object?>{
          'repo_results': <Object?>[
            for (final r in repos)
              <String, Object?>{'repo': r, 'status': 'synced', 'changed': true},
          ],
          'changed_repos': repos,
          'sync_hooks': <String, Object?>{'executed': false},
        };
      case 'world.list':
        return <String, Object?>{
          'entries': <Object?>[
            for (final id in world)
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
            for (var i = 0; i < world.length; i++)
              <String, Object?>{
                'line': i + 1,
                'kind': 'atom',
                'atom': world[i],
                'package_id': world[i],
              },
          ],
        };
      case 'atom.add':
        world.add(params['atom'] as String);
        _hash++;
        return <String, Object?>{'base_hash': 'w$_hash'};
      case 'atom.remove':
        world.remove(params['atom'] as String);
        _hash++;
        return <String, Object?>{'base_hash': 'w$_hash'};
      case 'permissions.list':
        return <String, Object?>{
          'permissions': <Object?>[
            <String, Object?>{
              'id': 'source:fdroid:izzyondroid',
              'requested': true,
              'granted': false,
              'subjects': <String>['fdroid:izzyondroid'],
            },
            <String, Object?>{
              'id': 'network:host:apt.izzysoft.de',
              'requested': true,
              'granted': false,
              'subjects': <String>['fdroid:izzyondroid'],
            },
            <String, Object?>{
              'id': 'source:lsposed',
              'requested': true,
              'granted': true,
              'subjects': <String>['lsposed'],
            },
          ],
          'pending': <String>[
            'source:fdroid:izzyondroid',
            'network:host:apt.izzysoft.de',
          ],
        };
      case 'provider.setup.list':
        return <String, Object?>{
          'providers': <Object?>[
            _descriptor('izzyondroid', 'IzzyOnDroid'),
            _descriptor('lsposed', 'LSPosed'),
            _descriptor('github', 'GitHub'),
          ],
        };
      case 'provider.setup.status':
        final id = params['provider_id'] as String;
        return <String, Object?>{
          'provider_id': id,
          'state': 'ready',
          'active_mode': 'anonymous',
          'identity_label': 'zero-config',
          'capabilities': <String>['check_updates', 'download'],
        };
    }
    throw GetterRpcException(code: -32601, message: 'unknown: $method');
  }

  static Map<String, Object?> _descriptor(String id, String name) =>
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
            'capabilities': <String>['check_updates', 'download'],
          },
        ],
      };

  List<String> methods() => calls.map((c) => c.$1).toList();
}

class _Catalog implements RepositoryCatalogSource {
  _Catalog(this.packages);

  final List<RepositoryPackageEntry> packages;

  @override
  Future<RepositoryCatalog> listRepositoryPackages() async => RepositoryCatalog(
    repositories: <RepositoryCatalogRepository>[
      RepositoryCatalogRepository(
        id: 'upgradeall-official',
        synced: packages.isNotEmpty,
        packageCount: packages.length,
      ),
    ],
    packages: packages,
  );
}

class _Getter extends FakeGetterAdapter
    implements GetterRpcClient, RepositoryCatalogSource {
  _Getter(this.backend, this.catalog);

  final _Backend backend;
  final _Catalog catalog;
  Completer<GetterSnapshot>? refresh;
  String? checkedRepo;

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    checkedRepo = repositoryId;
    throw StateError('Check recorded');
  }

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => backend.jsonRpc(method, params);

  @override
  Future<RepositoryCatalog> listRepositoryPackages() =>
      catalog.listRepositoryPackages();

  @override
  Future<GetterSnapshot> loadSnapshot() async => refresh?.future ?? initial;

  static const initial = GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
  );
}

class _RpcGetter extends FakeGetterAdapter implements GetterRpcClient {
  _RpcGetter(this.backend);

  final _Backend backend;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => backend.jsonRpc(method, params);

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
  );
}

class _OfficialCrossPlatformBackend extends _Backend {
  final Map<String, Map<String, Object?>>
  metadata = <String, Map<String, Object?>>{
    for (final id in const <String>[
      'generic/github/Niko1221/Strata',
      'generic/github/earendil-works/pi',
      'generic/nodejs',
    ])
      id:
          (jsonDecode(
                    File(
                      '../core-getter/src/main/rust/getter/crates/getter-operations/tests/fixtures/official_cross_platform/$id/metadata.jsonc',
                    ).readAsStringSync(),
                  )
                  as Map)
              .cast<String, Object?>(),
  };

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final result = await super.jsonRpc(method, params);
    if (method == 'repo.sync') {
      repoPackages = <String, Object?>{
        'repos': <Object?>[
          <String, Object?>{
            'repo': 'upgradeall-official',
            'synced': true,
            'package_count': metadata.length,
            'sync_git_branch': 'lua-packages-v1',
            'checked_out_branch': 'lua-packages-v1',
            'packages_subdir': 'packages',
          },
        ],
        'packages': <Object?>[
          for (final entry in metadata.entries)
            <String, Object?>{
              'repo': 'upgradeall-official',
              'id': entry.key,
              'display_name': entry.value['display_name'],
              'type': entry.value['type'],
              'platforms': entry.value['platforms'],
            },
        ],
        'invalid_packages': <Object?>[],
      };
    }
    return result;
  }
}

const List<RepositoryPackageEntry> _packages = <RepositoryPackageEntry>[
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _termux,
    displayName: 'Termux',
    type: 'android:app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _newpipe,
    displayName: 'NewPipe',
    type: 'android:app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _coolapk,
    displayName: 'Via Browser',
    type: 'android:app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _magisk,
    displayName: 'LSPosed',
    type: 'magisk:module',
  ),
];

Widget _discoverApp(_Getter getter) {
  return UpgradeAllApp(
    getter: getter,
    initialDestination: ShellDestination.sources,
  );
}

Future<void> _expandAllStores(WidgetTester tester) async {
  for (final id in <String>[
    'official',
    'fdroid',
    'coolapk',
    'magisk',
    'github',
    'gitlab',
  ]) {
    final store = find.byKey(AppKeys.discoverStoreRow(id));
    final forge = find.byKey(AppKeys.discoverForgeRow(id));
    final row = store.evaluate().isNotEmpty ? store : forge;
    if (row.evaluate().isEmpty) continue;
    final collapsed = find.descendant(
      of: row,
      matching: find.byIcon(Icons.expand_more),
    );
    if (collapsed.evaluate().isEmpty) continue;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: row, matching: find.byType(ListTile)).first,
    );
    await tester.pumpAndSettle();
  }
}

Future<void> _openDiscover(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(AppKeys.sourcesOpenDiscover),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byKey(AppKeys.sourcesOpenDiscover));
  await tester.pumpAndSettle();
}

void main() {
  test('official repo detection parses repos.conf sections', () {
    expect(
      OfficialLuaRepository.configuredAlias(
        '[other]\nsync-uri = https://example.com/x.git\n',
      ),
      isNull,
    );
    expect(
      OfficialLuaRepository.configuredAlias(
        '[mine]\nsync-type = git\n'
        'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules.git\n',
      ),
      'mine',
    );
  });

  test('category derives from package id and metadata type', () {
    expect(_packages[0].category, 'fdroid');
    expect(_packages[1].category, 'github');
    expect(_packages[2].category, 'coolapk');
    expect(_packages[3].category, 'magisk');
    expect(_packages[1].matches('newpipe'), isTrue);
    expect(_packages[1].matches('coolapk'), isFalse);
  });

  test('official preset writes repos.conf then syncs that repo', () async {
    final backend = _Backend(reposConf: '[local]\npriority = 100\n');
    final result = await OfficialRepositoryPreset(
      GetterConfigRpcClient(backend),
    ).addAndSync();
    expect(result.alias, 'upgradeall-official');
    expect(result.alreadyConfigured, isFalse);
    expect(backend.reposConf, contains('[local]'));
    expect(backend.reposConf, contains('[upgradeall-official]'));
    expect(
      backend.reposConf,
      contains('sync-uri = ${OfficialLuaRepository.syncUri}'),
    );
    final sync = backend.calls.firstWhere((c) => c.$1 == 'repo.sync');
    expect(sync.$2['repos'], <String>['upgradeall-official']);
  });

  test('official preset is idempotent and supports repos.conf dirs', () async {
    final configured = _Backend(
      reposConf:
          '[rules]\nsync-type = git\n'
          'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules\n'
          'sync-git-branch = lua-packages-v1\n'
          'packages-subdir = packages\n',
    );
    final again = await OfficialRepositoryPreset(
      GetterConfigRpcClient(configured),
    ).addAndSync();
    expect(again.alreadyConfigured, isTrue);
    expect(again.alias, 'rules');
    expect(configured.methods(), isNot(contains('file.write')));

    final dir = _Backend(reposConfIsDirectory: true);
    await OfficialRepositoryPreset(GetterConfigRpcClient(dir)).addAndSync();
    expect(
      dir.members[OfficialLuaRepository.reposConfMemberPath],
      contains('[upgradeall-official]'),
    );
  });

  testWidgets('Discover lists, searches, filters and tracks packages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = _Backend()..world.add(_termux);
    final getter = _Getter(backend, _Catalog(_packages));
    await tester.pumpWidget(_discoverApp(getter));
    await _openDiscover(tester);

    expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);
    expect(find.byKey(AppKeys.discoverStoreRow('official')), findsOneWidget);
    // Stores are collapsed until tapped.
    expect(
      find.byKey(AppKeys.discoverRow('upgradeall-official', _termux)),
      findsNothing,
    );
    await _expandAllStores(tester);
    for (final p in _packages) {
      expect(
        find.byKey(AppKeys.discoverRow(p.repositoryId, p.packageId)),
        findsOneWidget,
      );
    }
    expect(find.byKey(AppKeys.discoverTrackedBadge(_termux)), findsOneWidget);

    // Live search by display name.
    await tester.enterText(find.byKey(AppKeys.discoverSearch), 'via');
    await tester.pumpAndSettle();
    expect(
      find.byKey(AppKeys.discoverRow('upgradeall-official', _coolapk)),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.discoverRow('upgradeall-official', _newpipe)),
      findsNothing,
    );
    await tester.enterText(find.byKey(AppKeys.discoverSearch), '');
    await tester.pumpAndSettle();

    // Clearing the search collapses stores again.
    expect(
      find.byKey(AppKeys.discoverRow('upgradeall-official', _termux)),
      findsNothing,
    );
    await _expandAllStores(tester);

    // Track NewPipe through atom.add on world.
    await tester.tap(find.byKey(AppKeys.discoverTrackToggle(_newpipe)));
    await tester.pumpAndSettle();
    expect(backend.world, contains('$_newpipe::upgradeall-official'));
    expect(find.byKey(AppKeys.discoverTrackedBadge(_newpipe)), findsOneWidget);

    // Untrack Termux through atom.remove.
    await tester.tap(find.byKey(AppKeys.discoverTrackToggle(_termux)));
    await tester.pumpAndSettle();
    expect(backend.world, isNot(contains(_termux)));
    expect(find.byKey(AppKeys.discoverTrackedBadge(_termux)), findsNothing);
    final atomCalls = backend.calls
        .where((c) => c.$1 == 'atom.add' || c.$1 == 'atom.remove')
        .toList();
    expect(atomCalls.map((c) => c.$2['file']), everyElement('world'));
  });

  testWidgets(
    'Discover binds only the selected repository and checks that row',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = _Backend();
      final getter = _Getter(
        backend,
        _Catalog([
          _packages.first,
          const RepositoryPackageEntry(
            repositoryId: 'overlay',
            packageId: _termux,
            displayName: 'Overlay Termux',
          ),
        ]),
      );
      await tester.pumpWidget(_discoverApp(getter));
      await _openDiscover(tester);
      await _expandAllStores(tester);
      final row = find.byKey(AppKeys.discoverRow('overlay', _termux));
      await tester.tap(
        find.descendant(
          of: row,
          matching: find.byKey(AppKeys.discoverTrackToggle(_termux)),
        ),
      );
      await tester.pumpAndSettle();
      expect(backend.world, ['$_termux::overlay']);
      expect(find.byKey(AppKeys.discoverTrackedBadge(_termux)), findsOneWidget);
      await tester.tap(find.text('Overlay Termux'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_termux)));
      await tester.pumpAndSettle();
      expect(getter.checkedRepo, 'overlay');
    },
  );

  testWidgets('Sources keeps its position while the snapshot refreshes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(410, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final getter = _Getter(_Backend(), _Catalog(_packages));
    await tester.pumpWidget(_discoverApp(getter));
    await tester.pumpAndSettle();
    final discover = find.byKey(AppKeys.sourcesOpenDiscover);
    await tester.scrollUntilVisible(
      discover,
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final y = tester.getTopLeft(discover).dy;
    getter.refresh = Completer<GetterSnapshot>();
    ShellScope.read(tester.element(discover)).reloadSnapshot();
    await tester.pump();
    expect(discover, findsOneWidget);
    expect(tester.getTopLeft(discover).dy, closeTo(y, 1));
    getter.refresh!.complete(_Getter.initial);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(discover).dy, closeTo(y, 1));
  });

  testWidgets('Discover empty state offers the official repo preset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = _Backend();
    final getter = _Getter(backend, _Catalog(const <RepositoryPackageEntry>[]));
    await tester.pumpWidget(_discoverApp(getter));
    await _openDiscover(tester);
    expect(find.byKey(AppKeys.discoverStoreRow('official')), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.discoverOfficialAdd));
    await tester.pumpAndSettle();
    expect(backend.reposConf, contains('[upgradeall-official]'));
    expect(backend.methods(), contains('repo.sync'));
    expect(find.byKey(AppKeys.discoverOfficialConfigured), findsOneWidget);
  });

  testWidgets('Add package links to Discover', (tester) async {
    final getter = _Getter(_Backend(), _Catalog(_packages));
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: getter,
        initialDestination: ShellDestination.library,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openDiscover).first);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);
  });

  testWidgets(
    'Sources keeps Discover in place when scrolling back from permissions',
    (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = _Backend();
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: _Getter(backend, _Catalog(_packages)),
          grants: SourcePermissionGrantStore(rpcClient: backend),
          initialDestination: ShellDestination.sources,
        ),
      );
      await tester.pumpAndSettle();
      final scrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.openInstalledAutogen),
        200,
        scrollable: scrollable,
      );
      await tester.pumpAndSettle();
      final discover = find.byKey(AppKeys.sourcesOpenDiscover);
      await tester.scrollUntilVisible(discover, -100, scrollable: scrollable);
      await tester.pump();
      final top = tester.getTopLeft(discover).dy;
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(discover).dy, closeTo(top, 1));
    },
  );

  testWidgets('Sources shows IzzyOnDroid and LSPosed setup cards with grants', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = _Backend();
    final getter = _Getter(backend, _Catalog(_packages));
    final grants = SourcePermissionGrantStore(rpcClient: backend);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: getter,
        grants: grants,
        initialDestination: ShellDestination.sources,
      ),
    );
    await tester.pumpAndSettle();
    // Compact overview: one row per provider.
    final izzyRow = find.byKey(AppKeys.providerSetupRow('izzyondroid'));
    final lspRow = find.byKey(AppKeys.providerSetupRow('lsposed'));
    expect(izzyRow, findsOneWidget);
    expect(lspRow, findsOneWidget);
    expect(
      find.descendant(of: izzyRow, matching: find.text('IzzyOnDroid')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: lspRow, matching: find.text('LSPosed')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: izzyRow,
        matching: find.text('2 permissions pending'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(AppKeys.providerSetupCard('izzyondroid')), findsNothing);

    // Drill down into the IzzyOnDroid detail page.
    await tester.tap(izzyRow);
    await tester.pumpAndSettle();
    final izzy = find.byKey(AppKeys.providerSetupCard('izzyondroid'));
    expect(find.byKey(AppKeys.providerDetailRoute), findsOneWidget);
    expect(izzy, findsOneWidget);
    expect(
      find.descendant(of: izzy, matching: find.text('Check for updates')),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.providerSetupPermissions('izzyondroid')),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(lspRow);
    await tester.pumpAndSettle();
    final lsp = find.byKey(AppKeys.providerSetupCard('lsposed'));
    expect(lsp, findsOneWidget);
    expect(
      find.descendant(of: lsp, matching: find.text('Permissions granted')),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.providerSetupConfigure('lsposed')),
      findsOneWidget,
    );
  });

  test('parseRepositoryCatalog reads bridge payload', () {
    final catalog = parseRepositoryCatalog(<String, Object?>{
      'repositories': <Object?>[
        <String, Object?>{
          'id': 'upgradeall-official',
          'synced': true,
          'package_count': 1,
        },
      ],
      'packages': <Object?>[
        <String, Object?>{
          'repository_id': 'upgradeall-official',
          'package_id': _termux,
          'display_name': 'Termux',
          'type': 'android:app',
        },
      ],
    });
    expect(catalog.repositories.single.packageCount, 1);
    expect(catalog.packages.single.displayName, 'Termux');
  });

  test('official preset writes sync-git-branch = lua-packages-v1', () async {
    final backend = _Backend();
    await OfficialRepositoryPreset(GetterConfigRpcClient(backend)).addAndSync();
    expect(
      OfficialLuaRepository.sectionBranch(
        backend.reposConf,
        'upgradeall-official',
      ),
      'lua-packages-v1',
    );

    final dir = _Backend(reposConfIsDirectory: true);
    await OfficialRepositoryPreset(GetterConfigRpcClient(dir)).addAndSync();
    expect(
      dir.members[OfficialLuaRepository.reposConfMemberPath],
      contains('sync-git-branch = lua-packages-v1'),
    );
    expect(
      dir.members[OfficialLuaRepository.reposConfMemberPath],
      contains('packages-subdir = packages'),
    );
  });

  test('official preset writes packages-subdir = packages', () async {
    final backend = _Backend();
    await OfficialRepositoryPreset(GetterConfigRpcClient(backend)).addAndSync();
    expect(
      OfficialLuaRepository.sectionPackagesSubdir(
        backend.reposConf,
        'upgradeall-official',
      ),
      'packages',
    );
    expect(
      backend.reposConf,
      contains(
        'sync-git-branch = lua-packages-v1\n'
        'packages-subdir = packages\n',
      ),
    );
  });

  test('official preset adds packages-subdir to a pre-existing section', () async {
    // Configured with the branch (#572) but before packages-subdir existed.
    final backend = _Backend(
      reposConf:
          '[rules]\nsync-type = git\n'
          'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules.git\n'
          'sync-git-branch = lua-packages-v1\n'
          '\n[other]\nsync-type = git\n',
    );
    final result = await OfficialRepositoryPreset(
      GetterConfigRpcClient(backend),
    ).addAndSync();
    expect(result.alias, 'rules');
    expect(
      backend.reposConf,
      '[rules]\nsync-type = git\n'
      'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules.git\n'
      'sync-git-branch = lua-packages-v1\n'
      'packages-subdir = packages\n'
      '\n[other]\nsync-type = git\n',
    );
    final methods = backend.methods();
    expect(
      methods.indexOf('file.write') < methods.indexOf('repo.sync'),
      isTrue,
    );

    // Neither default present: both are added.
    const bare =
        '[rules]\nsync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules\n';
    expect(
      OfficialLuaRepository.ensureSectionDefaults(bare, 'rules'),
      '[rules]\nsync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules\n'
      'sync-git-branch = lua-packages-v1\n'
      'packages-subdir = packages\n',
    );

    // A section that sets its own packages-subdir is left alone.
    const custom =
        '[rules]\nsync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules\n'
        'sync-git-branch = lua-packages-v1\n'
        'packages-subdir = vendor/packages\n';
    expect(
      OfficialLuaRepository.ensureSectionDefaults(custom, 'rules'),
      custom,
    );
    expect(
      OfficialLuaRepository.sectionPackagesSubdir(custom, 'rules'),
      'vendor/packages',
    );
    final customBackend = _Backend(reposConf: custom);
    await OfficialRepositoryPreset(
      GetterConfigRpcClient(customBackend),
    ).addAndSync();
    expect(customBackend.reposConf, custom);
    expect(customBackend.methods(), isNot(contains('file.write')));
  });

  test('parseRepoPackages reads optional packages_subdir', () {
    final catalog = parseRepoPackages(<String, Object?>{
      'repos': <Object?>[
        <String, Object?>{
          'repo': 'upgradeall-official',
          'synced': true,
          'package_count': 344,
          'sync_git_branch': 'lua-packages-v1',
          'checked_out_branch': 'lua-packages-v1',
          'packages_subdir': 'packages',
        },
        <String, Object?>{'repo': 'plain', 'synced': true, 'package_count': 0},
      ],
      'packages': <Object?>[],
      'invalid_packages': <Object?>[],
    });
    expect(catalog.repositories.first.packagesSubdir, 'packages');
    expect(
      catalog.repositories.first.copyWith(packageCount: 1).packagesSubdir,
      'packages',
    );
    expect(catalog.repositories.last.packagesSubdir, isNull);
  });

  test('official preset pins branch on a pre-existing section', () async {
    final backend = _Backend(
      reposConf:
          '[rules]\nsync-type = git\n'
          'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules.git\n'
          '\n[other]\nsync-type = git\n',
    );
    final result = await OfficialRepositoryPreset(
      GetterConfigRpcClient(backend),
    ).addAndSync();
    expect(result.alias, 'rules');
    expect(
      backend.reposConf,
      '[rules]\nsync-type = git\n'
      'sync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules.git\n'
      'sync-git-branch = lua-packages-v1\n'
      'packages-subdir = packages\n'
      '\n[other]\nsync-type = git\n',
    );
    final methods = backend.methods();
    expect(
      methods.indexOf('file.write') < methods.indexOf('repo.sync'),
      isTrue,
    );

    // A section that pins another branch is left alone.
    const custom =
        '[rules]\nsync-uri = https://github.com/DUpdateSystem/UpgradeAll-rules\n'
        'sync-git-branch = custom\n';
    expect(OfficialLuaRepository.ensureSectionBranch(custom, 'rules'), custom);
  });

  test('parseRepoPackages reads repos, packages and diagnostics', () {
    final catalog = parseRepoPackages(<String, Object?>{
      'repos': <Object?>[
        <String, Object?>{
          'repo': 'lua',
          'location': '/data/repo/lua',
          'synced': true,
          'package_count': 1,
          'sync_git_branch': 'lua-packages-v1',
          'checked_out_branch': 'master',
          'revision': 'abc',
        },
      ],
      'packages': <Object?>[
        <String, Object?>{
          'repo': 'lua',
          'id': _termux,
          'kind': 'android',
          'name': 'f-droid/app/com.termux',
          'display_name': 'Termux',
          'type': 'android:app',
          'platform_id': 'com.termux',
          'version_scripts': <String>['1.0.lua'],
        },
      ],
      'invalid_packages': <Object?>[
        <String, Object?>{
          'repo': 'lua',
          'id': null,
          'path': 'packages/android/coolapk/app.intra',
          'reason': "unsupported package kind 'packages'",
        },
      ],
    });
    final repo = catalog.repositories.single;
    expect(repo.id, 'lua');
    expect(repo.syncGitBranch, 'lua-packages-v1');
    expect(repo.checkedOutBranch, 'master');
    expect(repo.branchMismatch, isTrue);
    expect(catalog.packages.single.packageId, _termux);
    expect(catalog.packages.single.repositoryId, 'lua');
    expect(catalog.packages.single.category, 'fdroid');
    expect(catalog.invalidPackages.single.isPackagesTree, isTrue);
  });

  test('repo.packages source lists through JSON-RPC', () async {
    final backend = _Backend()
      ..repoPackages = <String, Object?>{
        'repos': <Object?>[
          <String, Object?>{'repo': 'lua', 'synced': true, 'package_count': 1},
        ],
        'packages': <Object?>[
          <String, Object?>{
            'repo': 'lua',
            'id': _newpipe,
            'display_name': 'NewPipe',
            'type': 'android:app',
          },
        ],
        'invalid_packages': <Object?>[],
      };
    final source = repositoryCatalogSourceFor(_RpcGetter(backend));
    expect(source, isA<RpcRepositoryCatalog>());
    final catalog = await source!.listRepositoryPackages();
    expect(backend.methods(), contains('repo.packages'));
    expect(catalog.packages.single.displayName, 'NewPipe');
  });

  testWidgets('Discover shows repo branch status and invalid diagnostics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = _Backend()
      ..repoPackages = <String, Object?>{
        'repos': <Object?>[
          <String, Object?>{
            'repo': 'upgradeall-official',
            'synced': true,
            'package_count': 1,
            'sync_git_branch': 'lua-packages-v1',
            'checked_out_branch': 'lua-packages-v1',
            'packages_subdir': 'packages',
          },
          <String, Object?>{
            'repo': 'other',
            'synced': false,
            'package_count': 0,
          },
        ],
        'packages': <Object?>[
          <String, Object?>{
            'repo': 'upgradeall-official',
            'id': _termux,
            'display_name': 'Termux',
            'type': 'android:app',
          },
        ],
        'invalid_packages': <Object?>[
          <String, Object?>{
            'repo': 'upgradeall-official',
            'path': 'android/app/broken',
            'reason': 'invalid metadata',
          },
        ],
      };
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: _RpcGetter(backend),
        initialDestination: ShellDestination.sources,
      ),
    );
    await _openDiscover(tester);
    expect(find.byKey(AppKeys.discoverRepoStatus), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.discoverRepoStatusRow('upgradeall-official')),
        matching: find.textContaining('branch lua-packages-v1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.discoverRepoStatusRow('upgradeall-official')),
        matching: find.textContaining('packages-subdir'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.discoverRepoStatusRow('other')),
        matching: find.textContaining('not synced'),
      ),
      findsOneWidget,
    );
    await _expandAllStores(tester);
    expect(
      find.byKey(AppKeys.discoverRow('upgradeall-official', _termux)),
      findsOneWidget,
    );
    expect(find.byKey(AppKeys.discoverInvalidPackages), findsOneWidget);
    expect(find.text('1 app could not be read'), findsOneWidget);
    await tester.tap(find.byKey(AppKeys.discoverInvalidPackages));
    await tester.pumpAndSettle();
    expect(find.textContaining('android/app/broken'), findsOneWidget);
  });
  testWidgets(
    'Discover shows cross-platform apps after syncing official source',
    (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final backend = _OfficialCrossPlatformBackend();
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: _RpcGetter(backend),
          initialDestination: ShellDestination.sources,
        ),
      );
      await _openDiscover(tester);
      for (final id in backend.metadata.keys) {
        expect(
          find.byKey(AppKeys.discoverRow('upgradeall-official', id)),
          findsNothing,
        );
      }
      await tester.tap(find.byKey(AppKeys.discoverOfficialAdd));
      await tester.pumpAndSettle();
      expect(backend.methods(), contains('repo.sync'));
      await _expandAllStores(tester);
      const labels = <String, String>{
        'generic/github/Niko1221/Strata': 'GitHub',
        'generic/github/earendil-works/pi': 'GitHub',
        'generic/nodejs': 'Node.js',
      };
      for (final entry in backend.metadata.entries) {
        final row = find.byKey(
          AppKeys.discoverRow('upgradeall-official', entry.key),
        );
        expect(row, findsOneWidget);
        expect(
          find.descendant(
            of: row,
            matching: find.text(entry.value['display_name'] as String),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: row,
            matching: find.text('${labels[entry.key]} · ${entry.key}'),
          ),
          findsOneWidget,
        );
        expect(
          find.byKey(AppKeys.discoverRow('curated', entry.key)),
          findsNothing,
        );
      }
      expect(find.textContaining('curated'), findsNothing);
      expect(find.text('精选'), findsNothing);
      expect(kDiscoverCategoryOrder, isNot(contains('curated')));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.linux),
  );
}
