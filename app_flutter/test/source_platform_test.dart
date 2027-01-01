import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/platform_packages_rpc.dart';
import 'package:upgradeall/data/provider_setup_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
import 'package:upgradeall/features/sources/sources_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/source_platform.dart';

const _sources = <String, List<String>>{
  'github': <String>['android', 'linux', 'windows', 'macos', 'freebsd'],
  'freebsd_pkg': <String>['freebsd'],
  'fdroid': <String>['android'],
  'custom_linux': <String>['linux'],
  'custom_windows': <String>['windows'],
  'custom_macos': <String>['macos'],
  'custom_desktop': <String>['linux', 'macos'],
};

const _specific = <String, String>{
  'android': 'fdroid',
  'linux': 'custom_linux',
  'windows': 'custom_windows',
  'macos': 'custom_macos',
  'freebsd': 'freebsd_pkg',
};

const _packages = <RepositoryPackageEntry>[
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'generic/cross',
    displayName: 'Cross-platform app',
    platforms: <String>['android', 'linux', 'windows', 'macos', 'freebsd'],
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'android/f-droid/app/org.example',
    displayName: 'Android app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'custom_linux/example',
    displayName: 'Linux app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'custom_windows/example',
    displayName: 'Windows app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'custom_macos/example',
    displayName: 'macOS app',
  ),
  RepositoryPackageEntry(
    repositoryId: 'local',
    packageId: 'freebsd_pkg/example',
    displayName: 'FreeBSD app',
  ),
];

class _Adapter extends FakeGetterAdapter
    implements GetterRpcClient, RepositoryCatalogSource {
  _Adapter({this.includeMetadata = true});

  final bool includeMetadata;

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[
      RepositorySummary(id: 'local', priority: 10),
    ],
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
      case 'provider.setup.list':
        return <String, Object?>{
          'providers': <Object?>[
            for (final entry in _sources.entries)
              <String, Object?>{
                'provider_id': entry.key,
                'display_name': 'Source ${entry.key}',
                'modes': const <Object?>[],
                if (includeMetadata) 'platforms': entry.value,
              },
          ],
        };
      case 'provider.setup.status':
        return <String, Object?>{
          'provider_id': params['provider_id'],
          'state': 'ready',
          'capabilities': const <Object?>[],
          'secret_refs': const <Object?>[],
        };
      default:
        return <String, Object?>{};
    }
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  String platform, {
  _Adapter? adapter,
}) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  debugHostPlatformResolver = () => platform;
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: adapter ?? _Adapter(),
      initialDestination: ShellDestination.sources,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openDiscover(WidgetTester tester) =>
    _tap(tester, find.byKey(AppKeys.sourcesOpenDiscover));

const _names = <String, String>{
  'android': 'Android app',
  'linux': 'Linux app',
  'windows': 'Windows app',
  'macos': 'macOS app',
  'freebsd': 'FreeBSD app',
};

Future<void> _expectDiscover(WidgetTester tester, String selected) async {
  // Stores are collapsed by default; open each visible store row to see apps.
  for (final id in <String>{'generic', ..._specific.values}) {
    final row = find.byKey(AppKeys.discoverStoreRow(id));
    if (row.evaluate().isEmpty) continue;
    final tile = find
        .descendant(of: row, matching: find.byType(ListTile))
        .first;
    final expanded = find.descendant(
      of: row,
      matching: find.byIcon(Icons.expand_less),
    );
    if (expanded.evaluate().isEmpty) {
      await _tap(tester, tile);
    }
  }
  expect(find.text('Cross-platform app'), findsOneWidget);
  for (final entry in _names.entries) {
    final visible = selected == 'all' || selected == entry.key;
    expect(
      find.text(entry.value),
      visible ? findsOneWidget : findsNothing,
      reason: '$selected: ${entry.value}',
    );
    expect(
      find.byKey(AppKeys.discoverStoreRow(_specific[entry.key]!)),
      visible ? findsOneWidget : findsNothing,
      reason: '$selected: source ${entry.key}',
    );
  }
}

SetupDescriptor _descriptor(String id, [List<String>? platforms]) =>
    SetupDescriptor.fromJson(<String, Object?>{
      'provider_id': id,
      'display_name': id,
      'modes': const <Object?>[],
      'platforms': ?platforms,
    });

