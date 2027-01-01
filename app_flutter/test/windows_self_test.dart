import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/uninstall_dialog.dart';
import 'package:upgradeall/windows/windows_self.dart';
import 'package:upgradeall/shared/self_tracking.dart';
import 'package:upgradeall/windows/windows_self_tracking.dart';
import 'package:upgradeall/windows/windows_self_ui.dart';

class _FakeBackend extends UninstallBackend {
  _FakeBackend({this.available = true});
  final bool available;
  bool? deleted;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> uninstall({required bool deleteUserData}) async {
    deleted = deleteUserData;
  }
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-windows-self-test-');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  group('assets and arguments', () {
    test('installer asset matches the architecture', () {
      expect(
        windowsInstallerAssetName('x86_64'),
        'UpgradeAll-windows-x86_64.exe',
      );
      expect(
        windowsInstallerAssetName('arm64'),
        'UpgradeAll-windows-arm64.exe',
      );
      expect(windowsArchName(), anyOf('x86_64', 'arm64', isNotEmpty));
    });

    test('silent installer arguments are per-user and relaunch', () {
      expect(windowsSilentInstallerArgs(), <String>[
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/CURRENTUSER',
        '/NORESTART',
        '/RELAUNCH=1',
      ]);
      expect(
        windowsSilentInstallerArgs(relaunch: false),
        isNot(contains('/RELAUNCH=1')),
      );
      expect(windowsSilentInstallerArgs(), isNot(contains('/ALLUSERS')));
    });

    test('silent uninstall arguments keep data unless asked', () {
      expect(windowsSilentUninstallArgs(), <String>[
        '/VERYSILENT',
        '/SUPPRESSMSGBOXES',
        '/NORESTART',
      ]);
      expect(
        windowsSilentUninstallArgs(deleteUserData: true),
        contains('/DELETEUSERDATA=1'),
      );
    });

