import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/user_facing_error.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _EmptyUpdatesGetter extends FakeGetterAdapter {
  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'Getter initialized',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
    diagnostics: <GetterDiagnostic>[
      GetterDiagnostic(
        code: 'startup.migration',
        message: 'Main storage schema migrations were applied',
      ),
      GetterDiagnostic(
        code: 'startup.cache',
        message: 'Cache storage schema migrations were applied',
      ),
      GetterDiagnostic(
        code: 'startup.state',
        message: 'Migrated user state from main.db to Portage-style text state',
      ),
    ],
  );
}

class _SyncBackend implements GetterRpcClient {
  _SyncBackend();
  String reposConf = '';
  int _hash = 0;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'config.classify':
        return <String, Object?>{
          'files': <Object?>[
            <String, Object?>{
              'path': 'etc/portage/repos.conf',
              'kind': 'repos.conf',
              'mode': 'simple',
              'exists': true,
              'is_directory': false,
            },
          ],
        };
      case 'file.read':
        return <String, Object?>{
          'path': params['path'],
          'kind': 'repos.conf',
          'mode': 'simple',
          'bytes': reposConf,
          'base_hash': 'h$_hash',
          'exists': reposConf.isNotEmpty,
        };
      case 'file.write':
        reposConf = params['bytes'] as String;
        _hash++;
        return <String, Object?>{
          'path': params['path'],
          'kind': 'repos.conf',
          'mode': 'simple',
          'bytes': reposConf,
          'base_hash': 'h$_hash',
        };
      case 'repo.packages':
        return <String, Object?>{
          'repos': <Object?>[
            <String, Object?>{
              'repo': 'upgradeall-official',
              'synced': false,
              'package_count': 0,
            },
          ],
          'packages': <Object?>[],
          'invalid_packages': <Object?>[],
        };
      case 'repo.sync':
        final repos = (params['repos'] as List?)?.cast<String>() ?? <String>[];
        return <String, Object?>{
          'repo_results': <Object?>[
            for (final repo in repos)
              <String, Object?>{
                'repo': repo,
                'status': 'failed',
                'code': 'repo.sync.git_failed',
                'error': 'failed to spawn git: Permission denied (os error 13)',
              },
          ],
          'changed_repos': <String>[],
          'sync_hooks': <String, Object?>{'executed': false},
        };
      case 'permissions.list':
        return <String, Object?>{
          'permissions': <Object?>[],
          'pending': <String>[],
        };
      case 'world.list':
        return <String, Object?>{
          'entries': <Object?>[],
          'selected_sets': <String>[],
        };
    }
    throw GetterRpcException(code: -32601, message: 'unknown: $method');
  }
}

class _DiscoverGetter extends FakeGetterAdapter
    implements GetterRpcClient, RepositoryCatalogSource {
  _DiscoverGetter(this.backend);

  final _SyncBackend backend;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => backend.jsonRpc(method, params);

  @override
  Future<RepositoryCatalog> listRepositoryPackages() async =>
      const RepositoryCatalog(
        repositories: <RepositoryCatalogRepository>[
          RepositoryCatalogRepository(
            id: 'upgradeall-official',
            synced: false,
            packageCount: 0,
          ),
        ],
        packages: <RepositoryPackageEntry>[],
      );

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
  );
}

class _UnsyncedAutogenGetter extends FakeGetterAdapter {
  @override
  Future<InstalledAutogenPreview> previewInstalledAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    throw const GetterBridgeException(
      GetterError(
        code: 'repository.error',
        message: 'Getter repository operation failed',
        detail:
            'failed to read packages directory /data/user/0/net.xzos.upgradeall.debug/files/getter/repo/upgradeall-official/packages: No such file or directory (os error 2)',
      ),
    );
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
  testWidgets(
    'Updates empty state does not overlap the Add package FAB on a phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 716);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(UpgradeAllApp(getter: _EmptyUpdatesGetter()));
      await tester.pumpAndSettle();

      expect(
        find.byKey(AppKeys.updatesEmpty, skipOffstage: false),
        findsOneWidget,
      );
      final importButton = find.byKey(
        AppKeys.updatesEmptyImport,
        skipOffstage: false,
      );
      final fab = find.byKey(AppKeys.openAddPackage);
      expect(importButton, findsOneWidget);
      expect(fab, findsOneWidget);
      expect(
        find.text('Import from UpgradeAll 0.x', skipOffstage: false),
        findsOneWidget,
      );

      // Ahem text is taller than device fonts, so the button can start below
      // the fold. Scroll it into view, then require it to clear the FAB.
      await tester.scrollUntilVisible(
        importButton,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();

      final importRect = tester.getRect(importButton);
      final fabRect = tester.getRect(fab);
      expect(
        importRect.overlaps(fabRect),
        isFalse,
        reason: 'Import $importRect overlaps Add package $fabRect',
      );
      expect(
        importRect.bottom,
        lessThanOrEqualTo(fabRect.top),
        reason: 'Import $importRect is not above Add package $fabRect',
      );
      expect(importRect.top, greaterThanOrEqualTo(0));
    },
  );

  testWidgets('Discover shows an explicit error when repository sync fails', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final getter = _DiscoverGetter(_SyncBackend());
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: getter,
        initialDestination: ShellDestination.sources,
      ),
    );
    await _openDiscover(tester);
    await tester.tap(find.byKey(AppKeys.discoverOfficialAdd));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.discoverSyncError), findsOneWidget);
    expect(find.textContaining('Could not sync'), findsWidgets);
    expect(find.textContaining('repo.sync.git_failed'), findsNothing);
    expect(find.textContaining('failed to spawn git'), findsNothing);
  });

  testWidgets(
    'Installed autogen explains an unsynced repository without os error 2',
    (tester) async {
      await tester.pumpWidget(UpgradeAllApp(getter: _UnsyncedAutogenGetter()));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openAddPackage));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Scan installed apps'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.previewInstalledAutogen));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.installedAutogenError), findsOneWidget);
      expect(find.textContaining('repository.error'), findsNothing);
      expect(find.textContaining('os error 2'), findsNothing);
      expect(
        find.textContaining('upgradeall-official has not been synced yet'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Add package Continue prefills GitHub owner and repository', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const UpgradeAllApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openAddPackage));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppKeys.addPackageInput),
      'https://github.com/DUpdateSystem/UpgradeAll',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.addPackageDetected), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenRoute), findsOneWidget);
    final owner = tester.widget<TextField>(
      find.byKey(AppKeys.githubAutogenOwnerField),
    );
    final repo = tester.widget<TextField>(
      find.byKey(AppKeys.githubAutogenRepoField),
    );
    expect(owner.controller?.text, 'DUpdateSystem');
    expect(repo.controller?.text, 'UpgradeAll');
  });

  testWidgets('user-facing errors drop internal prefixes', (tester) async {
    late AppLocalizations l10n;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            l10n = AppLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    final text = describeGetterError(
      const GetterError(
        code: 'autogen.error',
        message: 'Getter autogen operation failed',
        detail: 'provider cache operation failed: boom',
      ),
      l10n,
    );
    expect(text, isNot(contains('autogen.error')));
    expect(text, contains('provider cache operation failed: boom'));
  });
}
