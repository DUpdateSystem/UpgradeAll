import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/legacy_migration_platform.dart';
import 'package:upgradeall/main.dart';

Future<void> openShellDestination(WidgetTester tester, Key key) async {
  if (key == AppKeys.openApps || key == AppKeys.openDownloads) {
    await tester.pumpAndSettle();
    return;
  }
  if (key == AppKeys.openRepositories) {
    await tester.tap(find.byKey(AppKeys.openDiscover).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSources));
    await tester.pumpAndSettle();
    return;
  }
  await tester.tap(
    find.descendant(
      of: find.byKey(AppKeys.shellNavigation),
      matching: find.byKey(key),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openSettings(WidgetTester tester) async {
  await tester.tap(find.byKey(AppKeys.openSettings).first);
  await tester.pumpAndSettle();
}

Future<void> scrollToKey(WidgetTester tester, Key key) async {
  final target = find.byKey(key);
  final scrollable = find.byType(Scrollable).last;
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(target, 300, scrollable: scrollable);
  }
  await Scrollable.ensureVisible(tester.element(target), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> openViaSettings(WidgetTester tester, Key key) async {
  await openSettings(tester);
  await scrollToKey(tester, key);
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
}

Future<void> openAutogenViaSources(WidgetTester tester) async {
  await openShellDestination(tester, AppKeys.openRepositories);
  await scrollToKey(tester, AppKeys.openInstalledAutogen);
  await tester.tap(find.byKey(AppKeys.openInstalledAutogen));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('fresh launch exposes home route and getter state', (
    tester,
  ) async {
    await tester.pumpWidget(const UpgradeAllApp());
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.libraryStatusBar), findsOneWidget);
    expect(find.byKey(AppKeys.openDiscover), findsOneWidget);
  });

  testWidgets(
    'fresh-install setup renders Getter categories, applies selection, and reloads Home',
    (tester) async {
      final getter = _FreshInstallSetupGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.openFreshInstallSetup), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.openFreshInstallSetup));
      await tester.pumpAndSettle();

      expect(find.text('F-Droid'), findsAtLeastNWidgets(2));
      expect(find.text('Installed on this device'), findsOneWidget);
      expect(find.text('Using stale F-Droid catalog'), findsOneWidget);
      await tester.tap(
        find.byKey(
          AppKeys.setupCandidate('android/f-droid/app/org.fdroid.fdroid'),
        ),
      );
      await tester.pump();
      await tester.ensureVisible(find.byKey(AppKeys.applyFreshInstallSetup));
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.applyFreshInstallSetup));
      await tester.pumpAndSettle();

      expect(getter.acceptedPackageIds, <String>[
        'android/f-droid/app/org.fdroid.fdroid',
      ]);
      expect(getter.appliedPreview, 'opaque-preview-1');
      expect(getter.snapshotLoads, 2);
      expect(find.byKey(AppKeys.openFreshInstallSetup), findsNothing);
    },
  );

  testWidgets('ready startup does not show fresh-install setup CTA', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _StartupFactsGetterAdapter()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.openFreshInstallSetup), findsNothing);
  });

  testWidgets('getter facts render on home, apps, and app detail', (
    tester,
  ) async {
    const getter = _StartupFactsGetterAdapter();
    await tester.pumpWidget(const UpgradeAllApp(getter: getter));
    await tester.pumpAndSettle();

    expect(find.text('1 update available'), findsOneWidget);

    await openShellDestination(tester, AppKeys.openApps);
    await tester.pumpAndSettle();
    expect(find.text('2.0 → 3.0'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.appRow('android/app/com.example')));
    await tester.pumpAndSettle();
    expect(find.text('2.0'), findsWidgets);
    expect(find.text('3.0'), findsWidgets);
    expect(find.text('Update available'), findsWidgets);
    expect(find.text('Cache miss'), findsOneWidget);
  });

  testWidgets('startup diagnostics render once on home', (tester) async {
    const getter = _StartupDiagnosticGetterAdapter();
    await tester.pumpWidget(const UpgradeAllApp(getter: getter));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey<String>('state.startup_diagnostics')),
      200,
      scrollable: find
          .descendant(
            of: find.byKey(AppKeys.appsList),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      find.byKey(const ValueKey<String>('state.startup_diagnostics')),
      findsOneWidget,
    );
    expect(find.text('One package could not be inspected'), findsOneWidget);
  });

  testWidgets('app list and detail routes use stable keys', (tester) async {
    await tester.pumpWidget(const UpgradeAllApp());

    await openShellDestination(tester, AppKeys.openApps);
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.appsList), findsOneWidget);
    expect(
      find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')),
        matching: find.textContaining('Network'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
    expect(find.text('android/org.fdroid.fdroid'), findsOneWidget);
    expect(find.text('1.20.0'), findsWidgets);
    expect(find.text('1.20.0'), findsWidgets);
    expect(find.text('Network access required'), findsOneWidget);
  });

  testWidgets('app detail submits getter-issued update action to runtime', (
    tester,
  ) async {
    final getter = _UpdateCheckRecordingGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));

    await openShellDestination(tester, AppKeys.openApps);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppKeys.checkPackageUpdate('android/org.fdroid.fdroid')),
    );
    await tester.pumpAndSettle();

    expect(getter.checkedPackageId, 'android/org.fdroid.fdroid');
    expect(getter.checkedInstalledVersion, '1.20.0');
    expect(getter.submittedActionId, isNull);
        expect(
      find.byKey(AppKeys.downloadPackageUpdate('android/org.fdroid.fdroid')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(AppKeys.downloadPackageUpdate('android/org.fdroid.fdroid')),
    );
    await tester.pumpAndSettle();

    expect(getter.submittedActionId, 'action-from-getter');
    expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    expect(
      find.byKey(AppKeys.downloadTaskRow('task-from-action')),
      findsOneWidget,
    );
  });

  testWidgets('app detail reports update checks without runtime action', (
    tester,
  ) async {
    await tester.pumpWidget(
      UpgradeAllApp(getter: _NoUpdateActionGetterAdapter()),
    );

    await openShellDestination(tester, AppKeys.openApps);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AppKeys.checkPackageUpdate('android/org.fdroid.fdroid')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appDetailRoute), findsOneWidget);
    expect(find.byKey(AppKeys.updateCheckStatus), findsOneWidget);
    expect(find.text('Already up to date'), findsOneWidget);
      });

  testWidgets('repository route lists priority ordered repository IDs', (
    tester,
  ) async {
    await tester.pumpWidget(const UpgradeAllApp());

    await openShellDestination(tester, AppKeys.openRepositories);
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.repositoriesRoute), findsOneWidget);
    expect(find.byKey(AppKeys.repositoriesList), findsOneWidget);
    expect(find.byKey(AppKeys.repoRow('local')), findsOneWidget);
    expect(find.byKey(AppKeys.repoRow('official')), findsOneWidget);
    expect(find.byKey(AppKeys.repoRow('autogen')), findsOneWidget);
  });

  testWidgets('downloads route renders runtime task snapshots read-only', (
    tester,
  ) async {
    await tester.pumpWidget(const UpgradeAllApp());

    await openShellDestination(tester, AppKeys.openDownloads);
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.libraryInProgressSection), findsOneWidget);
    expect(find.byKey(AppKeys.downloadTaskRow('task-1')), findsOneWidget);
    expect(find.text('Queued'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('downloads route refreshes after runtime notification', (
    tester,
  ) async {
    final getter = _NotificationRefreshingGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));

    await openShellDestination(tester, AppKeys.openDownloads);
    await tester.pumpAndSettle();
    expect(find.text('Queued'), findsOneWidget);

    getter.emitRunningTaskNotification();
    // The running task shows an indeterminate spinner; pump fixed frames.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Downloading'), findsOneWidget);
    expect(getter.listCallCount, 2);
  });

  testWidgets('downloads route renders getter-owned downloaded file metadata', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _DownloadedTaskGetterAdapter()),
    );

    await openShellDestination(tester, AppKeys.openDownloads);
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Recent'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(AppKeys.downloadTaskRow('task-downloaded')),
      findsOneWidget,
    );
    expect(find.textContaining('app.apk'), findsOneWidget);
  });

  testWidgets('downloads route exposes getter empty task state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _NoTaskGetterAdapter()),
    );

    await openShellDestination(tester, AppKeys.openDownloads);
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.libraryInProgressSection), findsNothing);
  });

  group('Android startup migration', () {
    const channel = MethodChannel('net.xzos.upgradeall/legacy_migration');
    const appearance = MethodChannel('net.xzos.upgradeall/appearance');
    const window = MethodChannel('net.xzos.upgradeall/window');
    late Map<String, Object?> saved;
    late List<String> appearanceCalls;
    const prepared = {'found': true, 'database_path': '/private/room.db'};
    const absent = {'found': false};
    late _MigrationGetterAdapter getter;
    late UpgradeAllApp app;
    late Future<Object?> Function() prepare;
    late int preparations;

    setUp(() {
      getter = _MigrationGetterAdapter();
      app = UpgradeAllApp(
        getter: getter,
        legacyMigrationPlatform: const MethodChannelLegacyMigrationPlatform(),
      );
      preparations = 0;
      prepare = () async => prepared;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) {
        expect(call.method, 'prepareLegacyRoomImport');
        preparations++;
        return prepare();
      });
      messenger.setMockMethodCallHandler(window, (call) async {
        expect(call.method, 'isScreenRound');
        return false;
      });
      saved = {};
      appearanceCalls = [];
      messenger.setMockMethodCallHandler(appearance, (call) async {
        appearanceCalls.add(call.method);
        if (call.method == 'read') return saved;
        expect(call.method, 'save');
        saved.addAll((call.arguments as Map).cast<String, Object?>());
        return null;
      });
    });

    testWidgets('appearance loads after import and changes survive relaunch', (
      tester,
    ) async {
      final preparing = Completer<Object?>();
      final importing = Completer<void>();
      prepare = () => preparing.future;
      getter.importDelay = importing.future;
      await tester.pumpWidget(app);
      expect(preparations, 1);
      expect(appearanceCalls, isEmpty);

      preparing.complete(prepared);
      await tester.pump();
      expect(getter.imports, 1);
      expect(appearanceCalls, isEmpty);
      saved['themeMode'] = 'dark';
      importing.complete();
      await tester.pumpAndSettle();
      expect(appearanceCalls, ['read']);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      await tester.tap(find.widgetWithText(TextButton, 'Close'));
      await tester.pumpAndSettle();
      await openSettings(tester);
      await tester.tap(
        find.descendant(
          of: find.byKey(AppKeys.themeModeTile),
          matching: find.text('Light'),
        ),
      );
      await tester.pumpAndSettle();
      expect(appearanceCalls, ['read', 'save']);
      expect(saved['themeMode'], 'light');

      await tester.pumpWidget(const SizedBox.shrink());
      prepare = () async => absent;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(appearanceCalls, ['read', 'save', 'read']);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.light,
      );
    });

    testWidgets('an upgrade restores tracking before the first Home snapshot', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 240);
      addTearDown(tester.view.reset);
      final importing = Completer<void>();
      getter.importDelay = importing.future;
      await tester.pumpWidget(app);
      await tester.pump();
      expect(getter.importedDatabasePath, '/private/room.db');
      expect(getter.snapshotLoads, 0);
      expect(find.byKey(AppKeys.appsRoute), findsNothing);

      importing.complete();
      await tester.pumpAndSettle();
      expect(getter.snapshotLoads, 1);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
      expect(find.byKey(AppKeys.migrationImported), findsOneWidget);
      expect(find.textContaining('Skipped invalid row'), findsOneWidget);
      expect(find.textContaining('WebDAV password'), findsOneWidget);
      expect(find.textContaining('/private/room.db'), findsNothing);
      expect(
        find.textContaining(
          'No app information found for android/org.fdroid.fdroid',
        ),
        findsOneWidget,
      );
      final close = find.widgetWithText(TextButton, 'Close');
      await tester.ensureVisible(close);
      expect(close.hitTestable(), findsOneWidget);
      await tester.tap(close);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')),
        200,
        scrollable: find
            .descendant(
              of: find.byKey(AppKeys.appsList),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        find.byKey(AppKeys.appRow('android/org.fdroid.fdroid')),
        findsOneWidget,
      );
      expect(find.byKey(AppKeys.migrationImported), findsNothing);
      expect(preparations, 1);
    });

    testWidgets('a fresh install opens Home without an import prompt', (
      tester,
    ) async {
      prepare = () async => absent;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(preparations, 1);
      expect(appearanceCalls, ['read']);
      expect(getter.importedDatabasePath, isNull);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
      expect(find.byKey(AppKeys.migrationRoute), findsNothing);
      expect(find.byKey(AppKeys.migrationImported), findsNothing);
      expect(find.textContaining('WebDAV password'), findsNothing);
    });

    testWidgets('a failed import can retry with a new copy before Home opens', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(240, 160);
      addTearDown(tester.view.reset);
      getter.failImport = true;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.migrationError), findsOneWidget);
      expect(find.textContaining('Cannot read copy'), findsOneWidget);
      expect(appearanceCalls, isEmpty);
      expect(getter.snapshotLoads, 0);

      getter.failImport = false;
      prepare = () async => {'found': true, 'database_path': '/private/new.db'};
      final retry = find.byKey(AppKeys.startLegacyMigration);
      await tester.ensureVisible(retry);
      await tester.pump();
      expect(retry.hitTestable(), findsOneWidget);
      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(appearanceCalls, ['read']);
      expect(getter.importedDatabasePath, '/private/new.db');
      expect(find.byKey(AppKeys.migrationError), findsNothing);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    });

    testWidgets('a broken preparation response is not a fresh install', (
      tester,
    ) async {
      prepare = () async => {'found': true, 'database_path': null};
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.migrationError), findsOneWidget);
      expect(getter.snapshotLoads, 0);
      expect(appearanceCalls, isEmpty);
      expect(getter.importedDatabasePath, isNull);
    });

    testWidgets('relaunch does not repeat a completed import or its notice', (
      tester,
    ) async {
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.migrationImported), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      saved['locale'] = 'zh';
      prepare = () async => absent;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(preparations, 2);
      expect(getter.imports, 1);
      expect(find.byKey(AppKeys.migrationImported), findsNothing);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
      expect(find.textContaining('WebDAV 密码'), findsNothing);

      await openViaSettings(tester, AppKeys.openMigration);
      expect(find.textContaining('WebDAV 密码'), findsOneWidget);
      expect(find.textContaining('提示：Skipped invalid row'), findsOneWidget);
      expect(find.textContaining('/private/room.db'), findsNothing);
      expect(getter.imports, 1);
    });

    testWidgets('an already imported result opens Home without a notice', (
      tester,
    ) async {
      getter.alreadyImported = true;
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(getter.imports, 1);
      expect(find.byKey(AppKeys.migrationImported), findsNothing);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    });

    testWidgets('closing during preparation still consumes the private copy', (
      tester,
    ) async {
      final pending = Completer<Object?>();
      prepare = () => pending.future;
      await tester.pumpWidget(app);
      await tester.pumpWidget(const SizedBox.shrink());
      pending.complete(prepared);
      await tester.pumpAndSettle();
      expect(getter.importedDatabasePath, '/private/room.db');
      expect(getter.snapshotLoads, 0);
    });
  });

  testWidgets('migration route imports prepared legacy DB through getter', (
    tester,
  ) async {
    final getter = _MigrationGetterAdapter();
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: getter,
        legacyMigrationPlatform: const _PreparedLegacyMigrationPlatform(
          '/tmp/app_metadata_database.db',
        ),
      ),
    );

    await openViaSettings(tester, AppKeys.openMigration);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.startLegacyMigration));
    await tester.pumpAndSettle();

    expect(getter.importedDatabasePath, '/tmp/app_metadata_database.db');
    expect(getter.snapshotLoads, 2);
    expect(find.byKey(AppKeys.migrationStatus), findsOneWidget);
    expect(find.text('Legacy migration imported 1 records'), findsOneWidget);
    expect(find.byKey(AppKeys.migrationImported), findsOneWidget);
    expect(find.byKey(AppKeys.migrationReportsList), findsOneWidget);
    expect(find.text('Legacy Room database imported'), findsOneWidget);
  });

  testWidgets(
    'migration route reports missing legacy DB from platform adapter',
    (tester) async {
      await tester.pumpWidget(
        const UpgradeAllApp(
          getter: _LegacyMigrationCapableGetterAdapter(),
          legacyMigrationPlatform: _MissingLegacyMigrationPlatform(),
        ),
      );

      await openViaSettings(tester, AppKeys.openMigration);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.startLegacyMigration));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.migrationStatus), findsOneWidget);
      expect(find.text('No legacy Room database found'), findsOneWidget);
      expect(find.byKey(AppKeys.migrationImported), findsNothing);
    },
  );

  testWidgets('installed autogen route previews and applies getter DTOs', (
    tester,
  ) async {
    final getter = _AutogenRecordingGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.installedAutogenRoute), findsOneWidget);
    expect(find.byKey(AppKeys.installedAutogenReady), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.previewInstalledAutogen));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenPreview), findsOneWidget);
    expect(find.byKey(AppKeys.installedAutogenScanStats), findsOneWidget);
    expect(
      find.byKey(
        AppKeys.autogenCandidateRow('android/app/com.example.autogen'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.autogenSkipRow('android/org.fdroid.fdroid')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(AppKeys.applyInstalledAutogen));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenConfirmDialog), findsOneWidget);
    expect(
      find.byKey(
        AppKeys.autogenConfirmCandidateRow('android/app/com.example.autogen'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(AppKeys.confirmInstalledAutogenApply));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenApplied), findsOneWidget);
    expect(
      find.byKey(AppKeys.autogenAppliedRow('android/app/com.example.autogen')),
      findsOneWidget,
    );
    expect(getter.acceptedPackageIds, <String>[
      'android/app/com.example.autogen',
    ]);
  });

  testWidgets(
    'installed autogen route previews and applies GitHub getter DTOs',
    (tester) async {
      final getter = _AutogenRecordingGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));

      await openAutogenViaSources(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.autogenSourceGithub));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(AppKeys.githubAutogenOwnerField),
        'DUpdateSystem',
      );
      await tester.enterText(
        find.byKey(AppKeys.githubAutogenRepoField),
        'UpgradeAll',
      );
      await tester.enterText(
        find.byKey(AppKeys.githubAutogenAndroidPackageField),
        'net.xzos.upgradeall',
      );
      await tester.enterText(
        find.byKey(AppKeys.githubAutogenDisplayNameField),
        'UpgradeAll',
      );
      await tester.tap(find.byKey(AppKeys.previewGithubAutogen));
      await tester.pumpAndSettle();

      expect(getter.githubInput, isNotNull);
      expect(getter.githubInput!.owner, 'DUpdateSystem');
      expect(getter.githubInput!.repo, 'UpgradeAll');
      expect(getter.githubInput!.androidPackage, 'net.xzos.upgradeall');
      expect(getter.githubInput!.displayName, 'UpgradeAll');
      expect(find.byKey(AppKeys.installedAutogenPreview), findsOneWidget);
      final githubCandidate = find.byKey(
        AppKeys.autogenCandidateRow(
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
        ),
      );
      await tester.scrollUntilVisible(
        githubCandidate,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(githubCandidate, findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(AppKeys.applyInstalledAutogen),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.applyInstalledAutogen));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.installedAutogenConfirmDialog), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.confirmInstalledAutogenApply));
      await tester.pumpAndSettle();

      expect(getter.usedGithubApply, isTrue);
      expect(getter.acceptedPackageIds, <String>[
        'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
      ]);
      expect(
        find.byKey(
          AppKeys.autogenAppliedRow(
            'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'installed autogen route previews and applies installed F-Droid getter DTOs',
    (tester) async {
      final getter = _AutogenRecordingGetterAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: getter));

      await openAutogenViaSources(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(AppKeys.previewInstalledFdroidAutogen));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.installedAutogenPreview), findsOneWidget);
      expect(
        find.byKey(
          AppKeys.autogenCandidateRow('android/f-droid/app/org.fdroid.fdroid'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(AppKeys.applyInstalledAutogen));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.installedAutogenConfirmDialog), findsOneWidget);
      expect(find.text('Saved to: Generated from your device'), findsOneWidget);
      expect(
        find.byKey(
          AppKeys.autogenConfirmCandidateRow(
            'android/f-droid/app/org.fdroid.fdroid',
          ),
        ),
        findsOneWidget,
      );
      expect(getter.usedInstalledFdroidApply, isFalse);

      await tester.tap(find.byKey(AppKeys.confirmInstalledAutogenApply));
      await tester.pumpAndSettle();

      expect(getter.usedInstalledFdroidApply, isTrue);
      expect(getter.acceptedPackageIds, <String>[
        'android/f-droid/app/org.fdroid.fdroid',
      ]);
      expect(
        find.byKey(
          AppKeys.autogenAppliedRow('android/f-droid/app/org.fdroid.fdroid'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('installed autogen route refreshes F-Droid catalog cache', (
    tester,
  ) async {
    final getter = _AutogenRecordingGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.refreshDefaultFdroidCatalogCache));
    await tester.pumpAndSettle();

    expect(getter.refreshedFdroidCatalog, isTrue);
    expect(find.byKey(AppKeys.fdroidCatalogRefreshStatus), findsOneWidget);
    expect(
      find.text('F-Droid app list (just updated): 3 apps, 4 versions'),
      findsOneWidget,
    );
    expect(
      find.byKey(AppKeys.fdroidCatalogRefreshDiagnosticRow(0)),
      findsOneWidget,
    );
  });

  testWidgets('installed autogen route renders F-Droid refresh error detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _FdroidRefreshErrorGetterAdapter()),
    );

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.refreshDefaultFdroidCatalogCache));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenError), findsOneWidget);
    expect(find.textContaining('provider.fdroid_catalog.error'), findsNothing);
    expect(
      find.textContaining('bootstrap source parse failed'),
      findsOneWidget,
    );
  });

  testWidgets('installed autogen confirmation cancel does not apply', (
    tester,
  ) async {
    final getter = _AutogenRecordingGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.previewInstalledFdroidAutogen));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.applyInstalledAutogen));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.cancelInstalledAutogenApply));
    await tester.pumpAndSettle();

    expect(getter.usedInstalledFdroidApply, isFalse);
    expect(getter.acceptedPackageIds, isNull);
    expect(find.byKey(AppKeys.installedAutogenApplied), findsNothing);
  });

  testWidgets('installed autogen route renders bridge error detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _AutogenErrorGetterAdapter()),
    );

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.previewInstalledFdroidAutogen));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.installedAutogenError), findsOneWidget);
    expect(find.textContaining('autogen.error'), findsNothing);
    expect(
      find.textContaining('Getter autogen operation failed'),
      findsNothing,
    );
    expect(find.textContaining('refresh provider cache'), findsOneWidget);
  });

  testWidgets('installed autogen route disables actions without bridge', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(getter: _NoInstalledAutogenGetterAdapter()),
    );

    await openAutogenViaSources(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceInstalled));
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.byKey(AppKeys.previewInstalledAutogen),
    );
    expect(button.onPressed, isNull);
    expect(
      find.byKey(AppKeys.installedAutogenBridgeUnavailable),
      findsOneWidget,
    );
  });

  testWidgets('migration route disables import when getter bridge is absent', (
    tester,
  ) async {
    await tester.pumpWidget(
      const UpgradeAllApp(
        legacyMigrationPlatform: _PreparedLegacyMigrationPlatform(
          '/tmp/app_metadata_database.db',
        ),
      ),
    );

    await openViaSettings(tester, AppKeys.openMigration);
    await tester.pumpAndSettle();

    final button = tester.widget<FilledButton>(
      find.byKey(AppKeys.startLegacyMigration),
    );
    expect(button.onPressed, isNull);
    expect(find.byKey(AppKeys.migrationBridgeUnavailable), findsOneWidget);
  });

  testWidgets('placeholder routes expose stable empty-state keys', (
    tester,
  ) async {
    await tester.pumpWidget(const UpgradeAllApp());

    await openViaSettings(tester, AppKeys.openLogs);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.logsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.logsEmpty), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);
    expect(find.byKey(AppKeys.settingsShell), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await openViaSettings(tester, AppKeys.openMigration);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.migrationRoute), findsOneWidget);
    expect(find.byKey(AppKeys.migrationReady), findsOneWidget);
  });
}

