import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/features/package_detail/tracking_options.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

const zygisk = 'magisk/zygisk-next';
const fdroid = 'android/org.fdroid.fdroid';

class _AppsGetter extends FakeGetterAdapter {
  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: <AppSummary>[
      AppSummary(
        id: fdroid,
        name: 'F-Droid',
        installedVersion: '1.20.0',
        latestVersion: '1.20.0',
        hasFreeNetworkWarning: false,
      ),
      AppSummary(
        id: zygisk,
        name: 'Zygisk Next',
        installedVersion: '1.2.0',
        latestVersion: '1.2.1',
        updateStatus: 'available',
        hasFreeNetworkWarning: false,
        installedTargetKind: 'magisk_module',
        installedTargetId: 'zygisk-next',
      ),
    ],
    repositories: <RepositorySummary>[],
  );
}

class _Host implements HostBridgeClient {
  _Host(this.modules);

  final Map<String, Object?> modules;
  int listCalls = 0;

  @override
  Future<Map<String, Object?>> rootListModules() async {
    listCalls++;
    return modules;
  }

  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) async =>
      const <String, Object?>{'root': false, 'detected': false};
  @override
  Future<Map<String, Object?>> installPreferences() async =>
      const <String, Object?>{'installer_method': 'system'};
  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) => installPreferences();
  @override
  Future<Map<String, Object?>> shizukuStatus() async => const <String, Object?>{
    'state': 'not_installed',
    'ready': false,
  };
  @override
  Future<Map<String, Object?>> shizukuRequestPermission() => shizukuStatus();
  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'handed_off'};
  @override
  Future<bool> hasSecret(String ref) async => false;
  @override
  Future<HostPlayWebLoginResult> playLaunchWebLogin() async =>
      const HostPlayWebLoginResult(ok: false);
  @override
  Future<Map<String, Object?>> playProbeAnonymous() async =>
      const <String, Object?>{};
  @override
  Future<Map<String, Object?>> playReset() async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> playStatus() async => const <String, Object?>{};
  @override
  Future<Map<String, Object?>> backgroundCheckConfig() async =>
      const <String, Object?>{'ok': false, 'error_code': 'unavailable'};
  @override
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  }) => backgroundCheckConfig();
  @override
  Future<Map<String, Object?>> runBackgroundCheckNow() async =>
      const <String, Object?>{'scheduled': false};
  @override
  Future<Map<String, Object?>> notificationPermissionStatus() async =>
      const <String, Object?>{'granted': true};
  @override
  Future<Map<String, Object?>> requestNotificationPermission() =>
      notificationPermissionStatus();
  @override
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  }) async => <String, Object?>{'running': activeCount > 0};
  @override
  Future<Map<String, Object?>> foregroundDownloadServiceStatus() async =>
      const <String, Object?>{'running': false};
  @override
  Future<String?> consumeLaunchDestination() async => null;
}

Future<void> _openMagiskFilter(WidgetTester tester, _Host host) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UpgradeAllApp(getter: _AppsGetter(), hostBridge: host),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byKey(AppKeys.shellNavigation),
      matching: find.byKey(AppKeys.openApps),
    ),
  );
  await tester.pumpAndSettle();
  final chip = find.byKey(AppKeys.libraryFilter('magisk'));
  await tester.drag(
    find.byKey(AppKeys.libraryFilter('all')),
    const Offset(-400, 0),
  );
  await tester.pumpAndSettle();
  await tester.tap(chip);
  await tester.pumpAndSettle();
}

/// In-memory getter config backend speaking the real RPC method names.
class _ConfigBackend implements GetterRpcClient {
  _ConfigBackend({this.worldMode = 'simple'});

  String world =
      '# tags: favorite\n# note: keep\nmagisk/zygisk-next\nandroid/org.fdroid.fdroid\n';
  String mask = '';
  String keywords = 'android/org.fdroid.fdroid ~beta\n';
  String worldMode;
  bool tracked = true;
  bool failWrites = false;
  final List<String> calls = <String>[];

  static const worldPath = 'var/lib/portage/world';

