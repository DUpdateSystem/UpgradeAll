import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/appimage_rpc.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/linux/appimage_self.dart';
import 'package:upgradeall/linux/appimage_self_ui.dart';
import 'package:upgradeall/shared/self_install_guard.dart';
import 'package:upgradeall/shared/self_install_policy.dart';
import 'package:upgradeall/shared/self_tracking.dart';
import 'package:upgradeall/windows/windows_self.dart';
import 'package:upgradeall/windows/windows_self_ui.dart';

void main() {
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('upa-self-unify-test-');
    debugSelfInstallDisabledOverride = null;
    debugRunningSelfPathsOverride = null;
    debugGetterDirectoryOverride = null;
  });

  tearDown(() {
    debugSelfInstallDisabledOverride = null;
    debugRunningSelfPathsOverride = null;
    debugGetterDirectoryOverride = null;
    if (temp.existsSync()) temp.deleteSync(recursive: true);
  });

  File touch(String path, [String contents = 'appimage']) {
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(contents);
    return file;
  }

  group('unified self-tracking rule', () {
    test('one cross-platform rule covers every desktop platform', () {
      final script = selfTrackingScript();
      expect(script, startsWith('#!/bin/upa-lua v1\n'));
      for (final platform in <String>['android', 'linux', 'macos', 'windows']) {
        expect(script, contains('$platform = {'), reason: platform);
      }
      expect(script, contains(r'^UpgradeAll-x86_64[.]AppImage$'));
      expect(script, contains(r'^UpgradeAll-windows-arm64[.]exe$'));
      expect(script, contains(r'^UpgradeAll-macos-arm64[.]dmg$'));
      final metadata = selfTrackingMetadata();
      expect(
        metadata,
        contains('"platforms": ["android", "linux", "macos", "windows"]'),
      );
      expect(selfTrackingPackageId, 'generic/upgradeall');
      expect(appImageSelfPackageId, selfTrackingPackageId);
      expect(windowsSelfPackageId, selfTrackingPackageId);
    });
  });

  group('running-path self-update', () {
    test('AppImage updateTarget is always the running APPIMAGE', () {
      final paths = AppImageInstallPaths(
        dataHome: '${temp.path}/data',
        arch: 'x86_64',
      );
      touch(paths.installedAppImage);
      final floating = touch('${temp.path}/Downloads/UpgradeAll.AppImage');
      final loose = RunningAppImage(path: floating.path, paths: paths);
      expect(paths.isInstalled, isTrue);
      expect(loose.updateTarget, floating.path);
      expect(loose.updateTarget, isNot(paths.installedAppImage));

      final installed = RunningAppImage(
        path: paths.installedAppImage,
        paths: paths,
      );
      expect(installed.updateTarget, paths.installedAppImage);
    });

    test(
      'Windows silent installer targets the running executable directory',
      () async {
        List<String>? args;
        await scheduleSilentInstaller(
          r'C:\Temp\UpgradeAll-windows-x86_64.exe',
          executablePath: r'D:\Portable Apps\UpgradeAll\upgradeall.exe',
          startDetached: (exe, a) async => args = a,
        );
        final script = args!.last;
        expect(script, contains(r"'/DIR=D:\Portable Apps\UpgradeAll'"));
        expect(script, isNot(contains('Programs\\UpgradeAll')));
        expect(
          windowsSilentInstallerArgs(installDir: r'E:\Apps\UA'),
          contains(r'/DIR=E:\Apps\UA'),
        );
      },
    );
  });

  group('UPGRADEALL_DISABLE_SELF_INSTALL parsing', () {
    test('accepts 1/true/yes case-insensitively', () {
      for (final v in <String>['1', 'true', 'TRUE', 'Yes', ' yes ', 'True']) {
        expect(parseDisableSelfInstall(v), isTrue, reason: v);
      }
      for (final v in <String?>[null, '', '0', 'false', 'no', 'on', '2']) {
        expect(parseDisableSelfInstall(v), isFalse, reason: '$v');
      }
    });
  });

  group('path-bound self detection', () {
    test('resolves symlinks and ignores the entry name', () {
      final running = touch('${temp.path}/Apps/upgradeall-sys.AppImage');
      final link = Link('${temp.path}/links/whatever.AppImage');
      link.parent.createSync(recursive: true);
      link.createSync(running.path);
      final other = touch('${temp.path}/Apps/Other.AppImage');
      final runningPaths = <String>[running.path];
      expect(
        isRunningSelfPath(running.path, runningPaths: runningPaths),
        isTrue,
      );
      expect(isRunningSelfPath(link.path, runningPaths: runningPaths), isTrue);
      expect(
        isRunningSelfPath(other.path, runningPaths: runningPaths),
        isFalse,
      );
      expect(isRunningSelfPath(null, runningPaths: runningPaths), isFalse);
    });

    test('Windows comparison ignores case and separator style', () {
      expect(
        sameCanonicalPath(
          r'C:\Users\Me\UpgradeAll\upgradeall.exe',
          'c:/users/me/upgradeall/UpgradeAll.exe',
          windows: true,
        ),
        isTrue,
      );
      expect(
        sameCanonicalPath('/a/UpgradeAll', '/a/upgradeall', windows: false),
        isFalse,
      );
    });

    test('running paths come from APPIMAGE on Linux', () {
      expect(
        runningSelfPaths(
          isLinux: true,
          isWindows: false,
          isMacOS: false,
          environment: <String, String>{'APPIMAGE': '/opt/ua.AppImage'},
        ),
        <String>['/opt/ua.AppImage'],
      );
      expect(
        runningSelfPaths(
          isLinux: true,
          isWindows: false,
          isMacOS: false,
          environment: const <String, String>{},
        ),
        isEmpty,
      );
      expect(
        runningSelfPaths(
          isLinux: false,
          isWindows: true,
          isMacOS: false,
          executablePath: r'C:\UA\upgradeall.exe',
        ),
        <String>[r'C:\UA\upgradeall.exe', r'C:\UA'],
      );
    });

    test('renamed local package upgradeall-sys is recognized as self', () async {
      final getterDir = '${temp.path}/getter';
      final dir = Directory('$getterDir/repo/local/generic/upgradeall-sys')
        ..createSync(recursive: true);
      File('${dir.path}/9999.lua').writeAsStringSync(selfTrackingScript());
      final other = Directory('$getterDir/repo/local/generic/firefox')
        ..createSync(recursive: true);
      File('${other.path}/9999.lua').writeAsStringSync(
        'local github_releases = require("luaclass.github_releases")\n'
        'return github_releases.package { owner = "mozilla", repo = "firefox" }\n',
      );
      final ids = await localSelfReleasePackageIds(getterDirectory: getterDir);
      expect(ids, contains('generic/upgradeall-sys'));
      expect(ids, isNot(contains('generic/firefox')));

      final running = touch('${temp.path}/run/UpgradeAll.AppImage');
      final resolver = SelfPackageResolver(
        localSelfPackages: () =>
            localSelfReleasePackageIds(getterDirectory: getterDir),
        runningPaths: <String>[running.path],
      );
      expect(
        await resolver.packageTargetsSelf('generic/upgradeall-sys'),
        isTrue,
      );
      expect(await resolver.packageTargetsSelf('generic/upgradeall'), isTrue);
      expect(await resolver.packageTargetsSelf('generic/firefox'), isFalse);

      debugSelfInstallDisabledOverride = true;
      expect(
        await resolver.packageSelfActionDisabled('generic/upgradeall-sys'),
        isTrue,
      );
      debugSelfInstallDisabledOverride = false;
      expect(
        await resolver.packageSelfActionDisabled('generic/upgradeall-sys'),
        isFalse,
      );
    });

    test('generic AppImage bound to a package via symlink is self', () async {
      final running = touch('${temp.path}/run/UpgradeAll.AppImage');
      final link = Link('${temp.path}/tracked/upgradeall-sys.AppImage');
      link.parent.createSync(recursive: true);
      link.createSync(running.path);
      final entries = <AppImageEntry>[
        AppImageEntry(
          path: link.path,
          fileName: 'upgradeall-sys.AppImage',
          binding: const AppImageBinding(<String, Object?>{
            'kind': 'package',
            'package_id': 'generic/my-renamed-entry',
          }),
        ),
      ];
      final ids = packageIdsBoundToRunningSelf(
        entries,
        runningPaths: <String>[running.path],
      );
      expect(ids, <String>{'generic/my-renamed-entry'});
      final resolver = SelfPackageResolver(
        listAppImages: () async => entries,
        localSelfPackages: () async => <String>{},
        runningPaths: <String>[running.path],
      );
      expect(
        await resolver.packageTargetsSelf('generic/my-renamed-entry'),
        isTrue,
      );
    });
  });

  group('guards', () {
    test('replaceAppImage refuses to overwrite the running AppImage', () async {
      final running = touch('${temp.path}/run/UpgradeAll.AppImage', 'old');
      final download = touch('${temp.path}/new.AppImage', 'new');
      debugRunningSelfPathsOverride = () => <String>[running.path];
      debugSelfInstallDisabledOverride = true;
      await expectLater(
        replaceAppImage(downloadedPath: download.path, target: running.path),
        throwsA(isA<SelfInstallDisabledException>()),
      );
      expect(running.readAsStringSync(), 'old');

      // Other AppImages can still be replaced.
      final other = touch('${temp.path}/run/Other.AppImage', 'old');
      expect(
        await replaceAppImage(
          downloadedPath: download.path,
          target: other.path,
        ),
        AppImageReplaceOutcome.replaced,
      );

      // Without the variable, self-replacement still works.
      debugSelfInstallDisabledOverride = false;
      expect(
        await replaceAppImage(
          downloadedPath: download.path,
          target: running.path,
        ),
        AppImageReplaceOutcome.replaced,
      );
      expect(running.readAsStringSync(), 'new');
    });

    test('installRunningAppImage refuses when disabled', () async {
      final floating = touch('${temp.path}/Downloads/UpgradeAll.AppImage');
      final running = RunningAppImage(
        path: floating.path,
        paths: AppImageInstallPaths(
          dataHome: '${temp.path}/data',
          arch: 'x86_64',
        ),
      );
      debugSelfInstallDisabledOverride = true;
      await expectLater(
        installRunningAppImage(running),
        throwsA(isA<SelfInstallDisabledException>()),
      );
      expect(running.paths.isInstalled, isFalse);
    });

    test(
      'scheduleSilentInstaller refuses self-install when disabled',
      () async {
        var started = false;
        debugSelfInstallDisabledOverride = true;
        expect(
          () => scheduleSilentInstaller(
            r'C:\Temp\setup.exe',
            startDetached: (exe, a) async => started = true,
          ),
          throwsA(isA<SelfInstallDisabledException>()),
        );
        // A different target directory is not this process, so it may run.
        await scheduleSilentInstaller(
          r'C:\Temp\setup.exe',
          executablePath: r'Z:\elsewhere\upgradeall.exe',
          startDetached: (exe, a) async => started = true,
        );
        expect(started, isTrue);
      },
    );
  });

  group('startup prompt', () {
    test('suppressed when self-install is disabled', () {
      final floating = touch('${temp.path}/Downloads/UpgradeAll.AppImage');
      final loose = RunningAppImage(
        path: floating.path,
        paths: AppImageInstallPaths(
          dataHome: '${temp.path}/data',
          arch: 'x86_64',
        ),
      );
      expect(shouldPromptAppImageInstall(loose, dismissed: false), isTrue);
      expect(
        shouldPromptAppImageInstall(
          loose,
          dismissed: false,
          selfInstallDisabled: true,
        ),
        isFalse,
      );
      final win = RunningWindowsApp(
        executablePath: r'D:\Portable\UpgradeAll\upgradeall.exe',
        installRecord: null,
        defaultInstallDir: r'C:\Users\me\AppData\Local\Programs\UpgradeAll',
      );
      expect(shouldPromptWindowsInstall(win, dismissed: false), isTrue);
      expect(
        shouldPromptWindowsInstall(
          win,
          dismissed: false,
          selfInstallDisabled: true,
        ),
        isFalse,
      );
    });

    testWidgets('AppImage host shows no install prompt when disabled', (
      tester,
    ) async {
      final floating = touch('${temp.path}/Downloads/UpgradeAll.AppImage');
      final running = RunningAppImage(
        path: floating.path,
        paths: AppImageInstallPaths(
          dataHome: '${temp.path}/data',
          arch: 'x86_64',
        ),
      );
      debugSelfInstallDisabledOverride = true;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppSettingsScope(
            settings: AppSettings(),
            child: AppImageSelfHost(
              detect: () => running,
              child: const Scaffold(body: SizedBox()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('appimage-install-prompt')),
        findsNothing,
      );
    });
  });

  group('disabled buttons', () {
    Widget app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

    testWidgets('self AppImage update button is greyed out with tooltip', (
      tester,
    ) async {
      final running = touch('${temp.path}/run/UpgradeAll.AppImage');
      final link = Link('${temp.path}/tracked/upgradeall-sys.AppImage');
      link.parent.createSync(recursive: true);
      link.createSync(running.path);
      debugRunningSelfPathsOverride = () => <String>[running.path];
      debugSelfInstallDisabledOverride = true;
      var pressed = 0;
      await tester.pumpWidget(
        app(
          SelfInstallActionGuard(
            targetPath: link.path,
            builder: (context, disabled, tooltip) => selfInstallTooltip(
              disabled: disabled,
              tooltip: tooltip,
              child: FilledButton(
                onPressed: disabled ? null : () => pressed++,
                child: const Text('Update'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(
        find.byTooltip(
          'Managed by an external package manager; self-install is disabled',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Update'));
      expect(pressed, 0);
    });

    testWidgets('other AppImages and disabled=false keep the button enabled', (
      tester,
    ) async {
      final running = touch('${temp.path}/run/UpgradeAll.AppImage');
      final other = touch('${temp.path}/run/Other.AppImage');
      debugRunningSelfPathsOverride = () => <String>[running.path];
      debugSelfInstallDisabledOverride = true;
      Widget button(String path) => SelfInstallActionGuard(
        targetPath: path,
        builder: (context, disabled, tooltip) =>
            FilledButton(onPressed: disabled ? null : () {}, child: Text(path)),
      );
      await tester.pumpWidget(
        app(
          Column(children: <Widget>[button(other.path), button(running.path)]),
        ),
      );
      await tester.pumpAndSettle();
      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons[0].onPressed, isNotNull);
      expect(buttons[1].onPressed, isNull);

      debugSelfInstallDisabledOverride = false;
      await tester.pumpWidget(app(Container(child: button(running.path))));
      await tester.pumpAndSettle();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNotNull,
      );
    });
  });

  test('tooltip is localized in all 16 locales', () async {
    final locales = AppLocalizations.supportedLocales;
    expect(locales, hasLength(16));
    final seen = <String>{};
    for (final locale in locales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(l10n.selfInstallManagedExternally.trim(), isNotEmpty);
      seen.add(l10n.selfInstallManagedExternally);
    }
    // Translated, not copied from English everywhere.
    expect(seen.length, greaterThan(10));
  });
}