class _UpdateCheckRecordingGetterAdapter extends FakeGetterAdapter {
  String? checkedPackageId;
  String? checkedInstalledVersion;
  String? submittedActionId;
  final _tasks = <RuntimeTaskSnapshot>[];

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    checkedPackageId = packageId;
    checkedInstalledVersion = installedVersion;
    return RuntimeUpdateCheckResult.fromJson(<String, Object?>{
      'package': <String, Object?>{
        'id': packageId,
        'name': 'F-Droid',
        'repository': repositoryId ?? 'official',
      },
      'update': <String, Object?>{
        'package_id': packageId,
        'status': 'update_available',
        'installed_version': installedVersion,
        'effective_local_version': installedVersion,
        'selected': <String, Object?>{
          'candidate': <String, Object?>{'version': '1.21.0'},
        },
        'actions': <Object?>[
          <String, Object?>{'type': 'download'},
        ],
      },
      'action': <String, Object?>{
        'action_id': 'action-from-getter',
        'package_id': packageId,
      },
    });
  }

  @override
  Future<RuntimeTaskSnapshot> submitRuntimeAction(String actionId) async {
    submittedActionId = actionId;
    final task = RuntimeTaskSnapshot.fromJson(const <String, Object?>{
      'task_id': 'task-from-action',
      'package_id': 'android/org.fdroid.fdroid',
      'status': 'queued',
      'phase': <String, Object?>{'category': 'queued'},
      'progress': null,
      'capabilities': <String, Object?>{
        'cancel': true,
        'pause': false,
        'resume': false,
        'retry': false,
      },
      'current_diagnostic': null,
      'downloaded_file': null,
      'updated_at': 42,
    });
    _tasks
      ..clear()
      ..add(task);
    return task;
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => List<RuntimeTaskSnapshot>.unmodifiable(_tasks);
}

