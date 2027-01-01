import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/linux/appimage_self.dart';
import 'package:upgradeall/linux/appimage_self_tracking.dart';
import 'package:upgradeall/linux/appimage_self_ui.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-appimage-self-test-');
  });

  tearDown(() {
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  File touch(String path) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync('appimage');
    return file;
  }

  AppImageInstallPaths paths({String arch = 'x86_64'}) =>
      AppImageInstallPaths(dataHome: '${temp.path}/data', arch: arch);

  group('detection', () {
    test('only Linux with APPIMAGE pointing at an existing file', () {
      final image = touch('${temp.path}/Downloads/UpgradeAll-x86_64.AppImage');
      final env = <String, String>{'APPIMAGE': image.path};
      expect(
        RunningAppImage.detect(isLinux: true, environment: env, paths: paths()),
        isNotNull,
      );
      expect(
        RunningAppImage.detect(
          isLinux: false,
          environment: env,
          paths: paths(),
        ),
        isNull,
      );
      expect(
        RunningAppImage.detect(
          isLinux: true,
          environment: const <String, String>{},
          paths: paths(),
        ),
        isNull,
      );
      expect(
        RunningAppImage.detect(
          isLinux: true,
          environment: <String, String>{'APPIMAGE': '${temp.path}/missing'},
          paths: paths(),
        ),
        isNull,
      );
    });

    test('installed copy is recognized through symlinks', () {
      final p = paths();
      final installed = touch(p.installedAppImage);
      final link = Link('${temp.path}/link.AppImage')
        ..createSync(installed.path);
      final running = RunningAppImage.detect(
        isLinux: true,
        environment: <String, String>{'APPIMAGE': link.path},
        paths: p,
      )!;
      expect(running.isInstalledCopy, isTrue);
      expect(shouldPromptAppImageInstall(running, dismissed: false), isFalse);

      final floating = touch(
        '${temp.path}/Downloads/UpgradeAll-x86_64.AppImage',
      );
      final loose = RunningAppImage.detect(
        isLinux: true,
        environment: <String, String>{'APPIMAGE': floating.path},
        paths: p,
      )!;
      expect(loose.isInstalledCopy, isFalse);
      expect(shouldPromptAppImageInstall(loose, dismissed: false), isTrue);
      expect(shouldPromptAppImageInstall(loose, dismissed: true), isFalse);
      expect(shouldPromptAppImageInstall(null, dismissed: false), isFalse);
      // Updates always replace the running AppImage, even when an
      // installed copy exists elsewhere.
      expect(loose.updateTarget, floating.path);
    });

    test('without an installed copy updates replace the running file', () {
      final floating = touch('${temp.path}/Downloads/upa.AppImage');
      final running = RunningAppImage(path: floating.path, paths: paths());
      expect(running.updateTarget, floating.path);
    });
  });

  group('paths', () {
    test('use the XDG data home and architecture asset name', () {
      final p = paths(arch: 'aarch64');
      expect(
        p.installedAppImage,
        '${temp.path}/data/upgradeall/UpgradeAll-aarch64.AppImage',
      );
      expect(
        p.desktopEntry,
        '${temp.path}/data/applications/net.xzos.upgradeall.desktop',
      );
      expect(
        p.icon,
        '${temp.path}/data/icons/hicolor/192x192/apps/net.xzos.upgradeall.png',
      );
      expect(appImageArchName(), anyOf('x86_64', 'aarch64', isNotEmpty));
    });
  });

  group('desktop entry', () {
    test('points Exec and TryExec at the installed AppImage', () {
      final entry = buildInstalledDesktopEntry(
        '/home/xz/.local/share/upgradeall/UpgradeAll-x86_64.AppImage',
      );
      expect(entry, startsWith('[Desktop Entry]\n'));
      expect(
        entry,
        contains(
          'Exec="/home/xz/.local/share/upgradeall/UpgradeAll-x86_64.AppImage"\n',
        ),
      );
      expect(
        entry,
        contains(
          'TryExec="/home/xz/.local/share/upgradeall/UpgradeAll-x86_64.AppImage"\n',
        ),
      );
      expect(entry, contains('Icon=net.xzos.upgradeall\n'));
      expect(entry, contains('Type=Application\n'));
    });

    test('escapes reserved characters and field codes', () {
      expect(quoteDesktopExecArgument('/a b/x.AppImage'), '"/a b/x.AppImage"');
      expect(quoteDesktopExecArgument(r'/a$b/x'), r'"/a\$b/x"');
      expect(quoteDesktopExecArgument('/a%b/x'), '"/a%%b/x"');
    });
  });

  group('install and uninstall', () {
    test('copies the AppImage, writes the desktop entry and icon', () async {
      final icon = File(
        'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png',
      ).absolute;
      expect(icon.existsSync(), isTrue);
      final floating = File(
        '${temp.path}/Downloads/UpgradeAll-x86_64.AppImage',
      );
      floating.parent.createSync(recursive: true);
      floating.writeAsStringSync(
        [
          '#!/bin/sh',
          'set -eu',
          r'test "$1" = "--appimage-extract"',
          'mkdir -p squashfs-root',
          "cp '${icon.path}' \"squashfs-root/\$2\"",
        ].join('\n'),
      );
      await Process.run('chmod', <String>['755', floating.path]);
      final p = paths();
      final running = RunningAppImage(path: floating.path, paths: p);
      final calls = <String>[];
      final result = await installRunningAppImage(
        running,
        runProcess: (exe, args, {workingDirectory}) async {
          calls.add(exe);
          return Process.run(exe, args, workingDirectory: workingDirectory);
        },
      );
      expect(result.installedPath, p.installedAppImage);
      expect(File(p.installedAppImage).existsSync(), isTrue);
      expect(floating.existsSync(), isTrue, reason: 'original is kept');
      expect(File(p.installedAppImage).statSync().mode & 0x40, isNot(0));
      expect(
        File(p.desktopEntry).readAsStringSync(),
        buildInstalledDesktopEntry(p.installedAppImage),
      );
      expect(result.iconInstalled, isTrue);
      expect(File(p.icon).readAsBytesSync(), icon.readAsBytesSync());

      await uninstallInstalledAppImage(p);
      expect(File(p.installedAppImage).existsSync(), isFalse);
      expect(File(p.desktopEntry).existsSync(), isFalse);
      expect(File(p.icon).existsSync(), isFalse);
      expect(floating.existsSync(), isTrue);
    });
  });

  group('self-update replacement', () {
    test('replaces the target with the verified download', () async {
      final target = touch('${temp.path}/apps/UpgradeAll-x86_64.AppImage');
      final download = File('${temp.path}/cache/new.AppImage')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('new version');
      final sha = (await Process.run('sha256sum', <String>[
        download.path,
      ])).stdout.toString().split(' ').first;
      final outcome = await replaceAppImage(
        downloadedPath: download.path,
        target: target.path,
        expectedSha256: sha,
      );
      expect(outcome, AppImageReplaceOutcome.replaced);
      expect(target.readAsStringSync(), 'new version');
      expect(target.statSync().mode & 0x40, isNot(0));
      expect(Directory('${temp.path}/apps').listSync().length, 1);
    });

    test('rejects a download whose SHA-256 does not match', () async {
      final target = touch('${temp.path}/apps/UpgradeAll-x86_64.AppImage');
      final download = File('${temp.path}/cache/new.AppImage')
        ..parent.createSync(recursive: true)
        ..writeAsStringSync('tampered');
      final outcome = await replaceAppImage(
        downloadedPath: download.path,
        target: target.path,
        expectedSha256: 'a' * 64,
      );
      expect(outcome, AppImageReplaceOutcome.verificationFailed);
      expect(target.readAsStringSync(), 'appimage');
    });

    test('reports a read-only directory without replacing', () async {
      final target = touch('${temp.path}/ro/UpgradeAll-x86_64.AppImage');
      final download = File('${temp.path}/new.AppImage')
        ..writeAsStringSync('new');
      await Process.run('chmod', <String>['555', '${temp.path}/ro']);
      try {
        final outcome = await replaceAppImage(
          downloadedPath: download.path,
          target: target.path,
        );
        expect(outcome, AppImageReplaceOutcome.notWritable);
        expect(target.readAsStringSync(), 'appimage');
      } finally {
        await Process.run('chmod', <String>['755', '${temp.path}/ro']);
      }
    });
  });

  group('self-tracking package', () {
    test('script is the unified cross-platform UpgradeAll rule', () {
      final script = selfTrackingScript();
      expect(script, startsWith('#!/bin/upa-lua v1\n'));
      expect(script, contains('owner = "DUpdateSystem"'));
      expect(script, contains('repo = "UpgradeAll"'));
      expect(script, contains(r'x86_64 = "^UpgradeAll-x86_64[.]AppImage$"'));
      expect(script, contains(r'aarch64 = "^UpgradeAll-aarch64[.]AppImage$"'));
      expect(script, contains('windows = {'));
      expect(script, contains('macos = {'));
      expect(jsonDecode(selfTrackingMetadata()), isA<Map<String, Object?>>());
    });
  });

  group("don't ask again", () {
    test('persists across launches in the desktop appearance file', () async {
      final file = File('${temp.path}/appearance.json');
      final settings = LinuxAppSettings(file: file);
      await settings.restore();
      expect(settings.appImageInstallPromptDismissed, isFalse);
      settings.dismissAppImageInstallPrompt();
      await Future<void>.delayed(Duration.zero);
      final next = LinuxAppSettings(file: file);
      await next.restore();
      expect(next.appImageInstallPromptDismissed, isTrue);
    });

    testWidgets('choosing Don\'t ask again stores the choice', (tester) async {
      final floating = touch(
        '${temp.path}/Downloads/UpgradeAll-x86_64.AppImage',
      );
      final running = RunningAppImage(path: floating.path, paths: paths());
      final settings = AppSettings();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppSettingsScope(
            settings: settings,
            child: AppImageSelfHost(
              detect: () => running,
              child: const Scaffold(body: SizedBox()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Install UpgradeAll?'), findsOneWidget);
      expect(find.text('Install'), findsOneWidget);
      expect(find.text('Not now'), findsOneWidget);
      await tester.tap(find.text("Don't ask again"));
      await tester.pumpAndSettle();
      expect(settings.appImageInstallPromptDismissed, isTrue);
      expect(find.text('Install UpgradeAll?'), findsNothing);
    });
  });
}
