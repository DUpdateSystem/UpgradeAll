import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/features/autogen/autogen_platform.dart';
import 'package:upgradeall/features/autogen/autogen_url_parser.dart';
import 'package:upgradeall/features/autogen/installed_autogen_page.dart';
import 'package:upgradeall/features/autogen/repository_existence_checker.dart';
import 'package:upgradeall/getter_adapter.dart';

class _FakePlatform implements AutogenPlatform {
  _FakePlatform({this.apps = const <InstalledAppEntry>[]});

  final List<InstalledAppEntry> apps;
  GitlabAutogenInput? written;

  @override
  Future<List<InstalledAppEntry>> listInstalledApps({
    bool includeSystemApps = false,
  }) async => apps;

  @override
  Future<InstalledAutogenApplyResult> writeGitlabAutogenPackage(
    GitlabAutogenInput input,
  ) async {
    written = input;
    return InstalledAutogenApplyResult.fromJson(<String, Object?>{
      'target_repo_id': 'autogen',
      'applied_count': 1,
      'applied': <Object?>[
        <String, Object?>{
          'package_id': input.packageId,
          'output_relative_path': input.packageId,
        },
      ],
    });
  }
}

class _RecordingGithubAdapter extends FakeGetterAdapter {
  GithubAutogenPreviewInput? input;

  @override
  Future<InstalledAutogenPreview> previewGithubAutogen(
    GithubAutogenPreviewInput input,
  ) async {
    this.input = input;
    final id =
        'android/github/${input.owner}/${input.repo}/${input.androidPackage}';
    return InstalledAutogenPreview.fromJson(<String, Object?>{
      'operation': 'github.autogen.preview',
      'target_repo_id': 'autogen',
      'summary': <String, Object?>{
        'candidate_count': 1,
        'skipped_count': 0,
        'write_count': 1,
        'delete_count': 0,
      },
      'candidates': <Object?>[
        <String, Object?>{
          'package_id': id,
          'kind': 'android',
          'display_name': input.repo,
          'installed_target': <String, Object?>{
            'kind': 'android_package',
            'package_name': input.androidPackage,
          },
          'action': 'create',
          'output_relative_path': id,
          'content_hash': 'x',
        },
      ],
      'skipped': <Object?>[],
      'diagnostics': <Object?>[],
    });
  }
}

Widget _hub({
  GetterAdapter getter = const FakeGetterAdapter(),
  AutogenPlatform? platform,
  ClipboardTextReader? clipboard,
  RepositoryExistenceChecker? checker,
  Locale locale = const Locale('en'),
}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: InstalledAutogenPage(
      getter: getter,
      platform: platform ?? _FakePlatform(),
      clipboardReader: clipboard,
      checker: checker,
    ),
  );
}