class _NoUpdateActionGetterAdapter extends FakeGetterAdapter {
  const _NoUpdateActionGetterAdapter();

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    return RuntimeUpdateCheckResult.fromJson(<String, Object?>{
      'package': <String, Object?>{
        'id': packageId,
        'name': 'F-Droid',
        'repository': repositoryId ?? 'official',
      },
      'update': <String, Object?>{
        'package_id': packageId,
        'status': 'up_to_date',
        'installed_version': installedVersion,
        'effective_local_version': installedVersion,
        'selected': null,
        'actions': <Object?>[],
      },
      'action': null,
    });
  }
}

class _NotificationRefreshingGetterAdapter extends FakeGetterAdapter {
  final _notifications =
      StreamController<RuntimeNotificationEnvelope>.broadcast();
  var _running = false;
  var listCallCount = 0;

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async {
    listCallCount += 1;
    return <RuntimeTaskSnapshot>[_task(_running ? 'running' : 'queued')];
  }

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() {
    return _notifications.stream;
  }

  void emitRunningTaskNotification() {
    _running = true;
    _notifications.add(
      RuntimeNotificationEnvelope(kind: 'task_changed', task: _task('running')),
    );
  }

  RuntimeTaskSnapshot _task(String status) {
    return RuntimeTaskSnapshot.fromJson(<String, Object?>{
      'task_id': 'task-refresh',
      'package_id': 'android/org.fdroid.fdroid',
      'status': status,
      'phase': <String, Object?>{
        'category': status == 'running' ? 'download' : 'queued',
      },
      'progress': null,
      'capabilities': <String, Object?>{
        'cancel': true,
        'pause': false,
        'resume': false,
        'retry': false,
      },
      'current_diagnostic': null,
      'downloaded_file': null,
      'updated_at': status == 'running' ? 2 : 1,
    });
  }
}

