import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' as fw;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/provider_setup_rpc.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/data/system_packages_rpc.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
import 'package:upgradeall/features/sources/system_packages_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/package_platform.dart';
import 'package:upgradeall/shared/source_platform.dart';

class _Rpc implements GetterRpcClient {
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  bool upgraded = false;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'syspkg.managers':
        return <String, Object?>{
          'managers': <Object?>[
            for (final m in SystemPackageManager.values)
              <String, Object?>{
                'manager': m.id,
                'provider_id': m.id,
                'platforms': m.platforms,
                'available': m == SystemPackageManager.freebsdPorts,
                'db_paths': m == SystemPackageManager.freebsdPorts
                    ? <String>['/usr/ports']
                    : <String>[],
              },
          ],
        };
      case 'syspkg.installed':
        return <String, Object?>{
          'packages': <Object?>[
            if (params['manager'] == 'freebsd_ports')
              <String, Object?>{
                'manager': 'freebsd_ports',
                'name': 'vim',
                'version': '9.0',
                'candidate_version': '9.1',
                'origin': 'editors/vim',
                'install_scope': 'system',
                'update_available': !upgraded,
              },
          ],
        };
      case 'syspkg.plan_command':
        if (params['action'] == 'refresh') {
          return <String, Object?>{
            'command': <String, Object?>{
              'program': 'git',
              'args': <String>['-C', '/usr/ports', 'pull', '--ff-only'],
            },
          };
        }
        return <String, Object?>{
          'command': <String, Object?>{
            'program': 'make',
            'args': <String>[
              '-C',
              '/usr/ports/${params['package'] as String}',
              'install',
            ],
          },
        };
      case 'syspkg.refresh':
        return <String, Object?>{
          'ok': true,
          'escalated_with': 'none',
          'stdout': 'Already up to date.',
          'stderr': '',
        };
      case 'syspkg.search':
        return <String, Object?>{
          'packages': <Object?>[
            <String, Object?>{
              'manager': params['manager'],
              'name': 'vim',
              'version': '9.0',
              'origin': 'editors/vim',
              'install_scope': 'system',
              'update_available': false,
              'installed': true,
            },
            <String, Object?>{
              'manager': params['manager'],
              'name': 'ripgrep',
              'version': '14.1.1',
              'description': 'Fast line-oriented search tool',
              'origin': 'textproc/ripgrep',
              'install_scope': 'system',
              'update_available': false,
              'installed': false,
            },
          ],
        };
      case 'syspkg.upgrade':
        upgraded = true;
        return <String, Object?>{
          'ok': true,
          'escalated_with': 'doas',
          'stdout': '',
          'stderr': '',
        };
      case 'syspkg.install':
        return <String, Object?>{
          'ok': false,
          'escalated_with': 'none',
          'stdout': '',
          'stderr': 'package unavailable',
        };
    }
    throw StateError('Unexpected method $method');
  }
}

Widget _app(_Rpc rpc) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: SystemPackagesPage(client: SystemPackagesRpcClient(rpc)),
);

