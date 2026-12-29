import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';

class _FlakyGetterAdapter extends FakeGetterAdapter {
  _FlakyGetterAdapter({required this.failFirst});

  bool failFirst;
  int calls = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    calls++;
    if (failFirst) {
      failFirst = false;
      throw StateError('desktop bridge failed to start');
    }
    return super.loadSnapshot();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LinuxAppSettings resilience', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('upa_linux_settings_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        if (!Platform.isWindows) {
          Process.runSync('chmod', ['-R', 'u+rwx', tempDir.path]);
        }
        tempDir.deleteSync(recursive: true);
      }
    });

    test('persists preferences across restarts', () async {
      final file = File('${tempDir.path}/appearance.json');
      final first = LinuxAppSettings(file: file);
      await first.restore();
      first.setThemeMode(ThemeMode.dark);
      first.setUseDynamicColor(false);
      first.setLocaleOverride(const Locale('zh'));
      await Future<void>.delayed(Duration.zero);

      final second = LinuxAppSettings(file: file);
      await second.restore();
      expect(second.themeMode, ThemeMode.dark);
      expect(second.useDynamicColor, isFalse);
      expect(second.localeOverride, const Locale('zh'));
    });

    test('recovers from corrupted JSON and overwrites on next save', () async {
      final file = File('${tempDir.path}/appearance.json');
      file.writeAsStringSync('{corrupted json');

      final settings = LinuxAppSettings(file: file);
      await settings.restore();
      expect(settings.themeMode, ThemeMode.system);
      expect(settings.useDynamicColor, isTrue);
      expect(settings.localeOverride, isNull);

      settings.setThemeMode(ThemeMode.light);
      settings.setLocaleOverride(const Locale('en'));
      await Future<void>.delayed(Duration.zero);

      final reopened = LinuxAppSettings(file: file);
      await reopened.restore();
      expect(reopened.themeMode, ThemeMode.light);
      expect(reopened.localeOverride, const Locale('en'));
    });

    test('recovers from non-object JSON and overwrites on next save', () async {
      final file = File('${tempDir.path}/appearance.json');
      file.writeAsStringSync('[1, 2, 3]');

      final settings = LinuxAppSettings(file: file);
      await settings.restore();
      expect(settings.themeMode, ThemeMode.system);

      settings.setThemeMode(ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);

      final reopened = LinuxAppSettings(file: file);
      await reopened.restore();
      expect(reopened.themeMode, ThemeMode.dark);
    });

    test(
      'tolerates read-only directory without throwing or leaking tmp',
      () async {
        final roDir = Directory('${tempDir.path}/ro')..createSync();
        final file = File('${roDir.path}/appearance.json');
        Process.runSync('chmod', ['500', roDir.path]);

        final settings = LinuxAppSettings(file: file);
        await settings.restore();
        settings.setThemeMode(ThemeMode.dark);
        await Future<void>.delayed(Duration.zero);

        expect(settings.themeMode, ThemeMode.dark);
        expect(roDir.listSync(), isEmpty);
      },
    );
  });

  group('Missing host bridge graceful fallback', () {
    test(
      'MethodChannelHostBridgeClient reports unavailable on MissingPluginException',
      () async {
        const bridge = MethodChannelHostBridgeClient();
        final login = await bridge.playLaunchWebLogin();
        expect(login.ok, isFalse);
        expect(login.errorCode, 'unavailable');

        final anon = await bridge.playProbeAnonymous();
        expect(anon['ok'], isFalse);
        expect(anon['error_code'], 'unavailable');

        final root = await bridge.rootDetect(forceRefresh: true);
        expect(root['ok'], isFalse);
        expect(root['error_code'], 'unavailable');
      },
    );
  });

  group('UpdatesPage error visibility', () {
    testWidgets(
      'shows startup error and retries cleanly instead of empty library',
      (tester) async {
        final getter = _FlakyGetterAdapter(failFirst: true);
        await tester.pumpWidget(
          UpgradeAllApp(getter: getter, hostBridge: null),
        );
        await tester.pumpAndSettle();

        expect(
          find.textContaining('desktop bridge failed to start'),
          findsOneWidget,
        );
        expect(find.byKey(AppKeys.updatesEmpty), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey<String>('startup-error-banner')),
        );
        await tester.pumpAndSettle();

        expect(getter.calls, greaterThanOrEqualTo(2));
        expect(
          find.textContaining('desktop bridge failed to start'),
          findsNothing,
        );
      },
    );
  });
}