class _NoTaskGetterAdapter extends FakeGetterAdapter {
  const _NoTaskGetterAdapter();

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => const <RuntimeTaskSnapshot>[];
}

class _DownloadedTaskGetterAdapter extends FakeGetterAdapter {
  const _DownloadedTaskGetterAdapter();

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async {
    return <RuntimeTaskSnapshot>[
      RuntimeTaskSnapshot.fromJson(const <String, Object?>{
        'task_id': 'task-downloaded',
        'package_id': 'android/org.fdroid.fdroid',
        'status': 'completed',
        'phase': <String, Object?>{'category': 'completed'},
        'progress': null,
        'capabilities': <String, Object?>{
          'cancel': false,
          'pause': false,
          'resume': false,
          'retry': false,
        },
        'current_diagnostic': null,
        'downloaded_file': <String, Object?>{
          'file_name': 'app.apk',
          'local_path': '/getter/downloads/task-downloaded/app.apk',
          'size_bytes': 12,
          'sha256': 'sha256-test',
        },
        'updated_at': 3,
      }),
    ];
  }
}

class _LegacyMigrationCapableGetterAdapter extends FakeGetterAdapter {
  const _LegacyMigrationCapableGetterAdapter();

  @override
  bool get supportsLegacyRoomImport => true;
}