  Map<String, Object?> _entries(String file) {
    if (file == worldPath || file == 'world') {
      final lines = world.split('\n');
      final entries = <Map<String, Object?>>[];
      for (var i = 0; i < lines.length; i++) {
        final t = lines[i].trim();
        if (t.isEmpty || t.startsWith('#')) continue;
        entries.add(<String, Object?>{
          'line': i + 1,
          'atom': t,
          'package_id': t,
          'raw': t,
        });
      }
      return <String, Object?>{
        'file': 'world',
        'path': worldPath,
        'mode': worldMode,
        'exists': true,
        'readonly': false,
        'base_hash': 'w${world.hashCode}',
        'entries': entries,
      };
    }
    if (file == 'package.mask') {
      final lines = mask.split('\n');
      return <String, Object?>{
        'file': 'package.mask',
        'path': 'etc/portage/package.mask',
        'mode': 'simple',
        'exists': mask.isNotEmpty,
        'readonly': false,
        'base_hash': 'm${mask.hashCode}',
        'entries': <Map<String, Object?>>[
          for (var i = 0; i < lines.length; i++)
            if (lines[i].trim().isNotEmpty)
              <String, Object?>{
                'line': i + 1,
                'atom': lines[i].trim(),
                'package_id': lines[i].trim(),
                'raw': lines[i],
              },
        ],
      };
    }
    final lines = keywords.split('\n');
    return <String, Object?>{
      'file': 'package.accept_keywords',
      'path': 'etc/portage/package.accept_keywords',
      'mode': 'simple',
      'exists': keywords.isNotEmpty,
      'readonly': false,
      'base_hash': 'k${keywords.hashCode}',
      'entries': <Map<String, Object?>>[
        for (var i = 0; i < lines.length; i++)
          if (lines[i].trim().isNotEmpty)
            <String, Object?>{
              'line': i + 1,
              'atom': lines[i].trim().split(' ').first,
              'raw': lines[i],
              'actions': lines[i].trim().split(' ').skip(1).toList(),
            },
      ],
    };
  }

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add(method);
    switch (method) {
      case 'world.show':
        if (!tracked) {
          throw const GetterRpcException(
            code: -32004,
            message: 'not found',
            data: <String, Object?>{'code': 'world.not_found'},
          );
        }
        final lines = world.split('\n');
        final idx = lines.indexOf(zygisk);
        String? pin;
        for (var i = idx - 1; i >= 0; i--) {
          final t = lines[i].trim();
          if (!(t.startsWith('# tags:') ||
              t.startsWith('# note:') ||
              t.startsWith('# pin-version:'))) {
            break;
          }
          if (t.startsWith('# pin-version:')) {
            pin = t.substring('# pin-version:'.length).trim();
          }
        }
        return <String, Object?>{
          'atom': zygisk,
          'package_id': zygisk,
          'pin_version': pin,
          'tags': <String>['favorite'],
          'note': 'keep',
          'masked': mask.split('\n').any((l) => l.trim() == zygisk),
          'source_file': worldPath,
          'in_world': true,
        };
      case 'config.list_entries':
        return _entries(params['file']! as String);
      case 'file.read':
        final path = params['path']! as String;
        final bytes = path == worldPath
            ? world
            : path.endsWith('package.mask')
            ? mask
            : keywords;
        return <String, Object?>{
          'path': path,
          'kind': 'world',
          'mode': 'simple',
          'bytes': bytes,
          'base_hash': 'h${bytes.hashCode}',
          'exists': true,
          'readonly': false,
          'hidden': false,
        };
      case 'file.write':
        if (failWrites) {
          throw const GetterRpcException(code: -32002, message: 'conflict');
        }
        final path = params['path']! as String;
        final bytes = params['bytes']! as String;
        if (path == worldPath) {
          world = bytes;
        } else if (path.endsWith('package.mask')) {
          mask = bytes;
        } else {
          keywords = bytes;
        }
        return <String, Object?>{
          'path': path,
          'mode': 'simple',
          'bytes': bytes,
          'base_hash': 'h2',
        };
      case 'atom.add':
        mask = mask.isEmpty
            ? '${params['atom']}\n'
            : '$mask${params['atom']}\n';
        return <String, Object?>{
          'base_hash': 'x',
          'line': 1,
          'atom': params['atom'],
        };
      case 'atom.remove':
        final line = params['line']! as int;
        final lines = mask.split('\n');
        lines.removeAt(line - 1);
        mask = lines.join('\n');
        return <String, Object?>{'base_hash': 'y'};
      case 'tags.set':
        final tags = (params['tags']! as List).cast<String>();
        world = world.replaceFirst(
          RegExp(r'# tags: .*\n'),
          tags.isEmpty ? '' : '# tags: ${tags.join(', ')}\n',
        );
        return <String, Object?>{'base_hash': 'z', 'tags': tags, 'line': 3};
      case 'notes.set':
        world = world.replaceFirst(
          RegExp(r'# note: .*\n'),
          (params['text']! as String).isEmpty
              ? ''
              : '# note: ${params['text']}\n',
        );
        return <String, Object?>{'base_hash': 'n', 'line': 3};
    }
    throw GetterRpcException(code: -32601, message: 'unexpected $method');
  }
}

