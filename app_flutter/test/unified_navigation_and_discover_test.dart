import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/navigation_history.dart';
import 'package:upgradeall/shared/unsaved_changes_guard.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/provider_discover_rpc.dart';
import 'package:upgradeall/data/provider_setup_rpc.dart';
import 'package:upgradeall/features/sources/provider_setup_section.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/source_category.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MockDiscoverRpcAdapter extends FakeGetterAdapter
    implements GetterRpcClient {
  _MockDiscoverRpcAdapter({
    this.githubBound = false,
    this.tasks = const <RuntimeTaskSnapshot>[],
    this.apps = const <AppSummary>[],
  });

  bool githubBound;
  bool gitlabBound = false;
  final List<RuntimeTaskSnapshot> tasks;
  final List<AppSummary> apps;
  final Map<String, String> savedSecrets = <String, String>{};
  final List<String> pausedTaskIds = <String>[];
  final List<String> resumedTaskIds = <String>[];

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    return GetterSnapshot(
      status: 'ready',
      updateCount: apps.where((a) => a.updateStatus == 'available').length,
      apps: apps,
      repositories: const <RepositorySummary>[],
    );
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    String? packageId,
    bool active = false,
  }) async => tasks;

  @override
  Future<RuntimeTaskSnapshot> pauseRuntimeTask(String taskId) async {
    pausedTaskIds.add(taskId);
    return tasks.firstWhere((t) => t.taskId == taskId);
  }

  @override
  Future<RuntimeTaskSnapshot> resumeRuntimeTask(String taskId) async {
    resumedTaskIds.add(taskId);
    return tasks.firstWhere((t) => t.taskId == taskId);
  }

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    return jsonRpcMap(method, params);
  }

  Future<Map<String, Object?>> jsonRpcMap(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    switch (method) {
      case 'provider.setup.put_secret':
        final ref = params['secret_ref'] as String? ?? '';
        final val = params['value'] as String? ?? '';
        savedSecrets[ref] = val;
        if (ref == 'github.pat') githubBound = true;
        if (ref == 'gitlab.private_token') gitlabBound = true;
        return <String, Object?>{'saved': true};
      case 'provider.setup.list':
        return <String, Object?>{
          'providers': <Object?>[
            <String, Object?>{
              'provider_id': 'fdroid',
              'display_name': 'F-Droid',
              'modes': const <Object?>[],
              'secret_refs': const <Object?>[],
              'host_capabilities': const <Object?>[],
            },
            <String, Object?>{
              'provider_id': 'github',
              'display_name': 'GitHub',
              'modes': const <Object?>[],
              'secret_refs': const <Object?>['github.pat'],
              'host_capabilities': const <Object?>[],
            },
            <String, Object?>{
              'provider_id': 'gitlab',
              'display_name': 'GitLab',
              'modes': const <Object?>[],
              'secret_refs': const <Object?>['gitlab.private_token'],
              'host_capabilities': const <Object?>[],
            },
            <String, Object?>{
              'provider_id': 'coolapk',
              'display_name': 'CoolApk',
              'modes': const <Object?>[],
              'secret_refs': const <Object?>[],
              'host_capabilities': const <Object?>[],
            },
          ],
        };
      case 'provider.setup.status':
        final pid = params['provider_id'] as String? ?? '';
        final hasSecret =
            (pid == 'github' && githubBound) ||
            (pid == 'gitlab' && gitlabBound);
        return <String, Object?>{
          'provider_id': pid,
          'state': 'ready',
          'active_mode': hasSecret ? 'token' : 'anonymous',
          'capabilities': const <Object?>[],
          'secret_refs': <Object?>[
            if (pid == 'github')
              <String, Object?>{
                'secret_ref': 'github.pat',
                'present': githubBound,
              },
            if (pid == 'gitlab')
              <String, Object?>{
                'secret_ref': 'gitlab.private_token',
                'present': gitlabBound,
              },
          ],
        };
      case 'provider.discover.starred':
        final pid = params['provider_id'] as String? ?? 'github';
        final bound = pid == 'github' ? githubBound : gitlabBound;
        if (!bound) {
          return <String, Object?>{
            'provider_id': pid,
            'status': 'needs_auth',
            'auth_reason': 'missing_secret',
            'secret_ref': pid == 'github'
                ? 'github.pat'
                : 'gitlab.private_token',
            'page': 1,
            'per_page': 30,
            'has_more': false,
            'items': const <Object?>[],
          };
        }
        return <String, Object?>{
          'provider_id': pid,
          'status': 'ok',
          'secret_ref': pid == 'github' ? 'github.pat' : 'gitlab.private_token',
          'page': 1,
          'per_page': 30,
          'has_more': false,
          'items': <Object?>[
            <String, Object?>{
              'name': 'UpgradeAll',
              'full_name': 'DUpdateSystem/UpgradeAll',
              'owner': 'DUpdateSystem',
              'repo': 'UpgradeAll',
              'description': 'Unified app updater',
              'html_url': 'https://github.com/DUpdateSystem/UpgradeAll',
              'stars': 4200,
              'language': 'Rust',
              'is_private': false,
              'coordinate': '$pid:DUpdateSystem/UpgradeAll',
              'source_url': 'https://github.com/DUpdateSystem/UpgradeAll',
            },
          ],
        };
      case 'provider.discover.inspect_token':
        final pid = params['provider_id'] as String? ?? 'github';
        return <String, Object?>{
          'provider_id': pid,
          'status': 'ok',
          'secret_ref': pid == 'github' ? 'github.pat' : 'gitlab.private_token',
          'token_kind': pid == 'github' ? 'classic' : 'gitlab_pat',
          'account_label': pid == 'github' ? 'xz-dev' : 'UpgradeAll',
          'token_name': pid == 'gitlab' ? 'UpgradeAll' : null,
          'scopes': pid == 'github'
              ? const <String>['public_repo', 'read:user']
              : const <String>['read_api'],
          'starred_repos_access': true,
          'rate_limit': pid == 'github' ? 5000 : null,
          'rate_limit_remaining': pid == 'github' ? 4990 : null,
          'active': true,
          'revoked': false,
        };
      default:
        return <String, Object?>{};
    }
  }
}

