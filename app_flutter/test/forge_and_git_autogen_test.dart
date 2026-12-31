import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/features/autogen/autogen_platform.dart';
import 'package:upgradeall/features/autogen/autogen_url_parser.dart';
import 'package:upgradeall/features/autogen/forge_autogen_page.dart';
import 'package:upgradeall/features/autogen/installed_autogen_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeAutogenPlatform implements AutogenPlatform {
  GitlabAutogenInput? lastWritten;

  @override
  Future<List<InstalledAppEntry>> listInstalledApps({
    bool includeSystemApps = false,
  }) async => const <InstalledAppEntry>[];

  @override
  Future<InstalledAutogenApplyResult> writeGitlabAutogenPackage(
    GitlabAutogenInput input,
  ) async {
    lastWritten = input;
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

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  group('parseAutogenUrl for Codeberg, Gitea/Forgejo, and Git', () {
    test('parses Codeberg project URLs', () {
      final parsed = parseAutogenUrl(
        'https://codeberg.org/Freeyourgadget/Gadgetbridge/releases',
      );
      expect(parsed, isNotNull);
      expect(parsed!.forge, AutogenForge.codeberg);
      expect(parsed.owner, 'Freeyourgadget');
      expect(parsed.repository, 'Gadgetbridge');
      expect(parsed.host, isNull);
    });

    test('parses Forgejo and self-hosted Gitea URLs', () {
      final forgejo = parseAutogenUrl('https://code.forgejo.org/forgejo/forgejo');
      expect(forgejo, isNotNull);
      expect(forgejo!.forge, AutogenForge.gitea);
      expect(forgejo.owner, 'forgejo');
      expect(forgejo.repository, 'forgejo');
      expect(forgejo.host, 'code.forgejo.org');

      final selfHosted = parseAutogenUrl(
        'https://gitea.internal.example/team/mobile-app.git',
      );
      expect(selfHosted, isNotNull);
      expect(selfHosted!.forge, AutogenForge.gitea);
      expect(selfHosted.owner, 'team');
      expect(selfHosted.repository, 'mobile-app');
      expect(selfHosted.host, 'gitea.internal.example');
    });

    test('parses arbitrary .git, ssh://, git://, and SCP-style Git URLs', () {
      final httpsGit = parseAutogenUrl(
        'https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git',
      );
      expect(httpsGit, isNotNull);
      expect(httpsGit!.forge, AutogenForge.git);
      expect(
        httpsGit.gitUrl,
        'https://git.kernel.org/pub/scm/linux/kernel/git/torvalds/linux.git',
      );

      final sshUrl = parseAutogenUrl(
        'ssh://git@git.company.internal:2222/team/service.git',
      );
      expect(sshUrl, isNotNull);
      expect(sshUrl!.forge, AutogenForge.git);
      expect(
        sshUrl.gitUrl,
        'ssh://git@git.company.internal:2222/team/service.git',
      );

      final scpUrl = parseAutogenUrl('git@git.company.internal:team/service.git');
      expect(scpUrl, isNotNull);
      expect(scpUrl!.forge, AutogenForge.git);
      expect(scpUrl.owner, 'team');
      expect(scpUrl.repository, 'service');
      expect(scpUrl.gitUrl, 'git@git.company.internal:team/service.git');
    });
  });

  group('Lua rendering and display names', () {
    test('renders Codeberg and self-hosted Gitea Lua packages', () {
      final cbLua = renderGiteaAutogenLua(
        const GiteaAutogenInput(
          provider: 'codeberg',
          owner: 'alice',
          repo: 'demo',
          androidPackage: 'org.example.demo',
        ),
      );
      expect(cbLua, contains('require("luaclass.gitea_android_apk")'));
      expect(cbLua, contains('provider = "codeberg"'));
      expect(cbLua, isNot(contains('host =')));

      final giteaLua = renderGiteaAutogenLua(
        const GiteaAutogenInput(
          provider: 'gitea',
          owner: 'alice',
          repo: 'demo',
          androidPackage: 'org.example.demo',
          host: 'https://gitea.example.com',
        ),
      );
      expect(giteaLua, contains('provider = "gitea"'));
      expect(giteaLua, contains('host = "https://gitea.example.com"'));
    });

    test('renders Git tag Lua package with source_id and isolated_ssh_keys', () {
      final gitLua = renderGitTagAutogenLua(
        const GitTagAutogenInput(
          url: 'git@git.company.internal:team/service.git',
          repoSlug: 'service',
          displayName: 'Company Service',
          sourceId: 'git:company',
          isolatedSshKeys: true,
        ),
      );
      expect(gitLua, contains('require("luaclass.git_tags")'));
      expect(gitLua, contains('url = "git@git.company.internal:team/service.git"'));
      expect(gitLua, contains('source_id = "git:company"'));
      expect(gitLua, contains('isolated_ssh_keys = true'));
    });

    test('maps codeberg, gitea, and git source display names', () {
      expect(sourceDisplayName('codeberg'), 'Codeberg');
      expect(sourceDisplayName('gitea'), 'Gitea / Forgejo');
      expect(sourceDisplayName('git'), 'Git (Tags)');
    });
  });

  group('Widget flows', () {
    testWidgets('InstalledAutogenPage lists Codeberg, Gitea/Forgejo, and Git sources', (tester) async {
      await tester.pumpWidget(
        _wrap(
          InstalledAutogenPage(
            getter: const FakeGetterAdapter(),
            platform: _FakeAutogenPlatform(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.autogenSourceCodeberg), findsOneWidget);
      expect(find.byKey(AppKeys.autogenSourceGitea), findsOneWidget);
      expect(find.byKey(AppKeys.autogenSourceGit), findsOneWidget);
    });

    testWidgets('ForgeAutogenPage previews arbitrary Git tag package', (tester) async {
      final platform = _FakeAutogenPlatform();
      await tester.pumpWidget(
        _wrap(
          ForgeAutogenPage(
            getter: const FakeGetterAdapter(),
            forge: AutogenForge.git,
            initialGitUrl: 'https://example.com/org/tool.git',
            platform: platform,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.autogenGitUrlField), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.previewGithubAutogen));
      await tester.pumpAndSettle();

      expect(find.textContaining('git/tool'), findsWidgets);
    });
  });
}