Widget _wrap(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  group('root module inventory parsing', () {
    test('parses root.listModules payload', () {
      final inv = RootModulesInventory.fromJson(<String, Object?>{
        'status': 'ok',
        'modules': <Object?>[
          <String, Object?>{
            'kind': 'magisk_module',
            'module_id': 'zygisk-next',
            'name': 'Zygisk Next',
            'version_name': '1.2.0',
            'version_code': 120,
            'enabled': false,
            'pending_reboot': true,
            'remove_marked': false,
            'author': 'someone',
          },
        ],
        'error': null,
      });
      expect(inv.available, isTrue);
      expect(inv.modules.single.moduleId, 'zygisk-next');
      expect(inv.modules.single.enabled, isFalse);
      expect(inv.modules.single.pendingReboot, isTrue);
      expect(inv.modules.single.author, 'someone');
    });

    test('root_unavailable and bridge errors are unavailable', () {
      expect(
        RootModulesInventory.fromJson(<String, Object?>{
          'status': 'root_unavailable',
          'modules': <Object?>[],
          'error': 'su command unavailable or timed out',
        }).available,
        isFalse,
      );
      final bridge = RootModulesInventory.fromJson(<String, Object?>{
        'ok': false,
        'error_code': 'unavailable',
        'message': 'Host bridge is not available on this platform.',
      });
      expect(bridge.available, isFalse);
      expect(bridge.status, 'unavailable');
    });

    test('startup installed_target marks Magisk packages', () {
      final app = AppSummary.fromStartupJson(<String, Object?>{
        'package_id': 'magisk/shamiko',
        'update_status': 'up_to_date',
        'installed_target': <String, Object?>{
          'kind': 'magisk_module',
          'id': 'shamiko',
        },
        'warning': <String, Object?>{'free_network': false},
        'diagnostics': <Object?>[],
      });
      expect(app.isMagiskModule, isTrue);
      expect(app.magiskModuleId, 'shamiko');
    });
  });

  group('Library Magisk filter', () {
    testWidgets('shows tracked and installed modules, links tracked ones', (
      tester,
    ) async {
      final host = _Host(<String, Object?>{
        'status': 'ok',
        'modules': <Object?>[
          <String, Object?>{
            'module_id': 'zygisk-next',
            'name': 'Zygisk Next',
            'version_name': '1.2.0',
            'enabled': true,
          },
          <String, Object?>{
            'module_id': 'shamiko',
            'name': 'Shamiko',
            'version_name': '1.1.0',
            'author': 'LSPosed',
            'description': 'Hide root',
            'enabled': false,
          },
        ],
      });
      await _openMagiskFilter(tester, host);
      expect(find.byKey(AppKeys.appRow(zygisk)), findsOneWidget);
      expect(find.byKey(AppKeys.appRow(fdroid)), findsNothing);
      expect(find.byKey(AppKeys.magiskModuleRow('shamiko')), findsOneWidget);
      expect(find.byKey(AppKeys.magiskModuleRow('zygisk-next')), findsNothing);
      expect(find.textContaining('LSPosed'), findsOneWidget);
      expect(find.text('Disabled'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.appRow(zygisk)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
    });

    testWidgets('explains when root modules are unavailable', (tester) async {
      final host = _Host(<String, Object?>{
        'status': 'root_unavailable',
        'modules': <Object?>[],
        'error': 'su command unavailable or timed out',
      });
      await _openMagiskFilter(tester, host);
      expect(find.byKey(AppKeys.appRow(zygisk)), findsOneWidget);
      expect(find.byKey(AppKeys.magiskUnavailable), findsOneWidget);
      expect(find.textContaining('su command unavailable'), findsOneWidget);
    });

    testWidgets('host bridge missing on this platform does not crash', (
      tester,
    ) async {
      final host = _Host(<String, Object?>{
        'ok': false,
        'error_code': 'unavailable',
        'message': 'Host bridge is not available on this platform.',
      });
      await _openMagiskFilter(tester, host);
      expect(find.byKey(AppKeys.magiskUnavailable), findsOneWidget);
    });
  });

  group('pin and keyword text edits', () {
    test('sets, replaces and clears # pin-version above the entry', () {
      const text = '# tags: favorite\n# note: keep\nmagisk/zygisk-next\nb\n';
      final pinned = setPinVersionInText(text, 3, '1.2.0');
      expect(
        pinned,
        '# tags: favorite\n# note: keep\n# pin-version: 1.2.0\nmagisk/zygisk-next\nb\n',
      );
      final replaced = setPinVersionInText(pinned, 4, '1.3.0');
      expect(replaced.contains('# pin-version: 1.3.0'), isTrue);
      expect(replaced.contains('1.2.0'), isFalse);
      expect(setPinVersionInText(replaced, 4, null), text);
    });

    test('toggles ~beta / ~prerelease independently', () {
      var text = 'android/org.fdroid.fdroid ~beta\n';
      text = setKeywordInText(text, zygisk, '~beta', true);
      expect(
        text,
        'android/org.fdroid.fdroid ~beta\nmagisk/zygisk-next ~beta\n',
      );
      text = setKeywordInText(text, zygisk, '~prerelease', true);
      expect(text.contains('magisk/zygisk-next ~beta ~prerelease'), isTrue);
      text = setKeywordInText(text, zygisk, '~beta', false);
      expect(text.contains('magisk/zygisk-next ~prerelease'), isTrue);
      text = setKeywordInText(text, zygisk, '~prerelease', false);
      expect(text, 'android/org.fdroid.fdroid ~beta\n');
    });
  });

  group('Tracking options', () {
    testWidgets('pin, keywords, mask and tags use real getter RPCs', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 4000);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final backend = _ConfigBackend();
      var changes = 0;
      await tester.pumpWidget(
        _wrap(
          ListView(
            children: <Widget>[
              TrackingOptionsSection(
                packageId: zygisk,
                client: GetterConfigRpcClient(backend),
                installedVersion: '1.2.0',
                onChanged: () => changes++,
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.trackingOptions), findsOneWidget);
      expect(find.textContaining('This does not stop updates'), findsOneWidget);

      await tester.enterText(find.byKey(AppKeys.trackingPinField), '1.2.0');
      await tester.tap(find.byKey(AppKeys.trackingPinSave));
      await tester.pumpAndSettle();
      expect(backend.world.contains('# pin-version: 1.2.0'), isTrue);
      expect(changes, 1);

      await tester.tap(find.byKey(AppKeys.trackingPinClear));
      await tester.pumpAndSettle();
      expect(backend.world.contains('# pin-version'), isFalse);

      await tester.tap(find.byKey(AppKeys.trackingPrerelease));
      await tester.pumpAndSettle();
      expect(backend.keywords.contains('$zygisk ~prerelease'), isTrue);
      expect(
        backend.keywords.contains('android/org.fdroid.fdroid ~beta'),
        isTrue,
      );

      await tester.tap(find.byKey(AppKeys.trackingMask));
      await tester.pumpAndSettle();
      expect(backend.mask.contains(zygisk), isTrue);
      expect(backend.calls.contains('atom.add'), isTrue);

      await tester.tap(find.byKey(AppKeys.trackingMask));
      await tester.pumpAndSettle();
      expect(backend.mask.contains(zygisk), isFalse);
      expect(backend.calls.contains('atom.remove'), isTrue);

      await tester.enterText(find.byKey(AppKeys.trackingNote), 'hello');
      await tester.tap(find.byKey(AppKeys.trackingSaveAnnotations));
      await tester.pumpAndSettle();
      expect(backend.calls.contains('notes.set'), isTrue);
      expect(backend.world.contains('# note: hello'), isTrue);
    });

    testWidgets('failed write shows an error', (tester) async {
      final backend = _ConfigBackend()..failWrites = true;
      await tester.pumpWidget(
        _wrap(
          ListView(
            children: <Widget>[
              TrackingOptionsSection(
                packageId: zygisk,
                client: GetterConfigRpcClient(backend),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(AppKeys.trackingPinField), '1.0');
      await tester.tap(find.byKey(AppKeys.trackingPinSave));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.trackingError), findsOneWidget);
      expect(backend.world.contains('# pin-version'), isFalse);
    });

    testWidgets('advanced world file hides simple controls', (tester) async {
      final backend = _ConfigBackend(worldMode: 'advanced');
      await tester.pumpWidget(
        _wrap(
          ListView(
            children: <Widget>[
              TrackingOptionsSection(
                packageId: zygisk,
                client: GetterConfigRpcClient(backend),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.trackingPinField), findsNothing);
      expect(find.byKey(AppKeys.trackingOpenEditor), findsWidgets);
    });
  });
}