void main() {
  test('classifySourceGroup separates app stores and code hosting forges', () {
    expect(classifySourceGroup('github'), SourceGroup.codeHosting);
    expect(classifySourceGroup('gitlab'), SourceGroup.codeHosting);
    expect(classifySourceGroup('codeberg'), SourceGroup.codeHosting);
    expect(classifySourceGroup('forgejo'), SourceGroup.codeHosting);
    expect(classifySourceGroup('my-selfhosted-git'), SourceGroup.codeHosting);
    expect(classifySourceGroup('fdroid'), SourceGroup.appStore);
    expect(classifySourceGroup('google_play'), SourceGroup.appStore);
    expect(classifySourceGroup('coolapk'), SourceGroup.appStore);
    expect(classifySourceGroup('magisk'), SourceGroup.appStore);
  });

  test('pre-filled PAT URLs contain minimal read-only parameters', () {
    expect(kGithubPrefilledPatUrl, contains('starring=read'));
    expect(kGithubPrefilledPatUrl, contains('name=UpgradeAll'));
    expect(
      gitlabPrefilledPatUrl(),
      contains('gitlab.com/-/user_settings/personal_access_tokens'),
    );
    expect(gitlabPrefilledPatUrl(), contains('scopes=read_api'));
    expect(
      gitlabPrefilledPatUrl(host: 'git.example.org'),
      startsWith(
        'https://git.example.org/-/user_settings/personal_access_tokens',
      ),
    );
  });

  testWidgets(
    'unified Library shows In progress, Available updates, and Up to date together with resumable Pause',
    (tester) async {
      final downloadingTask = RuntimeTaskSnapshot(
        taskId: 'dl-1',
        packageId: 'app.alpha',
        status: 'running',
        phase: const RuntimeTaskPhase(
          category: 'download',
          reason: 'downloading',
        ),
        progress: const RuntimeTaskProgress(
          unit: 'bytes',
          current: 120 * 1024,
          total: 24 * 1024 * 1024,
        ),
        capabilities: const RuntimeTaskCapabilities(
          pause: true,
          resume: false,
          cancel: true,
          retry: false,
        ),
        currentDiagnostic: null,
        downloadedFile: null,
        updatedAt: 1735617600,
      );

      final adapter = _MockDiscoverRpcAdapter(
        tasks: <RuntimeTaskSnapshot>[downloadingTask],
        apps: const <AppSummary>[
          AppSummary(
            id: 'app.alpha',
            name: 'Alpha App',
            installedVersion: '1.0.0',
            latestVersion: '1.1.0',
            hasFreeNetworkWarning: false,
            updateStatus: 'available',
          ),
          AppSummary(
            id: 'app.beta',
            name: 'Beta Pending',
            installedVersion: '2.0.0',
            latestVersion: '2.1.0',
            hasFreeNetworkWarning: false,
            updateStatus: 'available',
          ),
          AppSummary(
            id: 'app.gamma',
            name: 'Gamma Current',
            installedVersion: '3.0.0',
            latestVersion: '3.0.0',
            hasFreeNetworkWarning: false,
            updateStatus: 'up_to_date',
          ),
        ],
      );

      await tester.pumpWidget(UpgradeAllApp(getter: adapter));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byKey(AppKeys.libraryStatusBar), findsOneWidget);
      expect(find.byKey(AppKeys.libraryInProgressSection), findsOneWidget);
      expect(find.byKey(AppKeys.libraryUpdatesSection), findsOneWidget);
      expect(find.byKey(AppKeys.librarySystemPackages), findsOneWidget);
      await tester.drag(find.byKey(AppKeys.appsList), const Offset(0, -400));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(AppKeys.libraryUpToDateSection), findsOneWidget);
      expect(find.byKey(AppKeys.updateAll), findsOneWidget);
      expect(find.text('Beta Pending'), findsOneWidget);
      expect(find.text('Gamma Current'), findsOneWidget);

      // Pause button triggers resumable pauseRuntimeTask
      await tester.tap(find.byKey(AppKeys.taskAction('dl-1', 'pause')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(adapter.pausedTaskIds, contains('dl-1'));

      // Simplified navigation: search icon opens Discover, no standalone Updates/Tasks/Sources tabs
      expect(find.byKey(AppKeys.openDiscover), findsOneWidget);
      expect(find.byKey(AppKeys.openDownloads), findsNothing);
      expect(find.byKey(AppKeys.openRepositories), findsNothing);
    },
  );

  testWidgets(
    'Discover top-right button opens Sources with App stores and Code hosting groups',
    (tester) async {
      final adapter = _MockDiscoverRpcAdapter(githubBound: true);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ProviderSetupSection(
              client: ProviderSetupRpcClient(adapter),
              compact: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.sourcesGroupAppStores), findsOneWidget);
      expect(find.byKey(AppKeys.sourcesGroupCodeHosting), findsOneWidget);
      expect(find.text('F-Droid'), findsOneWidget);
      expect(find.text('GitHub'), findsOneWidget);
    },
  );

  testWidgets(
    'Discover shows PAT binding card when unconfigured, starred repos when bound, and localized scopes with raw IDs toggle',
    (tester) async {
      final adapter = _MockDiscoverRpcAdapter(githubBound: false);
      await tester.pumpWidget(UpgradeAllApp(getter: adapter));
      await tester.pumpAndSettle();

      // Open Discover via search icon
      await tester.tap(find.byKey(AppKeys.openDiscover));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);
      expect(find.byKey(AppKeys.openSources), findsOneWidget);
      expect(find.byKey(AppKeys.discoverGroupAppStores), findsOneWidget);
      expect(find.byKey(AppKeys.discoverGroupCodeHosting), findsOneWidget);

      // Code hosting rows are expanded by default -> PAT binding action
      expect(find.byKey(AppKeys.discoverForgeRow('github')), findsOneWidget);
      expect(find.byKey(AppKeys.discoverBindPatFor('github')), findsOneWidget);

      // Bind PAT via dialog -> reloads starred repos
      await tester.tap(find.byKey(AppKeys.discoverBindPatFor('github')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'ghp_test_token_123');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(adapter.savedSecrets['github.pat'], 'ghp_test_token_123');
      expect(
        find.byKey(AppKeys.discoverStarredRow('DUpdateSystem/UpgradeAll')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppKeys.discoverStarredAdd('DUpdateSystem/UpgradeAll')),
        findsOneWidget,
      );

      // Tap Check scopes -> localized scope labels shown, raw IDs hidden until info icon tapped
      await tester.tap(find.byKey(AppKeys.discoverCheckScopesFor('github')));
      await tester.pumpAndSettle();
      expect(find.text('Access public repositories'), findsOneWidget);
      expect(find.text('Read user profile'), findsOneWidget);
      expect(find.byKey(AppKeys.tokenScopesRawIds), findsNothing);

      await tester.tap(find.byKey(AppKeys.tokenScopesInfoButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.tokenScopesRawIds), findsOneWidget);
      expect(find.text('public_repo, read:user'), findsOneWidget);
    },
  );

  testWidgets(
    'Mouse side buttons, browserBack/Forward, Alt+Left/Right (respecting EditableText), and macOS Cmd+[/] drive Back/Forward history',
    (tester) async {
      final adapter = _MockDiscoverRpcAdapter();
      await tester.pumpWidget(UpgradeAllApp(getter: adapter));
      await tester.pumpAndSettle();

      // Navigate Library -> Discover
      await tester.tap(find.byKey(AppKeys.openDiscover));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);

      // 1. Mouse kBackMouseButton -> returns to Library
      final center = tester.getCenter(find.byKey(AppKeys.discoverRoute));
      await tester.sendEventToBinding(
        PointerDownEvent(position: center, buttons: kBackMouseButton),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsNothing);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);

      // 2. Mouse kForwardMouseButton -> goes forward back to Discover
      await tester.sendEventToBinding(
        PointerDownEvent(position: center, buttons: kForwardMouseButton),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);

      // 3. browserBack / browserForward keys
      HardwareKeyboard.instance.handleKeyEvent(
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.browserBack,
          logicalKey: LogicalKeyboardKey.browserBack,
          timeStamp: Duration.zero,
        ),
      );
      HardwareKeyboard.instance.handleKeyEvent(
        const KeyUpEvent(
          physicalKey: PhysicalKeyboardKey.browserBack,
          logicalKey: LogicalKeyboardKey.browserBack,
          timeStamp: Duration.zero,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsNothing);

      HardwareKeyboard.instance.handleKeyEvent(
        const KeyDownEvent(
          physicalKey: PhysicalKeyboardKey.browserForward,
          logicalKey: LogicalKeyboardKey.browserForward,
          timeStamp: Duration.zero,
        ),
      );
      HardwareKeyboard.instance.handleKeyEvent(
        const KeyUpEvent(
          physicalKey: PhysicalKeyboardKey.browserForward,
          logicalKey: LogicalKeyboardKey.browserForward,
          timeStamp: Duration.zero,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);

      // 4. Alt+ArrowLeft does NOT navigate when EditableText has focus
      await tester.tap(find.byKey(AppKeys.discoverSearch));
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);

      // Unfocus EditableText -> Alt+ArrowLeft goes Back, Alt+ArrowRight goes Forward
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsNothing);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);

      // 5. macOS Cmd+[ / Cmd+]
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        await tester.sendKeyDownEvent(
          LogicalKeyboardKey.metaLeft,
          platform: 'macos',
        );
        await tester.sendKeyDownEvent(
          LogicalKeyboardKey.bracketLeft,
          platform: 'macos',
        );
        await tester.sendKeyUpEvent(
          LogicalKeyboardKey.bracketLeft,
          platform: 'macos',
        );
        await tester.sendKeyUpEvent(
          LogicalKeyboardKey.metaLeft,
          platform: 'macos',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AppKeys.discoverRoute), findsNothing);

        await tester.sendKeyDownEvent(
          LogicalKeyboardKey.metaLeft,
          platform: 'macos',
        );
        await tester.sendKeyDownEvent(
          LogicalKeyboardKey.bracketRight,
          platform: 'macos',
        );
        await tester.sendKeyUpEvent(
          LogicalKeyboardKey.bracketRight,
          platform: 'macos',
        );
        await tester.sendKeyUpEvent(
          LogicalKeyboardKey.metaLeft,
          platform: 'macos',
        );
        await tester.pumpAndSettle();
        expect(find.byKey(AppKeys.discoverRoute), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'Escape dismisses an open modal dialog first, then navigates back from Settings',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        UpgradeAllApp(
          getter: FakeGetterAdapter(),
          hostBridge: null,
          settings: AppSettings()..setLocaleOverride(const Locale('en')),
        ),
      );
      await tester.pumpAndSettle();

      // Open Settings
      await tester.tap(find.byKey(AppKeys.openSettings).first);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);

      // Show a modal dialog on top of Settings
      final settingsContext = tester.element(find.byKey(AppKeys.settingsRoute));
      showDialog<void>(
        context: settingsContext,
        builder: (_) => const AlertDialog(
          title: Text('Confirm'),
          content: Text('Dialog body'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Dialog body'), findsOneWidget);

      // First Escape dismisses only the dialog, keeping Settings open
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Dialog body'), findsNothing);
      expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);

      // Second Escape navigates back from Settings to Library
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.settingsRoute), findsNothing);
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    },
  );

  testWidgets(
    'UnsavedChangesGuard opens 3-choice dialog on Escape; second Escape only closes the dialog and keeps unsaved text intact',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var saved = false;
      final textController = TextEditingController();
      addTearDown(textController.dispose);

      await tester.pumpWidget(
        UpgradeAllApp(
          getter: FakeGetterAdapter(),
          hostBridge: null,
          settings: AppSettings()..setLocaleOverride(const Locale('en')),
        ),
      );
      await tester.pumpAndSettle();

      // Push an editable sub-page guarded by UnsavedChangesGuard
      final navContext = tester.element(find.byKey(AppKeys.appsRoute));
      Navigator.of(navContext).push<void>(
        HistoryPageRoute<void>(
          builder: (_) => StatefulBuilder(
            builder: (ctx, setLocal) => UnsavedChangesGuard(
              hasUnsavedChanges: textController.text.isNotEmpty && !saved,
              onSave: () async {
                saved = true;
                return true;
              },
              child: Scaffold(
                key: const ValueKey<String>('dirty.settings.page'),
                appBar: AppBar(title: const Text('Editable Settings')),
                body: TextField(
                  key: const ValueKey<String>('dirty.settings.input'),
                  controller: textController,
                  onChanged: (_) => setLocal(() {}),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('dirty.settings.page')),
        findsOneWidget,
      );

      // Make the form dirty
      await tester.enterText(
        find.byKey(const ValueKey<String>('dirty.settings.input')),
        'https://dav.example.com/unsaved',
      );
      await tester.pumpAndSettle();

      // First Escape -> opens 3-choice unsaved changes dialog (does NOT leave page)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.unsavedChangesDialog), findsOneWidget);
      expect(find.byKey(AppKeys.unsavedChangesSave), findsOneWidget);
      expect(find.byKey(AppKeys.unsavedChangesDiscard), findsOneWidget);
      expect(find.byKey(AppKeys.unsavedChangesCancel), findsOneWidget);
      expect(saved, isFalse);

      // Second Escape -> closes ONLY the dialog, stays on dirty page, never auto-saves or auto-discards!
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.unsavedChangesDialog), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('dirty.settings.page')),
        findsOneWidget,
      );
      expect(textController.text, 'https://dav.example.com/unsaved');
      expect(saved, isFalse);

      // Third Escape -> re-opens dialog, then explicit Discard & leave pops cleanly
      await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.unsavedChangesDialog), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.unsavedChangesDiscard));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('dirty.settings.page')),
        findsNothing,
      );
      expect(find.byKey(AppKeys.appsRoute), findsOneWidget);
    },
  );
}