class _NoInstalledAutogenGetterAdapter extends FakeGetterAdapter {
  const _NoInstalledAutogenGetterAdapter();

  @override
  bool get supportsInstalledAutogen => false;
}

class _AutogenErrorGetterAdapter extends FakeGetterAdapter {
  const _AutogenErrorGetterAdapter();

  @override
  Future<InstalledAutogenPreview> previewInstalledFdroidAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    throw const GetterBridgeException(
      GetterError(
        code: 'autogen.error',
        message: 'Getter autogen operation failed',
        detail:
            'F-Droid catalog cache is empty; refresh provider cache before installed F-Droid autogen preview',
      ),
    );
  }
}

class _FdroidRefreshErrorGetterAdapter extends FakeGetterAdapter {
  const _FdroidRefreshErrorGetterAdapter();

  @override
  Future<FdroidCatalogCacheRefreshResult>
  refreshDefaultFdroidCatalogCache() async {
    throw const GetterBridgeException(
      GetterError(
        code: 'provider.fdroid_catalog.error',
        message: 'F-Droid catalog cache refresh failed',
        detail: 'bootstrap source parse failed',
      ),
    );
  }
}

class _AutogenRecordingGetterAdapter extends FakeGetterAdapter {
  List<String>? acceptedPackageIds;
  GithubAutogenPreviewInput? githubInput;

