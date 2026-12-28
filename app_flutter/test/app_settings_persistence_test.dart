import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('net.xzos.upgradeall/appearance');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'restores appearance without writing and keeps changes across launches',
    () async {
      final saved = <String, Object?>{
        'locale': 'zh',
        'themeMode': 'dark',
        'useDynamicColor': false,
      };
      final writes = <Object?>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'read') return saved;
        expect(call.method, 'save');
        writes.add(call.arguments);
        saved.addAll((call.arguments as Map).cast<String, Object?>());
        return null;
      });
      final settings = AppSettings()..setLocaleOverride(const Locale('en'));
      await settings.restore();
      expect(settings.localeOverride, const Locale('zh'));
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.useDynamicColor, isFalse);
      expect(writes, isEmpty);

      settings.setLocaleOverride(null);
      settings.setThemeMode(ThemeMode.light);
      settings.setUseDynamicColor(true);
      await settings.restore();
      await Future<void>.delayed(Duration.zero);
      expect(writes, [
        {'locale': 'system'},
        {'themeMode': 'light'},
        {'useDynamicColor': true},
      ]);
      final next = AppSettings();
      await next.restore();
      expect(next.localeOverride, isNull);
      expect(next.themeMode, ThemeMode.light);
      expect(next.useDynamicColor, isTrue);
    },
  );

  test(
    'missing channel and failed reads do not write fallback values',
    () async {
      final settings = AppSettings();
      await settings.restore();
      final methods = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        methods.add(call.method);
        throw PlatformException(code: 'unavailable');
      });
      await settings.restore();
      settings.setThemeMode(ThemeMode.dark);
      await Future<void>.delayed(Duration.zero);
      expect(methods, ['read']);
      expect(settings.themeMode, ThemeMode.dark);
    },
  );

  test('ignores malformed values and tolerates failed saves', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'read') {
        return {'locale': 'fr', 'themeMode': 42, 'useDynamicColor': 'false'};
      }
      throw PlatformException(code: 'unavailable');
    });
    final settings = AppSettings();
    await settings.restore();
    expect(settings.localeOverride, isNull);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.useDynamicColor, isTrue);
    settings.setLocaleOverride(const Locale('en'));
    await Future<void>.delayed(Duration.zero);
    expect(settings.localeOverride, const Locale('en'));
  });
}
