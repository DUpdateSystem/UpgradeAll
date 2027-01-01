import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/linux/appimage_self.dart';
import 'package:upgradeall/linux/appimage_self_ui.dart';
import 'package:upgradeall/maintenance/android_maintenance.dart';
import 'package:upgradeall/maintenance/cache_maintenance.dart';
import 'package:upgradeall/maintenance/cache_tile.dart';
import 'package:upgradeall/maintenance/desktop_cache_maintenance.dart';
import 'package:upgradeall/maintenance/desktop_storage.dart';
import 'package:upgradeall/maintenance/linux_user_data.dart';
import 'package:upgradeall/maintenance/macos_uninstall_backend.dart';
import 'package:upgradeall/maintenance/macos_web_maintenance.dart';
import 'package:upgradeall/shared/uninstall_dialog.dart';

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

class _RecordingBackend extends UninstallBackend {
  _RecordingBackend({this.android = false});
  final bool android;
  bool? deleted;

  @override
  Future<bool> isAvailable() async => true;

  @override
  bool get supportsDeleteUserData => !android;

  @override
  bool get showsSystemDataChoiceNote => android;

  @override
  String? confirmationBody(AppLocalizations l10n) => null;

  @override
  Future<void> uninstall({required bool deleteUserData}) async {
    deleted = deleteUserData;
  }
}

class _FakeCache extends CacheMaintenance {
  _FakeCache(this.size);
  int size;
  int clears = 0;

  @override
  Future<int> cacheSizeBytes() async => size;

  @override
  Future<int> clearCache() async {
    clears++;
    size = 0;
    return size;
  }
}

