import 'dart:ffi';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';
import 'package:upgradeall/native_getter_adapter.dart';
import 'package:upgradeall/shared/abi_mismatch.dart';

class _FailingGetter extends FakeGetterAdapter {
  _FailingGetter(this.error);

  final Object error;
  int calls = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    calls++;
    throw error;
  }
}

GetterBridgeException _androidMismatch() => GetterBridgeException(
  GetterError(
    code: abiMismatchCode,
    message: 'dlopen failed',
    detail: jsonEncode(<String, Object?>{
      'platform': 'android',
      'primary_abi': 'x86_64',
      'supported_abis': <String>['x86_64'],
    }),
  ),
);

Future<void> _pump(
  WidgetTester tester,
  GetterAdapter getter, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: getter,
      hostBridge: null,
      settings: AppSettings()..setLocaleOverride(locale),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Android ABI mismatch', () {
    testWidgets('prints the device ABI and the matching package (English)', (
      tester,
    ) async {
      await _pump(tester, _FailingGetter(_androidMismatch()));
      expect(
        find.byKey(const ValueKey<String>('startup-error-banner')),
        findsOneWidget,
      );
      expect(find.text('Wrong package architecture'), findsOneWidget);
      expect(
        find.textContaining('Device architecture: x86_64'),
        findsOneWidget,
      );
      expect(find.textContaining('UpgradeAll APK for x86_64'), findsOneWidget);
      expect(find.textContaining('universal APK'), findsOneWidget);
    });

    testWidgets('prints the device ABI in Chinese', (tester) async {
      await _pump(
        tester,
        _FailingGetter(_androidMismatch()),
        locale: const Locale('zh'),
      );
      expect(find.text('安装包架构不匹配'), findsOneWidget);
      expect(find.textContaining('设备架构：x86_64'), findsOneWidget);
      expect(find.textContaining('universal'), findsOneWidget);
    });

    test(
      'platform exception details keep the structured ABI payload',
      () async {
        final adapter = _ThrowingChannelAdapter();
        try {
          await adapter.loadSnapshot();
          fail('expected failure');
        } on GetterBridgeException catch (error) {
          final mismatch = abiMismatchOf(error);
          expect(mismatch, isNotNull);
          expect(mismatch!.architecture, 'armeabi-v7a');
          expect(mismatch.supportedAbis, <String>['armeabi-v7a', 'armeabi']);
        }
      },
    );
  });

  group('Linux Exec format error', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('upa_abi_');
    });
    tearDown(() => tempDir.deleteSync(recursive: true));

    test('classifies Exec format error and reports uname -m', () {
      final path = '${tempDir.path}/libapi_proxy.so';
      File(path).writeAsStringSync('garbage');
      final error = ArgumentError(
        'Failed to load dynamic library \'$path\': $path: cannot execute binary file: Exec format error',
      );
      final mismatch = linuxLibraryArchitectureMismatch(error, path);
      expect(mismatch, isNotNull);
      final host = (Process.runSync('uname', <String>['-m']).stdout as String)
          .trim();
      final info = abiMismatchOf(mismatch)!;
      expect(info.platform, 'linux');
      expect(info.architecture, host);
    });

    test('detects a library built for another machine despite ENOENT text', () {
      final path = '${tempDir.path}/libapi_proxy.so';
      final header = List<int>.filled(20, 0);
      header.setAll(0, <int>[0x7f, 0x45, 0x4c, 0x46, 2, 1, 1]);
      final host = (Process.runSync('uname', <String>['-m']).stdout as String)
          .trim();
      // Pick a machine that is not the host.
      final other = host == 'aarch64' ? 62 : 183;
      header[18] = other & 0xff;
      header[19] = other >> 8;
      File(path).writeAsBytesSync(header);
      final error = ArgumentError(
        'Failed to load dynamic library \'$path\': $path: cannot open shared object file: No such file or directory',
      );
      expect(linuxLibraryArchitectureMismatch(error, path), isNotNull);
    });

    test('missing library is not reported as an architecture mismatch', () {
      final path = '${tempDir.path}/missing.so';
      final error = ArgumentError(
        'Failed to load dynamic library \'$path\': $path: cannot open shared object file: No such file or directory',
      );
      expect(linuxLibraryArchitectureMismatch(error, path), isNull);
    });

    test(
      'adapter reports mismatch only after the library fails to load',
      () async {
        final path = '${tempDir.path}/libapi_proxy.so';
        // Use a real ELF file with only its machine type changed.
        final bytes = File('/proc/self/exe').readAsBytesSync();
        bytes[16] = 3; // ET_DYN
        bytes[17] = 0;
        final other = Abi.current() == Abi.linuxArm64 ? 62 : 183;
        bytes[18] = other;
        bytes[19] = 0;
        File(path).writeAsBytesSync(bytes);
        final adapter = LinuxGetterAdapter(
          directory: tempDir.path,
          libraryPath: path,
        );
        await expectLater(
          adapter.loadSnapshot(),
          throwsA(predicate((e) => abiMismatchOf(e)?.platform == 'linux')),
        );
      },
    );

    testWidgets('shows the Linux architecture and matching AppImage', (
      tester,
    ) async {
      final error = GetterBridgeException(
        GetterError(
          code: abiMismatchCode,
          message: 'cannot run',
          detail: jsonEncode(<String, Object?>{
            'platform': 'linux',
            'arch': 'riscv64',
          }),
        ),
      );
      await _pump(tester, _FailingGetter(error));
      expect(find.text('Wrong package architecture'), findsOneWidget);
      expect(
        find.textContaining('Device architecture: riscv64'),
        findsOneWidget,
      );
      expect(
        find.textContaining('UpgradeAll-riscv64.AppImage'),
        findsOneWidget,
      );
    });

    testWidgets('shows the Linux architecture in Chinese', (tester) async {
      final error = GetterBridgeException(
        GetterError(
          code: abiMismatchCode,
          message: 'cannot run',
          detail: jsonEncode(<String, Object?>{
            'platform': 'linux',
            'arch': 'riscv64',
          }),
        ),
      );
      await _pump(tester, _FailingGetter(error), locale: const Locale('zh'));
      expect(find.textContaining('设备架构：riscv64'), findsOneWidget);
      expect(
        find.textContaining('UpgradeAll-riscv64.AppImage'),
        findsOneWidget,
      );
    });
  });

  testWidgets('normal startup shows no architecture warning', (tester) async {
    await _pump(tester, FakeGetterAdapter());
    expect(find.text('Wrong package architecture'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('startup-error-banner')),
      findsNothing,
    );
  });
}

class _ThrowingChannelAdapter extends MethodChannelGetterAdapter {
  @override
  Future<String?> invokeNative(
    String method,
    Map<String, Object?> arguments,
  ) async {
    throw PlatformException(
      code: abiMismatchCode,
      message: 'dlopen failed',
      details: jsonEncode(<String, Object?>{
        'platform': 'android',
        'primary_abi': 'armeabi-v7a',
        'supported_abis': <String>['armeabi-v7a', 'armeabi'],
      }),
    );
  }
}
