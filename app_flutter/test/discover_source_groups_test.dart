import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/reorderable_section.dart';
import 'package:upgradeall/shared/source_platform.dart';

const _fdroid = 'android/f-droid/app/com.termux';
const _play = 'android/google-play/app/com.example.play';
const _coolapk = 'android/coolapk/mark.via';
const _github = 'android/github/TeamNewPipe/NewPipe';

const _packages = <RepositoryPackageEntry>[
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _fdroid,
    displayName: 'Termux',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: _play,
    displayName: 'Play App',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: _coolapk,
    displayName: 'Via',
  ),
  RepositoryPackageEntry(
    repositoryId: 'upgradeall-official',
    packageId: _github,
    displayName: 'NewPipe',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'android/f-droid/app/org.local.fdroid',
    displayName: 'Local F-Droid App',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'android/google-play/app/com.example.other',
    displayName: 'Termux Companion',
  ),
];

class _Getter extends FakeGetterAdapter
    implements GetterRpcClient, RepositoryCatalogSource {
  _Getter({
    this.githubPat = false,
    this.gitlabPat = false,
    this.managers = const <String>[],
  });

  bool githubPat;
  bool gitlabPat;
  final List<String> managers;

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
  );

  @override
  Future<RepositoryCatalog> listRepositoryPackages() async =>
      const RepositoryCatalog(
        repositories: <RepositoryCatalogRepository>[],
        packages: _packages,
      );

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'provider.setup.status':
        final pid = params['provider_id'];
        final present = pid == 'github' ? githubPat : gitlabPat;
        return <String, Object?>{
          'provider_id': pid,
          'state': 'ready',
          'capabilities': const <Object?>[],
          'secret_refs': <Object?>[
            <String, Object?>{
              'secret_ref': pid == 'gitlab'
                  ? 'gitlab.private_token'
                  : 'github.pat',
              'present': present,
            },
          ],
        };
      case 'provider.discover.starred':
        return <String, Object?>{
          'provider_id': params['provider_id'],
          'status': 'ok',
          'page': 1,
          'per_page': 30,
          'has_more': false,
          'items': const <Object?>[],
        };
      case 'provider.discover.inspect_token':
        return <String, Object?>{
          'provider_id': params['provider_id'],
          'status': 'ok',
          'account_label': 'xz-dev',
          'scopes': const <String>[],
        };
      case 'provider.setup.delete_secret':
        if (params['provider_id'] == 'github') githubPat = false;
        if (params['provider_id'] == 'gitlab') gitlabPat = false;
        return <String, Object?>{'deleted': true};
      case 'syspkg.managers':
        return <String, Object?>{
          'managers': <Object?>[
            for (final m in managers)
              <String, Object?>{'provider_id': m, 'available': true},
          ],
        };
      case 'syspkg.installed':
        return <String, Object?>{
          'packages': <Object?>[
            <String, Object?>{
              'manager': params['manager'],
              'name': 'flatpak-demo',
              'version': '1.0',
            },
          ],
        };
      default:
        return <String, Object?>{};
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Getter getter, {
  AppSettings? settings,
}) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: getter,
      settings: settings,
      initialDestination: ShellDestination.sources,
    ),
  );
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(
    find.byKey(AppKeys.sourcesOpenDiscover),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.byKey(AppKeys.sourcesOpenDiscover));
  await tester.pumpAndSettle();
}

Finder _row(String packageId) => find.byKey(
  AppKeys.discoverRow(
    packageId == _play || packageId == _coolapk
        ? 'local'
        : 'upgradeall-official',
    packageId,
  ),
);

bool _expanded(WidgetTester tester, Finder row) => find
    .descendant(of: row, matching: find.byIcon(Icons.expand_less))
    .evaluate()
    .isNotEmpty;

double _top(WidgetTester tester, Finder finder) => tester.getTopLeft(finder).dy;

List<String> _verticalOrder(WidgetTester tester, Map<String, Finder> rows) {
  final entries = rows.entries.toList()
    ..sort((a, b) => _top(tester, a.value).compareTo(_top(tester, b.value)));
  return <String>[for (final e in entries) e.key];
}