void main() {
  group('parseAutogenUrl', () {
    test('parses GitHub URLs including /releases and .git', () {
      for (final url in <String>[
        'https://github.com/DUpdateSystem/UpgradeAll',
        'https://github.com/DUpdateSystem/UpgradeAll/',
        'https://github.com/DUpdateSystem/UpgradeAll/releases',
        'https://github.com/DUpdateSystem/UpgradeAll/releases/tag/v1.0',
        'http://www.github.com/DUpdateSystem/UpgradeAll.git',
        'github.com/DUpdateSystem/UpgradeAll',
        'git@github.com:DUpdateSystem/UpgradeAll.git',
      ]) {
        final parsed = parseAutogenUrl(url);
        expect(parsed, isNotNull, reason: url);
        expect(parsed!.forge, AutogenForge.github, reason: url);
        expect(parsed.owner, 'DUpdateSystem', reason: url);
        expect(parsed.repository, 'UpgradeAll', reason: url);
      }
    });

    test('parses GitLab URLs including nested groups', () {
      final simple = parseAutogenUrl(
        'https://gitlab.com/AuroraOSS/AuroraStore',
      );
      expect(simple!.forge, AutogenForge.gitlab);
      expect(simple.owner, 'AuroraOSS');
      expect(simple.repository, 'AuroraStore');
      expect(simple.host, isNull);

      final releases = parseAutogenUrl(
        'https://gitlab.com/AuroraOSS/AuroraStore/-/releases',
      );
      expect(releases!.owner, 'AuroraOSS');
      expect(releases.repository, 'AuroraStore');

      final nested = parseAutogenUrl(
        'https://gitlab.com/group/subgroup/app/-/releases',
      );
      expect(nested!.owner, 'group/subgroup');
      expect(nested.repository, 'app');

      final nestedPlain = parseAutogenUrl(
        'https://gitlab.com/group/sub/app.git',
      );
      expect(nestedPlain!.owner, 'group/sub');
      expect(nestedPlain.repository, 'app');

      final selfHosted = parseAutogenUrl('https://gitlab.example.org/o/r');
      expect(selfHosted!.forge, AutogenForge.gitlab);
      expect(selfHosted.host, 'gitlab.example.org');
    });

    test('rejects invalid URLs', () {
      for (final url in <String>[
        '',
        'not a url',
        'https://github.com/onlyowner',
        'https://example.com/owner/repo',
        'https://gitlab.com/groups/foo',
      ]) {
        expect(parseAutogenUrl(url), isNull, reason: url);
      }
    });
  });

  group('RepositoryExistenceChecker', () {
    test('builds GitHub and GitLab API URIs', () {
      expect(
        RepositoryExistenceChecker.buildUri(
          forge: AutogenForge.github,
          owner: 'a',
          repository: 'b',
        ).toString(),
        'https://api.github.com/repos/a/b',
      );
      expect(
        RepositoryExistenceChecker.buildUri(
          forge: AutogenForge.gitlab,
          owner: 'group/sub',
          repository: 'b',
        ).toString(),
        'https://gitlab.com/api/v4/projects/group%2Fsub%2Fb',
      );
    });

    test('maps status codes', () async {
      Future<RepositoryCheckStatus> status(int code) async {
        final checker = RepositoryExistenceChecker(
          transport: (uri, headers) async => RepositoryCheckResponse(code),
        );
        return (await checker.check(
          forge: AutogenForge.github,
          owner: 'a',
          repository: 'b',
        )).status;
      }

      expect(await status(200), RepositoryCheckStatus.exists);
      expect(await status(404), RepositoryCheckStatus.notFound);
      expect(await status(500), RepositoryCheckStatus.networkError);
      final throwing = RepositoryExistenceChecker(
        transport: (uri, headers) async => throw Exception('offline'),
      );
      expect(
        (await throwing.check(
          forge: AutogenForge.gitlab,
          owner: 'a',
          repository: 'b',
        )).status,
        RepositoryCheckStatus.networkError,
      );
    });
  });

  test('GitLab autogen renders luaclass.gitlab_android_apk package', () {
    final lua = renderGitlabAutogenLua(
      const GitlabAutogenInput(
        owner: 'group/sub',
        repo: 'app',
        androidPackage: 'org.example.app',
      ),
    );
    expect(lua, contains('require("luaclass.gitlab_android_apk")'));
    expect(lua, contains('owner = "group/sub"'));
    expect(lua, contains('repo = "app"'));
    expect(lua, contains('android_package = "org.example.app"'));
    expect(lua, contains('name = "app"'));
    final metadata = renderGitlabAutogenMetadata(
      const GitlabAutogenInput(
        owner: 'o',
        repo: 'r',
        androidPackage: 'org.example.app',
        displayName: 'Example',
      ),
    );
    expect(metadata, contains('"package_name": "org.example.app"'));
    expect(metadata, contains('"display_name": "Example"'));
  });

  testWidgets('Page 1 lists autogen sources and opens Page 2', (tester) async {
    await tester.pumpWidget(_hub());
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.autogenPasteUrl), findsOneWidget);
    expect(find.text('Paste URL to quick-fill'), findsOneWidget);
    expect(find.byKey(AppKeys.autogenSourceGithub), findsOneWidget);
    expect(find.byKey(AppKeys.autogenSourceGitlab), findsOneWidget);
    expect(find.byKey(AppKeys.githubAutogenOwnerField), findsNothing);

    await tester.tap(find.byKey(AppKeys.autogenSourceGitlab));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.forgeAutogenRoute), findsOneWidget);
    expect(find.byKey(AppKeys.forgeAutogenContextHeader), findsOneWidget);
    expect(find.text('GitLab Android APK autogen'), findsWidgets);
    expect(find.byKey(AppKeys.gitlabAutogenHostField), findsOneWidget);
  });

  testWidgets(
    'paste URL dialog reads clipboard, parses, and opens prefilled Page 2',
    (tester) async {
      var reads = 0;
      await tester.pumpWidget(
        _hub(
          clipboard: () async {
            reads++;
            return 'https://gitlab.com/group/sub/app/-/releases';
          },
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.autogenPasteUrl));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.autogenPasteUrlDialog), findsOneWidget);
      expect(reads, 1);
      final field = tester.widget<TextField>(
        find.byKey(AppKeys.autogenPasteUrlField),
      );
      expect(
        field.controller!.text,
        'https://gitlab.com/group/sub/app/-/releases',
      );

      await tester.tap(find.byKey(AppKeys.autogenPasteUrlDone));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.autogenPasteUrlDialog), findsNothing);
      expect(find.byKey(AppKeys.forgeAutogenRoute), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(AppKeys.githubAutogenOwnerField))
            .controller!
            .text,
        'group/sub',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(AppKeys.githubAutogenRepoField))
            .controller!
            .text,
        'app',
      );
    },
  );

  testWidgets('paste URL dialog shows inline error for invalid URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      _hub(clipboard: () async => throw Exception('denied')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenPasteUrl));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppKeys.autogenPasteUrlField),
      'https://example.com/nope',
    );
    await tester.tap(find.byKey(AppKeys.autogenPasteUrlDone));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.autogenPasteUrlDialog), findsOneWidget);
    expect(
      find.text('This URL does not match a GitHub or GitLab project'),
      findsOneWidget,
    );
  });

  testWidgets('owner / repository are side by side and Check reports states', (
    tester,
  ) async {
    var code = 200;
    final checker = RepositoryExistenceChecker(
      transport: (uri, headers) async {
        expect(
          uri.toString(),
          'https://api.github.com/repos/DUpdateSystem/UpgradeAll',
        );
        return RepositoryCheckResponse(code);
      },
    );
    await tester.pumpWidget(_hub(checker: checker));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceGithub));
    await tester.pumpAndSettle();

    final ownerRect = tester.getRect(
      find.byKey(AppKeys.githubAutogenOwnerField),
    );
    final repoRect = tester.getRect(find.byKey(AppKeys.githubAutogenRepoField));
    final slashRect = tester.getRect(
      find.byKey(AppKeys.autogenOwnerRepoSeparator),
    );
    expect(ownerRect.top, repoRect.top);
    expect(ownerRect.right, lessThanOrEqualTo(slashRect.left));
    expect(slashRect.right, lessThanOrEqualTo(repoRect.left));
    expect(find.text('/'), findsOneWidget);
    final checkRect = tester.getRect(find.byKey(AppKeys.autogenCheckRepo));
    expect(checkRect.top, greaterThanOrEqualTo(ownerRect.bottom));

    await tester.enterText(
      find.byKey(AppKeys.githubAutogenOwnerField),
      'DUpdateSystem',
    );
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenRepoField),
      'UpgradeAll',
    );
    await tester.tap(find.byKey(AppKeys.autogenCheckRepo));
    await tester.pumpAndSettle();
    expect(find.text('Repository exists'), findsOneWidget);

    code = 404;
    await tester.tap(find.byKey(AppKeys.autogenCheckRepo));
    await tester.pumpAndSettle();
    expect(find.text('Repository not found'), findsOneWidget);

    code = 503;
    await tester.tap(find.byKey(AppKeys.autogenCheckRepo));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Could not check the repository'),
      findsOneWidget,
    );
  });

  testWidgets('installed app picker lists, filters, and fills the field', (
    tester,
  ) async {
    final platform = _FakePlatform(
      apps: const <InstalledAppEntry>[
        InstalledAppEntry(
          packageName: 'net.xzos.upgradeall',
          label: 'UpgradeAll',
        ),
        InstalledAppEntry(packageName: 'org.fdroid.fdroid', label: 'F-Droid'),
      ],
    );
    await tester.pumpWidget(_hub(platform: platform));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceGithub));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenPickInstalledApp));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.installedAppPickerDialog), findsOneWidget);
    expect(find.text('UpgradeAll'), findsOneWidget);
    expect(find.text('org.fdroid.fdroid'), findsOneWidget);

    await tester.enterText(
      find.byKey(AppKeys.installedAppPickerSearch),
      'fdroid',
    );
    await tester.pumpAndSettle();
    expect(find.text('UpgradeAll'), findsNothing);
    expect(find.text('F-Droid'), findsOneWidget);

    await tester.tap(
      find.byKey(AppKeys.installedAppPickerRow('org.fdroid.fdroid')),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(AppKeys.githubAutogenAndroidPackageField),
          )
          .controller!
          .text,
      'org.fdroid.fdroid',
    );
  });

  testWidgets('GitHub autogen submits owner, repo and package', (tester) async {
    final getter = _RecordingGithubAdapter();
    await tester.pumpWidget(_hub(getter: getter));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceGithub));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenAndroidPackageField),
      'net.xzos.upgradeall',
    );
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenOwnerField),
      'DUpdateSystem',
    );
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenRepoField),
      'UpgradeAll',
    );
    await tester.tap(find.byKey(AppKeys.previewGithubAutogen));
    await tester.pumpAndSettle();
    expect(getter.input, isNotNull);
    expect(getter.input!.owner, 'DUpdateSystem');
    expect(getter.input!.repo, 'UpgradeAll');
    expect(getter.input!.androidPackage, 'net.xzos.upgradeall');
    expect(
      find.byKey(
        AppKeys.autogenCandidateRow(
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('GitLab autogen previews and writes the generated package', (
    tester,
  ) async {
    final platform = _FakePlatform();
    await tester.pumpWidget(_hub(platform: platform));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenSourceGitlab));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenAndroidPackageField),
      'com.aurora.store',
    );
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenOwnerField),
      'AuroraOSS',
    );
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenRepoField),
      'AuroraStore',
    );
    await tester.tap(find.byKey(AppKeys.previewGithubAutogen));
    await tester.pumpAndSettle();
    const id = 'android/gitlab/AuroraOSS/AuroraStore/com.aurora.store';
    await tester.scrollUntilVisible(
      find.byKey(AppKeys.autogenCandidateRow(id)),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(AppKeys.autogenCandidateRow(id)), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(AppKeys.applyInstalledAutogen),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(AppKeys.applyInstalledAutogen));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.confirmInstalledAutogenApply));
    await tester.pumpAndSettle();
    expect(platform.written, isNotNull);
    expect(platform.written!.owner, 'AuroraOSS');
    expect(platform.written!.repo, 'AuroraStore');
    expect(platform.written!.androidPackage, 'com.aurora.store');
    expect(find.byKey(AppKeys.autogenAppliedRow(id)), findsOneWidget);
  });

  testWidgets('Chinese hub shows 粘贴 URL 快速填写', (tester) async {
    await tester.pumpWidget(_hub(locale: const Locale('zh')));
    await tester.pumpAndSettle();
    expect(find.text('粘贴 URL 快速填写'), findsOneWidget);
  });
}