void _write(String path, int bytes) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(List<int>.filled(bytes, 1));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-uninstall-cache-test-');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  group('uninstall dialog', () {
    testWidgets('data checkbox is unchecked by default', (tester) async {
      UninstallChoice? choice;
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                choice = await showUninstallConfirmDialog(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final checkbox = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey<String>('uninstall-delete-data')),
      );
      expect(checkbox.value, isFalse);
      expect(find.text('Also delete my data'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      expect(choice?.deleteUserData, isFalse);
    });

    testWidgets('Android shows the system data note instead of a checkbox', (
      tester,
    ) async {
      final backend = _RecordingBackend(android: true);
      await tester.pumpWidget(_app(UninstallSettingsTile(backend: backend)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-self')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('uninstall-android-data-note')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('uninstall-delete-data')),
        findsNothing,
      );
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      expect(backend.deleted, isFalse);
    });

    testWidgets('platform dispatch passes the choice to the backend', (
      tester,
    ) async {
      final backend = _RecordingBackend();
      await tester.pumpWidget(_app(UninstallSettingsTile(backend: backend)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-self')));
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey<String>('uninstall-delete-data')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      expect(backend.deleted, isTrue);
    });

    testWidgets('cancelling does not uninstall', (tester) async {
      final backend = _RecordingBackend();
      await tester.pumpWidget(_app(UninstallSettingsTile(backend: backend)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-self')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-cancel')));
      await tester.pumpAndSettle();
      expect(backend.deleted, isNull);
    });
  });

  group('platform backends', () {
    test('Android backend opens the system uninstall dialog', () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('net.xzos.upgradeall/maintenance');
      mockChannel(channel, calls);
      const backend = AndroidUninstallBackend();
      expect(backend.showsSystemDataChoiceNote, isTrue);
      expect(backend.supportsDeleteUserData, isFalse);
      await backend.uninstall(deleteUserData: false);
      expect(calls.single.method, 'uninstallSelf');
    });

    test('macOS backend finds the bundle and trashes it', () async {
      final bundle = '${temp.path}/Applications/UpgradeAll.app';
      Directory('$bundle/Contents/MacOS').createSync(recursive: true);
      final support = '${temp.path}/home/Library/Application Support/net.xzos.upgradeall';
      final caches = '${temp.path}/home/Library/Caches/net.xzos.upgradeall';
      final prefs = '${temp.path}/home/Library/Preferences/net.xzos.upgradeall.plist';
      _write('$support/getter/main.db', 10);
      _write('$caches/x', 10);
      _write(prefs, 10);
      final paths = DesktopStoragePaths.resolve(
        os: DesktopOs.macos,
        environment: <String, String>{'HOME': '${temp.path}/home'},
      );
      expect(paths.userDataEntries, <String>[support, caches, prefs]);
      final trashed = <String>[];
      var exited = false;
      final backend = MacOsUninstallBackend(
        executablePath: '$bundle/Contents/MacOS/UpgradeAll',
        paths: paths,
        trash: (path) async {
          trashed.add(path);
        },
        exitApp: () => exited = true,
      );
      expect(macOsAppBundleFor('$bundle/Contents/MacOS/UpgradeAll'), bundle);
      expect(await backend.isAvailable(), isTrue);
      await backend.uninstall(deleteUserData: false);
      expect(trashed, <String>[bundle]);
      expect(exited, isTrue);
      expect(Directory(support).existsSync(), isTrue, reason: 'data kept');

      await backend.uninstall(deleteUserData: true);
      expect(Directory(support).existsSync(), isFalse);
      expect(Directory(caches).existsSync(), isFalse);
      expect(File(prefs).existsSync(), isFalse);
    });

    test('macOS backend unavailable outside a bundle', () async {
      final backend = MacOsUninstallBackend(
        executablePath: '${temp.path}/bin/upgradeall',
      );
      expect(await backend.isAvailable(), isFalse);
    });

    testWidgets('Linux Settings uninstall offers the data checkbox', (
      tester,
    ) async {
      final paths = AppImageInstallPaths(
        dataHome: '${temp.path}/data',
        arch: 'x86_64',
      );
      _write(paths.installedAppImage, 4);
      var dataDeleted = false;
      await tester.pumpWidget(
        _app(
          AppImageUninstallTile(
            detect: () =>
                RunningAppImage(path: paths.installedAppImage, paths: paths),
            deleteUserData: () async => dataDeleted = true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('appimage-uninstall')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('uninstall-confirm-dialog')),
        findsOneWidget,
      );
      final checkbox = tester.widget<CheckboxListTile>(
        find.byKey(const ValueKey<String>('uninstall-delete-data')),
      );
      expect(checkbox.value, isFalse);
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      for (var i = 0; i < 50; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pumpAndSettle();
        if (!File(paths.installedAppImage).existsSync()) break;
      }
      expect(File(paths.installedAppImage).existsSync(), isFalse);
      expect(dataDeleted, isFalse);
    });

    test('Linux user data deletion removes XDG dirs only', () async {
      final home = '${temp.path}/home';
      final paths = DesktopStoragePaths.resolve(
        os: DesktopOs.linux,
        environment: <String, String>{'HOME': home},
      );
      for (final entry in paths.userDataEntries) {
        _write('$entry/file', 3);
      }
      _write('$home/.local/share/other-app/file', 3);
      await deleteLinuxUserData(paths);
      for (final entry in paths.userDataEntries) {
        expect(Directory(entry).existsSync(), isFalse, reason: entry);
      }
      expect(File('$home/.local/share/other-app/file').existsSync(), isTrue);
    });
  });

  group('cache', () {
    DesktopStoragePaths linuxPaths() => DesktopStoragePaths.resolve(
      os: DesktopOs.linux,
      environment: <String, String>{'HOME': '${temp.path}/home'},
    );

    void seed(DesktopStoragePaths paths) {
      final getter = paths.getterDir;
      _write('$getter/main.db', 100);
      _write('$getter/cache.db', 2000);
      _write('$getter/etc/portage/make.conf.lua', 50);
      _write('$getter/var/lib/portage/world', 50);
      _write('$getter/repo/metadata.jsonc', 50);
      _write('$getter/var/cache/distfiles/task-active/a.bin', 300);
      _write('$getter/var/cache/distfiles/task-old/b.bin', 400);
      _write('$getter/var/cache/distfiles/task-recent/c.bin', 500);
      for (final task in <String>['task-active', 'task-old']) {
        Process.runSync('touch', <String>[
          '-d',
          '1 hour ago',
          '$getter/var/cache/distfiles/$task',
        ]);
      }
      _write('${paths.cacheDirs.first}/icons/i.png', 70);
      _write('${temp.path}/home/.config/net.xzos.upgradeall/appearance.json', 20);
    }

    test('storage paths follow each platform layout', () {
      final linux = linuxPaths();
      expect(linux.getterDir, '${temp.path}/home/.local/share/net.xzos.upgradeall/getter');
      expect(linux.cacheDirs, <String>[
        '${temp.path}/home/.cache/net.xzos.upgradeall',
        '${temp.path}/home/.cache/upgradeall',
      ]);
      final windows = DesktopStoragePaths.resolve(
        os: DesktopOs.windows,
        environment: <String, String>{
          'LOCALAPPDATA': r'C:\Users\me\AppData\Local',
          'APPDATA': r'C:\Users\me\AppData\Roaming',
        },
      );
      expect(
        windows.getterDir,
        r'C:\Users\me\AppData\Local\net.xzos.upgradeall\getter',
      );
      expect(
        windows.userDataEntries,
        contains(r'C:\Users\me\AppData\Roaming\net.xzos.upgradeall'),
      );
    });

    test('cache size counts getter and platform caches', () async {
      final paths = linuxPaths();
      seed(paths);
      final maintenance = DesktopCacheMaintenance(paths: paths);
      final size = await maintenance.cacheSizeBytes();
      expect(size, greaterThanOrEqualTo(2000 + 300 + 400 + 500 + 70));
      expect(formatByteSize(0), '0 B');
      expect(formatByteSize(2048), '2.0 KB');
    });

    test('clearing caches keeps tracked apps, settings and sources', () async {
      final paths = linuxPaths();
      seed(paths);
      final getter = paths.getterDir;
      await clearGetterApiCache(getter);
      await clearGetterDownloads(
        getter,
        protectedTaskIds: <String>{'task-active'},
      );
      for (final dir in paths.cacheDirs) {
        if (Directory(dir).existsSync()) {
          for (final entry in Directory(dir).listSync()) {
            entry.deleteSync(recursive: true);
          }
        }
      }
      expect(
        Directory('$getter/var/cache/distfiles/task-active').existsSync(),
        isTrue,
      );
      expect(
        Directory('$getter/var/cache/distfiles/task-recent').existsSync(),
        isTrue,
        reason: 'recent downloads may belong to a starting task',
      );
      expect(
        Directory('$getter/var/cache/distfiles/task-old').existsSync(),
        isFalse,
      );
      expect(File('$getter/cache.db').existsSync(), isFalse);
      expect(File('$getter/main.db').existsSync(), isTrue);
      expect(File('$getter/etc/portage/make.conf.lua').existsSync(), isTrue);
      expect(File('$getter/var/lib/portage/world').existsSync(), isTrue);
      expect(File('$getter/repo/metadata.jsonc').existsSync(), isTrue);
      expect(
        File('${temp.path}/home/.config/net.xzos.upgradeall/appearance.json')
            .existsSync(),
        isTrue,
      );
      expect(Directory(paths.cacheDirs.first).listSync(), isEmpty);
    });

    testWidgets('clear cache tile shows size and updates after clearing', (
      tester,
    ) async {
      final cache = _FakeCache(3 * 1024 * 1024);
      await tester.pumpWidget(_app(ClearCacheSettingsTile(maintenance: cache)));
      await tester.pumpAndSettle();
      expect(find.text('Clear cache'), findsOneWidget);
      expect(find.text('Cache size: 3.0 MB'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('clear-cache')));
      await tester.pumpAndSettle();
      expect(cache.clears, 1);
      expect(find.text('Cache size: 0 B'), findsOneWidget);
      expect(find.text('Cache cleared. Cache size: 0 B'), findsOneWidget);
    });

    test('macOS launcher status parsing', () {
      final status = parseMaintenanceStatus(
        'heartbeat=10\nnonce=abc\nresult=ok\ncache_bytes=42\n',
      );
      expect(status['nonce'], 'abc');
      expect(status['cache_bytes'], '42');
    });
  });
}

void mockChannel(MethodChannel channel, List<MethodCall> calls) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
}