Future<void> _longPressDrag(
  WidgetTester tester,
  Finder from,
  Finder to, {
  double dy = 0,
  Offset? startOffset,
}) async {
  final start = startOffset ?? tester.getCenter(from);
  final end = tester.getCenter(to) + Offset(0, dy);
  final gesture = await tester.startGesture(start);
  await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
  for (var i = 1; i <= 10; i++) {
    await gesture.moveTo(Offset.lerp(start, end, i / 10)!);
    await tester.pump(const Duration(milliseconds: 50));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const appearance = MethodChannel('net.xzos.upgradeall/appearance');
  late Map<String, Object?> stored;

  setUp(() {
    stored = <String, Object?>{};
    messenger.setMockMethodCallHandler(appearance, (call) async {
      if (call.method == 'read') return Map<String, Object?>.of(stored);
      if (call.method == 'save') {
        stored.addAll((call.arguments as Map).cast<String, Object?>());
      }
      return null;
    });
  });

  tearDown(() => messenger.setMockMethodCallHandler(appearance, null));

  test('applySavedOrder keeps saved order and appends new ids', () {
    expect(
      applySavedOrder(<String>['a', 'b', 'c', 'd'], <String>['c', 'a', 'zz']),
      <String>['c', 'a', 'b', 'd'],
    );
    expect(applySavedOrder(<String>['a', 'b'], null), <String>['a', 'b']);
  });

  testWidgets('app stores are collapsed until tapped', (tester) async {
    await _pump(tester, _Getter());
    expect(find.byKey(AppKeys.discoverStoreRow('official')), findsOneWidget);
    expect(find.byKey(AppKeys.discoverStoreRow('fdroid')), findsOneWidget);
    expect(find.byKey(AppKeys.discoverStoreRow('google_play')), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('card.discover_official')),
      findsNothing,
    );
    expect(_row(_fdroid), findsNothing);
    expect(_row(_play), findsNothing);

    await tester.tap(find.byKey(AppKeys.discoverStoreRow('official')));
    await tester.pumpAndSettle();
    expect(_row(_fdroid), findsOneWidget);
    expect(_row(_github), findsOneWidget);
    expect(_row(_play), findsNothing);
  });

  testWidgets('search expands stores with matches; clearing collapses them', (
    tester,
  ) async {
    await _pump(tester, _Getter());
    await tester.enterText(find.byKey(AppKeys.discoverSearch), 'termux');
    await tester.pumpAndSettle();
    expect(_row(_fdroid), findsOneWidget);
    expect(find.text('Termux Companion'), findsOneWidget);
    expect(_row(_play), findsNothing);
    expect(find.byKey(AppKeys.discoverStoreRow('coolapk')), findsNothing);

    await tester.enterText(find.byKey(AppKeys.discoverSearch), '');
    await tester.pumpAndSettle();
    expect(_row(_fdroid), findsNothing);
    expect(find.byKey(AppKeys.discoverStoreRow('google_play')), findsOneWidget);
  });

  testWidgets('no PAT: GitHub then GitLab, both expanded with PAT setup', (
    tester,
  ) async {
    await _pump(tester, _Getter());
    final github = find.byKey(AppKeys.discoverForgeRow('github'));
    final gitlab = find.byKey(AppKeys.discoverForgeRow('gitlab'));
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'github',
      'gitlab',
    ]);
    expect(_expanded(tester, github), isTrue);
    expect(_expanded(tester, gitlab), isTrue);
    expect(find.byKey(AppKeys.discoverBindPatFor('github')), findsOneWidget);
    expect(find.byKey(AppKeys.discoverBindPatFor('gitlab')), findsOneWidget);
  });

  testWidgets('both PATs: GitHub then GitLab, both expanded', (tester) async {
    await _pump(tester, _Getter(githubPat: true, gitlabPat: true));
    final github = find.byKey(AppKeys.discoverForgeRow('github'));
    final gitlab = find.byKey(AppKeys.discoverForgeRow('gitlab'));
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'github',
      'gitlab',
    ]);
    expect(_expanded(tester, github), isTrue);
    expect(_expanded(tester, gitlab), isTrue);
    expect(find.byKey(AppKeys.discoverRemovePatFor('github')), findsOneWidget);
    expect(find.byKey(AppKeys.discoverRemovePatFor('gitlab')), findsOneWidget);
  });

  testWidgets('only GitLab PAT: GitLab first and expanded, GitHub collapsed', (
    tester,
  ) async {
    await _pump(tester, _Getter(gitlabPat: true));
    final github = find.byKey(AppKeys.discoverForgeRow('github'));
    final gitlab = find.byKey(AppKeys.discoverForgeRow('gitlab'));
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'gitlab',
      'github',
    ]);
    expect(_expanded(tester, gitlab), isTrue);
    expect(_expanded(tester, github), isFalse);
    expect(find.byKey(AppKeys.discoverRemovePatFor('gitlab')), findsOneWidget);
  });

  testWidgets('only GitHub PAT: GitHub first and expanded, GitLab collapsed', (
    tester,
  ) async {
    await _pump(tester, _Getter(githubPat: true));
    final github = find.byKey(AppKeys.discoverForgeRow('github'));
    final gitlab = find.byKey(AppKeys.discoverForgeRow('gitlab'));
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'github',
      'gitlab',
    ]);
    expect(_expanded(tester, github), isTrue);
    expect(_expanded(tester, gitlab), isFalse);
  });

  testWidgets('detected system package manager shows as a store row', (
    tester,
  ) async {
    debugHostPlatformResolver = () => 'linux';
    addTearDown(() => debugHostPlatformResolver = null);
    await _pump(tester, _Getter(managers: <String>['flatpak']));
    final row = find.byKey(AppKeys.discoverStoreRow('flatpak'));
    expect(row, findsOneWidget);
    expect(find.text('flatpak-demo'), findsNothing);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('flatpak-demo'), findsOneWidget);
  });

  testWidgets('long-press drag reorders app stores and persists the order', (
    tester,
  ) async {
    final settings = AppSettings();
    await settings.restore();
    await _pump(tester, _Getter(), settings: settings);
    final stores = <String, Finder>{
      for (final id in <String>['official', 'fdroid', 'google_play', 'coolapk'])
        id: find.byKey(AppKeys.discoverStoreRow(id)),
    };
    final before = _verticalOrder(tester, stores);
    expect(before.first, 'official');
    await _longPressDrag(
      tester,
      find.text('F-Droid'),
      find.byKey(AppKeys.discoverStoreRow('coolapk')),
      dy: 20,
    );
    final after = _verticalOrder(tester, stores);
    expect(after, isNot(before));
    expect(settings.discoverOrder('appStores'), after);
    expect((stored['discoverOrder.appStores'] as String).split(','), after);

    // Next launch restores the saved order.
    final relaunched = AppSettings();
    await relaunched.restore();
    expect(relaunched.discoverOrder('appStores'), after);
    await _pump(tester, _Getter(), settings: relaunched);
    expect(_verticalOrder(tester, stores), after);
  });

  testWidgets('manual code hosting order wins over the PAT default', (
    tester,
  ) async {
    final settings = AppSettings();
    await settings.restore();
    await _pump(tester, _Getter(gitlabPat: true), settings: settings);
    final github = find.byKey(AppKeys.discoverForgeRow('github'));
    final gitlab = find.byKey(AppKeys.discoverForgeRow('gitlab'));
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'gitlab',
      'github',
    ]);
    await _longPressDrag(
      tester,
      find.text('GitHub'),
      find.text('GitLab'),
      dy: -30,
    );
    expect(_verticalOrder(tester, {'github': github, 'gitlab': gitlab}), [
      'github',
      'gitlab',
    ]);
    expect(settings.discoverOrder('codeHosting'), <String>['github', 'gitlab']);
    // Expansion still follows the PAT rule.
    expect(_expanded(tester, gitlab), isTrue);
    expect(_expanded(tester, github), isFalse);
  });

  testWidgets('All view reorders groups; items share the category order', (
    tester,
  ) async {
    final settings = AppSettings();
    await settings.restore();
    await _pump(tester, _Getter(), settings: settings);
    final storesHeader = find.byKey(AppKeys.discoverGroupHeader('appStores'));
    final forgeHeader = find.byKey(AppKeys.discoverGroupHeader('codeHosting'));
    expect(_top(tester, storesHeader), lessThan(_top(tester, forgeHeader)));

    // Reorder stores inside the All view.
    await _longPressDrag(
      tester,
      find.text('F-Droid'),
      find.byKey(AppKeys.discoverStoreRow('coolapk')),
      dy: 20,
    );
    final savedStores = settings.discoverOrder('appStores');
    expect(savedStores, isNotNull);

    // Drag the code hosting group header above the app stores group.
    await _longPressDrag(
      tester,
      forgeHeader,
      storesHeader,
      dy: -10,
      startOffset: tester.getTopLeft(forgeHeader) + const Offset(30, 30),
    );
    expect(settings.discoverOrder('groups'), <String>[
      'codeHosting',
      'appStores',
    ]);
    expect(_top(tester, forgeHeader), lessThan(_top(tester, storesHeader)));

    // The app stores tab shows the same store order.
    await tester.tap(find.byKey(AppKeys.discoverGroupAppStores));
    await tester.pumpAndSettle();
    final stores = <String, Finder>{
      for (final id in savedStores!)
        id: find.byKey(AppKeys.discoverStoreRow(id)),
    };
    expect(_verticalOrder(tester, stores), savedStores);
  });

  testWidgets('Library links to the system package manager page', (
    tester,
  ) async {
    await tester.pumpWidget(UpgradeAllApp(getter: _Getter()));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.librarySystemPackages), findsOneWidget);
    await tester.tap(find.byKey(AppKeys.librarySystemPackages));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.librarySystemPackages), findsNothing);
  });
}