  var usedInstalledFdroidApply = false;
  var usedGithubApply = false;
  var refreshedFdroidCatalog = false;

  @override
  Future<InstalledAutogenPreview> previewInstalledFdroidAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    return InstalledAutogenPreview.fromJson(const <String, Object?>{
      'operation': 'fdroid.autogen.preview',
      'provider': 'fdroid',
      'endpoint_id': 'official',
      'endpoint_url': 'https://f-droid.org/repo',
      'target_repo_id': 'autogen',
      'target_repo_path': '/fake/getter/repo/autogen',
      'scan': <String, Object?>{
        'stats': <String, Object?>{
          'total_seen': 2,
          'returned': 1,
          'filtered_system': 1,
          'filtered_self': 0,
        },
        'diagnostics': <Object?>[],
      },
      'summary': <String, Object?>{
        'candidate_count': 1,
        'skipped_count': 0,
        'write_count': 1,
        'delete_count': 0,
      },
      'candidates': <Object?>[
        <String, Object?>{
          'package_id': 'android/f-droid/app/org.fdroid.fdroid',
          'kind': 'android',
          'display_name': 'F-Droid',
          'installed_target': <String, Object?>{
            'kind': 'android_package',
            'package_name': 'org.fdroid.fdroid',
          },
          'action': 'create',
          'output_relative_path': 'android/f-droid/app/org.fdroid.fdroid',
          'content_hash': 'sha512:fake-fdroid',
          'content': '-- fake generated F-Droid content',
        },
      ],
      'skipped': <Object?>[],
      'diagnostics': <Object?>[],
    });
  }

  @override
  Future<InstalledAutogenPreview> previewGithubAutogen(
    GithubAutogenPreviewInput input,
  ) async {
    githubInput = input;
    return InstalledAutogenPreview.fromJson(const <String, Object?>{
      'operation': 'github.autogen.preview',
      'provider': 'github',
      'api_base_url': 'https://api.github.com',
      'owner': 'DUpdateSystem',
      'repo': 'UpgradeAll',
      'cache_key': 'github:github-releases-v1:fake:DUpdateSystem/UpgradeAll',
      'source': 'cache',
      'target_repo_id': 'autogen',
      'target_repo_path': '/fake/getter/repo/autogen',
      'summary': <String, Object?>{
        'candidate_count': 1,
        'skipped_count': 0,
        'write_count': 1,
        'delete_count': 0,
      },
      'candidates': <Object?>[
        <String, Object?>{
          'package_id':
              'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
          'kind': 'android',
          'display_name': 'UpgradeAll',
          'installed_target': <String, Object?>{
            'kind': 'android_package',
            'package_name': 'net.xzos.upgradeall',
          },
          'action': 'create',
          'output_relative_path':
              'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
          'content_hash': 'sha512:fake-github',
          'content': '-- fake generated GitHub content',
        },
      ],
      'skipped': <Object?>[],
      'diagnostics': <Object?>[],
    });
  }

  @override
  Future<FdroidCatalogCacheRefreshResult>
  refreshDefaultFdroidCatalogCache() async {
    refreshedFdroidCatalog = true;
    return FdroidCatalogCacheRefreshResult.fromJson(const <String, Object?>{
      'operation': 'fdroid.catalog.refresh',
      'provider': 'fdroid',
      'endpoint_id': 'official',
      'endpoint_url': 'https://f-droid.org/repo',
      'cache_key': 'fdroid:fdroid-index-v1:official:fake',
      'source': 'refreshed',
      'app_count': 3,
      'release_count': 4,
      'source_response_sha512': <Object?>['sha512:fake'],
      'provenance_schema_version': 'provider-response-provenance-v1',
      'diagnostics': <Object?>[
        <String, Object?>{
          'code': 'provider.note',
          'message': 'cached bundled catalog',
          'cache_key': 'fdroid:fdroid-index-v1:official:fake',
          'provider': 'fdroid',
          'stale_fetched_at_unix': null,
        },
      ],
    });
  }

  @override
  Future<InstalledAutogenApplyResult> applyInstalledAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) {
    this.acceptedPackageIds = acceptedPackageIds;
    return super.applyInstalledAutogen(
      preview,
      acceptedPackageIds: acceptedPackageIds,
    );
  }

  @override
  Future<InstalledAutogenApplyResult> applyGithubAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    usedGithubApply = true;
    this.acceptedPackageIds = acceptedPackageIds;
    return InstalledAutogenApplyResult.fromJson(const <String, Object?>{
      'target_repo_id': 'autogen',
      'target_repo_path': '/fake/getter/repo/autogen',
      'applied_count': 1,
      'applied': <Object?>[
        <String, Object?>{
          'package_id':
              'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
          'output_relative_path':
              'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
        },
      ],
    });
  }

  @override
  Future<InstalledAutogenApplyResult> applyInstalledFdroidAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    usedInstalledFdroidApply = true;
    this.acceptedPackageIds = acceptedPackageIds;
    return InstalledAutogenApplyResult.fromJson(const <String, Object?>{
      'target_repo_id': 'autogen',
      'target_repo_path': '/fake/getter/repo/autogen',
      'applied_count': 1,
      'applied': <Object?>[
        <String, Object?>{
          'package_id': 'android/f-droid/app/org.fdroid.fdroid',
          'output_relative_path': 'android/f-droid/app/org.fdroid.fdroid',
        },
      ],
    });
  }
}