void main() {
  setUp(() {
    debugHostPlatformResolver = () => 'freebsd';
  });
  tearDown(() {
    debugHostPlatformResolver = null;
  });
  test('all direct-database managers declare their platforms and labels', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    for (final m in SystemPackageManager.values) {
      expect(SystemPackageManager.parse(m.id), m);
      expect(
        discoverCategoryLabel(m.id, l10n),
        systemPackageManagerLabel(m, l10n),
      );
      expect(kDiscoverCategoryOrder, contains(m.id));
    }
    expect(SystemPackageManager.values.length, 13);
    expect(SystemPackageManager.nix.platforms, <String>['linux', 'macos']);
    expect(SystemPackageManager.freebsdPkg.platforms, <String>['freebsd']);
    expect(SystemPackageManager.freebsdPorts.platforms, <String>['freebsd']);
    expect(platformTagLabel('freebsd', l10n), 'FreeBSD');

    final entry = RepositoryPackageEntry.fromJson(<String, Object?>{
      'repository_id': 'local',
      'package_id': 'freebsd/freebsd_pkg/curl',
      'display_name': 'curl',
      'platforms': <String>['freebsd'],
    });
    expect(entry.category, 'freebsd_pkg');
    expect(entry.matches('freebsd'), isTrue);
    expect(systemPackagePlatforms('linux/nix/vim', const <String>[]), <String>[
      'linux',
      'macos',
    ]);

    final descriptor = SetupDescriptor.fromJson(<String, Object?>{
      'provider_id': 'freebsd_pkg',
      'display_name': 'FreeBSD pkg',
      'modes': <Object?>[],
      'platforms': <String>['freebsd'],
    });
    expect(descriptor.platforms, <String>['freebsd']);
    expect(descriptor.toJson()['platforms'], <String>['freebsd']);
  });

  test('system package strings are translated in all 16 locales', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(files.length, 16);
    final en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, Object?>;
    final keys = en.keys.where(
      (k) => k.startsWith('syspkg') || k == 'platformFreeBsd',
    );
    for (final file in files) {
      final data = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      for (final key in keys) {
        expect(data[key], isA<String>(), reason: '${file.path}: $key');
        expect((data[key] as String).trim(), isNotEmpty);
      }
    }
  });

  testWidgets('FreeBSD port upgrade is confirmed and reports authorization', (
    tester,
  ) async {
    tester.view.physicalSize = const fw.Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final rpc = _Rpc();
    await tester.pumpWidget(_app(rpc));
    await tester.pumpAndSettle();
    expect(find.text('vim'), findsOneWidget);

    await tester.tap(find.byKey(const Key('syspkg_platform_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FreeBSD').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('syspkg_manager_apt')), findsNothing);
    expect(find.byKey(const Key('syspkg_manager_freebsd_pkg')), findsOneWidget);

    await tester.tap(
      find.byKey(const Key('syspkg_upgrade_freebsd_ports_system_vim')),
    );
    await tester.pumpAndSettle();
    expect(rpc.calls.where((c) => c.$1 == 'syspkg.upgrade'), isEmpty);
    await tester.tap(find.byKey(const Key('syspkg_confirm')));
    await tester.pumpAndSettle();

    final call = rpc.calls.singleWhere((c) => c.$1 == 'syspkg.upgrade');
    expect(call.$2, <String, Object?>{
      'manager': 'freebsd_ports',
      'package': 'editors/vim',
      'scope': 'system',
    });
    expect(find.textContaining('doas'), findsOneWidget);
    expect(
      find.byKey(const Key('syspkg_upgrade_freebsd_ports_system_vim')),
      findsNothing,
    );
  });

  testWidgets('AppMan install preserves user scope and shows failures', (
    tester,
  ) async {
    tester.view.physicalSize = const fw.Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugHostPlatformResolver = () => 'linux';
    final rpc = _Rpc();
    await tester.pumpWidget(_app(rpc));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('syspkg_manager_appman')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('syspkg_install')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('syspkg_install_name')),
      'firefox',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('syspkg_install_next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('syspkg_confirm')));
    await tester.pumpAndSettle();
    final call = rpc.calls.singleWhere((c) => c.$1 == 'syspkg.install');
    expect(call.$2, <String, Object?>{
      'manager': 'appman',
      'package': 'firefox',
      'scope': 'user',
    });
    expect(find.textContaining('package unavailable'), findsOneWidget);
  });

  testWidgets(
    'platform dropdown uses transparent focusColor, supports refresh and all-package search',
    (tester) async {
      tester.view.physicalSize = const fw.Size(1000, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final rpc = _Rpc();
      await tester.pumpWidget(_app(rpc));
      await tester.pumpAndSettle();

      // Dropdown focus highlight fix: transparent focusColor & unfocus on change.
      final dropdown = tester.widget<DropdownButton<String>>(
        find.byKey(const Key('syspkg_platform_filter')),
      );
      expect(dropdown.focusColor, Colors.transparent);

      // Refresh metadata flow.
      await tester.tap(find.byKey(const Key('syspkg_refresh')));
      await tester.pumpAndSettle();
      expect(find.text('git -C /usr/ports pull --ff-only'), findsOneWidget);
      await tester.tap(find.byKey(const Key('syspkg_confirm')));
      await tester.pumpAndSettle();
      expect(rpc.calls.where((c) => c.$1 == 'syspkg.refresh').length, 1);

      // Switch search scope to All available and search.
      await tester.tap(find.text('All available'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('syspkg_search')), 'rip');
      await tester.pump();
      await tester.tap(find.byKey(const Key('syspkg_search_submit')));
      await tester.pumpAndSettle();

      final searchCall = rpc.calls.singleWhere((c) => c.$1 == 'syspkg.search');
      expect(searchCall.$2['query'], 'rip');
      expect(find.text('ripgrep'), findsOneWidget);
      expect(
        find.byKey(
          const Key('syspkg_install_result_freebsd_ports_system_ripgrep'),
        ),
        findsOneWidget,
      );
    },
  );

  for (final entry in <TargetPlatform, String>{
    TargetPlatform.linux: 'linux',
    TargetPlatform.macOS: 'macos',
    TargetPlatform.windows: 'windows',
    TargetPlatform.android: 'android',
  }.entries) {
    testWidgets('platform dropdown defaults to host ${entry.value}', (
      tester,
    ) async {
      debugHostPlatformResolver = null;
      debugDefaultTargetPlatformOverride = entry.key;
      try {
        final rpc = _Rpc();
        await tester.pumpWidget(_app(rpc));
        await tester.pumpAndSettle();
        final dropdown = tester.widget<DropdownButton<String>>(
          find.byKey(const Key('syspkg_platform_filter')),
        );
        expect(dropdown.value, entry.value);
        for (final m in SystemPackageManager.values) {
          expect(
            find.byKey(Key('syspkg_manager_${m.id}')),
            m.platforms.contains(entry.value) ? findsOneWidget : findsNothing,
          );
        }
        expect(
          rpc.calls
              .where((c) => c.$1 == 'syspkg.installed')
              .every(
                (c) => SystemPackageManager.parse(
                  c.$2['manager'],
                ).platforms.contains(entry.value),
              ),
          isTrue,
        );
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }

  testWidgets('host default can switch to all platforms and other platforms', (
    tester,
  ) async {
    tester.view.physicalSize = const fw.Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    debugHostPlatformResolver = () => 'linux';
    await tester.pumpWidget(_app(_Rpc()));
    await tester.pumpAndSettle();

    String? value() => tester
        .widget<DropdownButton<String>>(
          find.byKey(const Key('syspkg_platform_filter')),
        )
        .value;
    expect(value(), 'linux');
    expect(find.byKey(const Key('syspkg_manager_apt')), findsOneWidget);
    expect(find.byKey(const Key('syspkg_manager_freebsd_pkg')), findsNothing);

    await tester.tap(find.byKey(const Key('syspkg_platform_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All platforms').last);
    await tester.pumpAndSettle();
    expect(value(), '');
    expect(find.byKey(const Key('syspkg_manager_apt')), findsOneWidget);
    expect(find.byKey(const Key('syspkg_manager_freebsd_pkg')), findsOneWidget);

    await tester.tap(find.byKey(const Key('syspkg_platform_filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FreeBSD').last);
    await tester.pumpAndSettle();
    expect(value(), 'freebsd');
    expect(find.text('vim'), findsOneWidget);
    expect(find.byKey(const Key('syspkg_manager_apt')), findsNothing);
  });

  testWidgets('FreeBSD host defaults to FreeBSD', (tester) async {
    await tester.pumpWidget(_app(_Rpc()));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(
            find.byKey(const Key('syspkg_platform_filter')),
          )
          .value,
      'freebsd',
    );
    expect(find.text('vim'), findsOneWidget);
  });
}