    test('tracking script is the unified cross-platform UpgradeAll rule', () {
      expect(
        selfTrackingScript(),
        contains(r'aarch64 = "^UpgradeAll-windows-arm64[.]exe$"'),
      );
      expect(
        selfTrackingScript(),
        contains(r'x86_64 = "^UpgradeAll-windows-x86_64[.]exe$"'),
      );
      expect(selfTrackingMetadata(), contains('"windows"'));
    });
  });

  group('registry parsing', () {
    const output = '''
HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\{8E9A74B0-2D6F-4D5A-9C3E-7A4B1F2E6D8C}_is1
    InstallLocation    REG_SZ    C:\\Users\\me\\AppData\\Local\\Programs\\UpgradeAll\\
    UninstallString    REG_SZ    "C:\\Users\\me\\AppData\\Local\\Programs\\UpgradeAll\\unins000.exe"
''';

    test('reads values and uninstaller path', () {
      expect(
        parseRegQueryValue(output, 'InstallLocation'),
        r'C:\Users\me\AppData\Local\Programs\UpgradeAll\',
      );
      expect(
        executableFromUninstallString(
          parseRegQueryValue(output, 'UninstallString'),
        ),
        r'C:\Users\me\AppData\Local\Programs\UpgradeAll\unins000.exe',
      );
    });

    test('detects installed copy and portable copy', () async {
      Future<ProcessResult> reg(String exe, List<String> args) async =>
          ProcessResult(0, 0, output, '');
      final installed = await RunningWindowsApp.detect(
        isWindows: true,
        executablePath:
            r'c:\users\me\appdata\local\programs\upgradeall\upgradeall.exe',
        environment: const <String, String>{},
        runProcess: reg,
      );
      expect(installed!.isInstalledCopy, isTrue);
      final portable = await RunningWindowsApp.detect(
        isWindows: true,
        executablePath: r'D:\Downloads\UpgradeAll\upgradeall.exe',
        environment: const <String, String>{},
        runProcess: reg,
      );
      expect(portable!.isInstalledCopy, isFalse);
      expect(shouldPromptWindowsInstall(portable, dismissed: false), isTrue);
      expect(shouldPromptWindowsInstall(portable, dismissed: true), isFalse);
      expect(shouldPromptWindowsInstall(installed, dismissed: false), isFalse);
    });

    test('not Windows returns null', () async {
      expect(await RunningWindowsApp.detect(isWindows: false), isNull);
    });

    test('falls back to the default per-user directory', () async {
      Future<ProcessResult> noKey(String exe, List<String> args) async =>
          ProcessResult(0, 1, '', 'not found');
      final running = await RunningWindowsApp.detect(
        isWindows: true,
        executablePath:
            r'C:\Users\me\AppData\Local\Programs\UpgradeAll\upgradeall.exe',
        environment: const <String, String>{
          'LOCALAPPDATA': r'C:\Users\me\AppData\Local',
        },
        runProcess: noKey,
      );
      expect(
        running!.defaultInstallDir,
        r'C:\Users\me\AppData\Local\Programs\UpgradeAll',
      );
      expect(running.isInstalled, isFalse);
      expect(running.isInstalledCopy, isTrue);
    });
  });

  group('integrity', () {
    test('sha256 matches known vectors', () {
      expect(
        sha256Hex(<int>[]),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
      expect(
        sha256Hex('abc'.codeUnits),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(
        sha256Hex(List<int>.filled(1000, 0x61)),
        '41edece42d63e8d9bf515a9ba6932e1c20cbc9f5a5d134645adb5db1b9737ea3',
      );
    });

    test('verifies installer checksum and MZ header', () async {
      final exe = File('${temp.path}/setup.exe')
        ..writeAsBytesSync(<int>[0x4d, 0x5a, 1, 2, 3]);
      final hash = sha256Hex(exe.readAsBytesSync());
      expect(
        await verifyWindowsInstaller(exe.path, expectedSha256: hash),
        InstallerVerification.verified,
      );
      expect(
        await verifyWindowsInstaller(exe.path, expectedSha256: '0' * 64),
        InstallerVerification.mismatch,
      );
      expect(
        await verifyWindowsInstaller(exe.path),
        InstallerVerification.noChecksum,
      );
      final html = File('${temp.path}/page.exe')
        ..writeAsStringSync('<html>not found</html>');
      expect(
        await verifyWindowsInstaller(html.path),
        InstallerVerification.mismatch,
      );
    });

    test('parses SHA256SUMS', () {
      const sums =
          'aaaa  other.zip\n'
          'BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD *UpgradeAll-windows-x86_64.exe\n';
      expect(
        sha256FromSums(sums, 'UpgradeAll-windows-x86_64.exe'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad',
      );
      expect(sha256FromSums(sums, 'UpgradeAll-windows-arm64.exe'), isNull);
    });
  });

  test('schedules the installer after this process exits', () async {
    String? exe;
    List<String>? args;
    await runAfterThisProcessExits(
      r'C:\Temp\UpgradeAll-windows-x86_64.exe',
      windowsSilentInstallerArgs(),
      pidToWaitFor: 4242,
      startDetached: (e, a) async {
        exe = e;
        args = a;
      },
    );
    expect(exe, 'powershell.exe');
    final script = args!.last;
    expect(script, contains('Wait-Process -Id 4242'));
    expect(script, contains(r"'C:\Temp\UpgradeAll-windows-x86_64.exe'"));
    expect(script, contains("'/CURRENTUSER'"));
    expect(script, contains("'/RELAUNCH=1'"));
  });

  group('uninstall', () {
    testWidgets('dialog keeps data by default and reports the checkbox', (
      tester,
    ) async {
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
      await tester.tap(
        find.byKey(const ValueKey<String>('uninstall-delete-data')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      expect(choice?.deleteUserData, isTrue);
    });

    testWidgets('settings tile confirms then uninstalls, keeping data', (
      tester,
    ) async {
      final backend = _FakeBackend();
      await tester.pumpWidget(_app(UninstallSettingsTile(backend: backend)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-self')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('uninstall-confirm')));
      await tester.pumpAndSettle();
      expect(backend.deleted, isFalse);
    });

    testWidgets('settings tile hidden when unavailable', (tester) async {
      await tester.pumpWidget(
        _app(UninstallSettingsTile(backend: _FakeBackend(available: false))),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('uninstall-self')),
        findsNothing,
      );
    });

    test(
      'Windows backend schedules the registered uninstaller and exits',
      () async {
        final unins = File('${temp.path}/unins000.exe')..writeAsStringSync('u');
        String? scheduled;
        bool? deleteData;
        var exited = false;
        final backend = WindowsUninstallBackend(
          detect: () async => RunningWindowsApp(
            executablePath: '${temp.path}/upgradeall.exe',
            installRecord: WindowsInstallRecord(
              installLocation: temp.path,
              uninstaller: unins.path,
            ),
            defaultInstallDir: null,
          ),
          scheduleUninstall: (path, {required deleteUserData}) async {
            scheduled = path;
            deleteData = deleteUserData;
          },
          exitApp: () => exited = true,
        );
        expect(await backend.isAvailable(), isTrue);
        await backend.uninstall(deleteUserData: true);
        expect(scheduled, unins.path);
        expect(deleteData, isTrue);
        expect(exited, isTrue);
      },
    );
  });
}