class _MigrationGetterAdapter extends FakeGetterAdapter {
  String? importedDatabasePath;
  Future<void>? importDelay;
  bool failImport = false;
  bool alreadyImported = false;
  int imports = 0;
  int snapshotLoads = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    snapshotLoads++;
    return GetterSnapshot(
      status: 'Ready',
      updateCount: 0,
      apps: [
        if (_reports.isNotEmpty)
          const AppSummary(
            id: 'android/org.fdroid.fdroid',
            name: 'F-Droid',
            installedVersion: '1.20.0',
            latestVersion: null,
            hasFreeNetworkWarning: false,
          ),
      ],
      repositories: const [],
    );
  }

  @override
  bool get supportsLegacyRoomImport => true;
  var _reports = const <MigrationReportSummary>[];

  @override
  Future<LegacyMigrationImportResult> importLegacyRoomDatabase(
    String databasePath,
  ) async {
    imports++;
    importedDatabasePath = databasePath;
    await importDelay;
    if (failImport) {
      throw const GetterBridgeException(
        GetterError(code: 'legacy.import_failed', message: 'Cannot read copy'),
      );
    }
    _reports = [
      MigrationReportSummary.fromJson({
        'ok': true,
        'code': 'migration.imported',
        'message': 'Legacy Room database imported',
        'imported_records': 1,
        'tracked_records': 1,
        'warnings': [
          {
            'code': 'legacy.skipped',
            'message': 'Skipped invalid row',
            'detail': databasePath,
          },
        ],
      }),
    ];
    return LegacyMigrationImportResult(
      alreadyImported: alreadyImported,
      importedRecords: 1,
      trackedPackages: const <TrackedPackageSummary>[
        TrackedPackageSummary(
          id: 'android/org.fdroid.fdroid',
          enabled: true,
          favorite: true,
          pinVersion: '1.20.0',
          repositoryId: null,
          packageResolution: 'missing_package_definition',
        ),
      ],
      warnings: const <MigrationWarningSummary>[
        MigrationWarningSummary(
          code: 'legacy.skipped',
          message: 'Skipped invalid row',
        ),
      ],
      sourceCounts: const MigrationSourceCounts(
        appRows: 1,
        extraAppRows: 1,
        hubRows: 0,
        extraHubRows: 0,
      ),
    );
  }

  @override
  Future<List<MigrationReportSummary>> readMigrationReports() async => _reports;
}