void main() {
  tearDown(() {
    debugHostPlatformResolver = null;
    debugDefaultTargetPlatformOverride = null;
  });

  test('descriptor platform metadata survives JSON round trip', () {
    final d = _descriptor('custom', <String>['linux', 'macos']);
    expect(d.platforms, <String>['linux', 'macos']);
    expect(SetupDescriptor.fromJson(d.toJson()).platforms, d.platforms);
    expect(sourcePlatformsOf(_descriptor('fdroid')), <String>['android']);
    expect(sourcePlatformsOf(_descriptor('github')), kSourcePlatforms);
  });

  test('known cross-platform and platform-specific sources', () {
    for (final id in <String>[
      'github',
      'gitlab',
      'codeberg',
      'gitea',
      'forgejo',
      'gitea:company',
      'gitee',
      'sourceforge',
      'bitbucket',
      'azure_devops',
      'savannah',
      'launchpad',
      'ourproject',
      'telegram',
      'git',
    ]) {
      expect(fallbackSourcePlatforms(id), kSourcePlatforms, reason: id);
    }
    const expected = <String, String>{
      'google_play': 'android',
      'fdroid': 'android',
      'izzyondroid': 'android',
      'coolapk': 'android',
      'magisk': 'android',
      'lsposed': 'android',
      'kernelsu': 'android',
      'flathub': 'linux',
      'appimagehub': 'linux',
      'snap': 'linux',
      'aur': 'linux',
      'winget': 'windows',
      'scoop': 'windows',
      'chocolatey': 'windows',
      'microsoft_store': 'windows',
      'mac_app_store': 'macos',
    };
    expected.forEach((id, platform) {
      expect(fallbackSourcePlatforms(id), <String>[platform], reason: id);
    });
  });

  test(
    'fallback platforms match Windows and macOS platform package sources',
    () {
      for (final provider in PlatformPackageProvider.values) {
        expect(
          fallbackSourcePlatforms(provider.wire),
          unorderedEquals(provider.platforms),
          reason: provider.wire,
        );
      }
      expect(fallbackSourcePlatforms('homebrew'), <String>['linux', 'macos']);
      expect(fallbackSourcePlatforms('brew'), <String>['linux', 'macos']);
      expect(fallbackSourcePlatforms('windows_apps'), <String>['windows']);
      expect(fallbackSourcePlatforms('msys2'), <String>['windows']);
      expect(fallbackSourcePlatforms('macos_apps'), <String>['macos']);
    },
  );

  test('host platform detection follows Flutter target platform', () {
    const targets = <TargetPlatform, String>{
      TargetPlatform.android: 'android',
      TargetPlatform.linux: 'linux',
      TargetPlatform.windows: 'windows',
      TargetPlatform.macOS: 'macos',
    };
    targets.forEach((target, platform) {
      debugDefaultTargetPlatformOverride = target;
      expect(resolveHostPlatform(), platform);
    });
    debugDefaultTargetPlatformOverride = null;
    debugHostPlatformResolver = () => 'linux';
    expect(resolveHostPlatform(), 'linux');
  });

  test('discovered packages respect metadata, type and source platforms', () {
    expect(catalogPlatforms(_packages[1]), <String>['android']);
    expect(catalogPlatforms(_packages[2], _sources), <String>['linux']);
    expect(
      catalogPlatforms(
        const RepositoryPackageEntry(
          repositoryId: 'local',
          packageId: 'generic/desktop',
          displayName: 'Desktop',
          platforms: <String>['pc'],
        ),
      ),
      <String>['macos', 'windows', 'linux'],
    );
    expect(
      catalogPlatforms(
        const RepositoryPackageEntry(
          repositoryId: 'local',
          packageId: 'generic/mobile',
          displayName: 'Mobile',
          type: 'android:app',
        ),
      ),
      <String>['android'],
    );
    expect(
      catalogPlatforms(
        const RepositoryPackageEntry(
          repositoryId: 'local',
          packageId: 'fdroid/example',
          displayName: 'Restricted',
          platforms: <String>['android', 'linux'],
        ),
      ),
      <String>['android'],
    );
    expect(sourceSupportsPlatform(<String>['android'], 'all'), isTrue);
    expect(sourceSupportsPlatform(<String>['android'], 'windows'), isFalse);
  });

  for (final platform in kSourcePlatforms) {
    testWidgets(
      'Sources on $platform expand matching sources and collapse others',
      (tester) async {
        await _pumpApp(tester, platform);
        final current = find.byKey(
          ValueKey<String>('sources.platform.current.$platform'),
        );
        expect(current, findsOneWidget);
        expect(tester.widget<ExpansionTile>(current).initiallyExpanded, isTrue);
        expect(find.byKey(AppKeys.providerSetupRow('github')), findsOneWidget);
        expect(
          find.byKey(AppKeys.providerSetupRow(_specific[platform]!)),
          findsOneWidget,
        );

        final githubTags = find.descendant(
          of: find.byKey(AppKeys.providerSetupRow('github')),
          matching: find.byType(SourcePlatformTags),
        );
        for (final label in <String>['Android', 'macOS', 'Windows', 'Linux']) {
          expect(
            find.descendant(of: githubTags, matching: find.text(label)),
            findsOneWidget,
          );
        }

        for (final entry in _specific.entries) {
          if (entry.key == platform) continue;
          final section = find.byKey(
            ValueKey<String>('sources.platform.other.${entry.key}'),
          );
          final row = find.byKey(AppKeys.providerSetupRow(entry.value));
          expect(section, findsOneWidget);
          expect(
            tester.widget<ExpansionTile>(section).initiallyExpanded,
            isFalse,
          );
          expect(row, findsNothing, reason: '$platform hides ${entry.value}');
          await _tap(
            tester,
            find.descendant(of: section, matching: find.byType(ListTile)).first,
          );
          expect(row, findsOneWidget);
        }
      },
    );

    testWidgets(
      'Discover on $platform filters by default and switches from app bar',
      (tester) async {
        await _pumpApp(tester, platform);
        await _openDiscover(tester);

        final button = find.byKey(
          const ValueKey<String>('discover.platform_filter'),
        );
        expect(button, findsOneWidget);
        expect(
          find.descendant(of: find.byType(AppBar), matching: button),
          findsOneWidget,
        );
        expect(
          find.descendant(of: button, matching: find.byIcon(Icons.filter_list)),
          findsOneWidget,
        );
        expect(find.byKey(AppKeys.openSources), findsOneWidget);
        final width =
            tester.view.physicalSize.width / tester.view.devicePixelRatio;
        expect(tester.getCenter(button).dx, greaterThan(width * 0.7));
        await _expectDiscover(tester, platform);

        for (final selected in <String>['all', ..._specific.keys]) {
          await _tap(tester, button);
          final option = find.byKey(
            ValueKey<String>('discover.platform.$selected'),
          );
          expect(option, findsOneWidget);
          expect(
            find.byKey(const ValueKey<String>('discover.platform.all')),
            findsOneWidget,
          );
          await _tap(tester, option);
          await _expectDiscover(tester, selected);
        }

        await _tap(tester, button);
        await _tap(
          tester,
          find.byKey(ValueKey<String>('discover.platform.$platform')),
        );
        await tester.enterText(find.byKey(AppKeys.discoverSearch), 'app');
        await tester.pumpAndSettle();
        expect(find.text('Cross-platform app'), findsOneWidget);
        for (final entry in _names.entries) {
          expect(
            find.text(entry.value),
            entry.key == platform ? findsOneWidget : findsNothing,
          );
        }
      },
    );
  }

  testWidgets('Sources and Discover accept injected platform resolvers', (
    tester,
  ) async {
    final adapter = _Adapter(includeMetadata: false);
    await _pumpApp(tester, 'android', adapter: adapter);
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SourcesPage(platformResolver: () => 'windows'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('sources.platform.current.windows')),
      findsOneWidget,
    );
    expect(find.byKey(AppKeys.providerSetupRow('fdroid')), findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => DiscoverPage(
          platformResolver: () => 'linux',
          initialCategory: 'fdroid',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Android app'), findsNothing);
    await _tap(tester, find.byKey(AppKeys.discoverStoreRow('generic')));
    expect(find.text('Cross-platform app'), findsOneWidget);
  });
}