class _PreparedLegacyMigrationPlatform implements LegacyMigrationPlatform {
  const _PreparedLegacyMigrationPlatform(this.databasePath);

  final String databasePath;

  @override
  Future<LegacyRoomImportCandidate> prepareLegacyRoomImport() async {
    return LegacyRoomImportCandidate(
      found: true,
      databasePath: databasePath,
      message: 'Legacy Room database prepared',
    );
  }
}

class _MissingLegacyMigrationPlatform implements LegacyMigrationPlatform {
  const _MissingLegacyMigrationPlatform();

  @override
  Future<LegacyRoomImportCandidate> prepareLegacyRoomImport() async {
    return const LegacyRoomImportCandidate(
      found: false,
      databasePath: null,
      message: 'No legacy Room database found',
    );
  }
}

class _FreshInstallSetupGetterAdapter extends FakeGetterAdapter {
  int snapshotLoads = 0;
  Object? appliedPreview;
  List<String>? acceptedPackageIds;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    snapshotLoads += 1;
    return GetterSnapshot(
      status: 'Getter initialized',
      updateCount: 0,
      apps: const <AppSummary>[],
      repositories: const <RepositorySummary>[],
      setup: GetterSetupState(
        state: snapshotLoads == 1 ? 'needs_package_setup' : 'ready',
      ),
    );
  }

  @override
  Future<FreshInstallSetupPreview> previewFreshInstallSetup({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async => const FreshInstallSetupPreview(
    opaquePreview: 'opaque-preview-1',
    candidates: <FreshInstallSetupCandidate>[
      FreshInstallSetupCandidate(
        packageId: 'android/f-droid/app/org.fdroid.fdroid',
        category: 'fdroid',
        displayName: 'F-Droid',
      ),
      FreshInstallSetupCandidate(
        packageId: 'android/app/com.example',
        category: 'installed_fallback',
        displayName: 'Example',
      ),
    ],
    diagnostics: <GetterDiagnostic>[
      GetterDiagnostic(
        code: 'used_stale_cache',
        message: 'Using stale F-Droid catalog',
      ),
    ],
  );

  @override
  Future<FreshInstallSetupApplyResult> applyFreshInstallSetup(
    FreshInstallSetupPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    appliedPreview = preview.opaquePreview;
    this.acceptedPackageIds = acceptedPackageIds;
    return FreshInstallSetupApplyResult(
      readiness: 'ready',
      appliedPackageIds: acceptedPackageIds ?? const <String>[],
      diagnostics: const <GetterDiagnostic>[],
    );
  }
}

class _StartupDiagnosticGetterAdapter extends FakeGetterAdapter {
  const _StartupDiagnosticGetterAdapter();

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'Getter initialized',
    updateCount: 0,
    apps: <AppSummary>[],
    repositories: <RepositorySummary>[],
    diagnostics: <GetterDiagnostic>[
      GetterDiagnostic(
        code: 'platform.partial_inventory',
        message: 'One package could not be inspected',
      ),
    ],
  );
}

class _StartupFactsGetterAdapter extends FakeGetterAdapter {
  const _StartupFactsGetterAdapter();

  @override
  Future<GetterSnapshot> loadSnapshot() async => const GetterSnapshot(
    status: 'Getter already initialized',
    updateCount: 1,
    repositories: <RepositorySummary>[
      RepositorySummary(id: 'official', priority: 0),
    ],
    apps: <AppSummary>[
      AppSummary(
        id: 'android/app/com.example',
        name: 'Example',
        installedVersion: '2.0',
        latestVersion: '3.0',
        updateStatus: 'available',
        hasFreeNetworkWarning: false,
        diagnostics: <GetterDiagnostic>[
          GetterDiagnostic(code: 'provider.cache_miss', message: 'Cache miss'),
        ],
      ),
    ],
  );
}
