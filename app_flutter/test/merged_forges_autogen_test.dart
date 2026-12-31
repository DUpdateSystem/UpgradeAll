import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/features/autogen/autogen_platform.dart';
import 'package:upgradeall/features/autogen/autogen_url_parser.dart';
import 'package:upgradeall/features/autogen/installed_autogen_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('net.xzos.upgradeall/autogen_platform');

  final cases = <(String, AutogenForge, String, String)>[
    (
      'https://gitee.com/alice/demo.git',
      AutogenForge.gitee,
      'gitee',
      'owner = "alice"',
    ),
    (
      'https://bitbucket.org/alice/demo',
      AutogenForge.bitbucket,
      'bitbucket',
      'repo = "demo"',
    ),
    (
      'https://dev.azure.com/alice/tools/_git/demo',
      AutogenForge.azureDevops,
      'azure_devops',
      'project = "tools"',
    ),
    (
      'https://azure.example.com/alice/tools/_git/demo',
      AutogenForge.azureDevops,
      'azure_devops',
      'host = "azure.example.com"',
    ),
    (
      'https://sourceforge.net/projects/demo',
      AutogenForge.sourceforge,
      'sourceforge',
      'project = "demo"',
    ),
    (
      'https://savannah.nongnu.org/projects/demo',
      AutogenForge.savannah,
      'savannah',
      'group = "nongnu"',
    ),
    (
      'https://launchpad.net/demo',
      AutogenForge.launchpad,
      'launchpad',
      'project = "demo"',
    ),
    (
      'https://ourproject.org/projects/demo',
      AutogenForge.ourproject,
      'ourproject',
      'project = "demo"',
    ),
  ];

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  for (var i = 0; i < cases.length; i++) {
    final (url, forge, provider, expected) = cases[i];

    test('writes parsed URL using its own forge: $url', () async {
      final parsed = parseAutogenUrl(url)!;
      expect(parsed.forge, forge);
      Map<Object?, Object?>? written;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            written = call.arguments as Map<Object?, Object?>;
            return jsonEncode(<String, Object?>{
              'ok': true,
              'data': <String, Object?>{
                'target_repo_id': 'autogen',
                'applied_count': 1,
                'applied': <Object?>[],
              },
            });
          });

      final input = AdditionalForgeAutogenInput(
        provider: AdditionalForgeAutogenInput.providerFor(parsed.forge)!,
        owner: parsed.owner,
        repo: parsed.repository,
        project: parsed.project,
        host: parsed.host,
        androidPackage: 'org.example.demo',
      );
      const AutogenPlatform platform = MethodChannelAutogenPlatform();
      await platform.writeAdditionalForgeAutogenPackage(input);
      expect(written, isNotNull);
      expect(written!['provider'], provider);
      final lua = written!['lua']! as String;
      expect(lua, contains('require("luaclass.${provider}_releases")'));
      expect(lua, contains(expected));
      expect(input.packageId, startsWith('android/$provider/'));
    });
  }

  testWidgets('pasting a Gitee URL previews a Gitee package', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: InstalledAutogenPage(
          getter: const FakeGetterAdapter(),
          clipboardReader: () async => 'https://gitee.com/alice/demo',
          platform: const MethodChannelAutogenPlatform(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.autogenPasteUrl));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(AppKeys.autogenPasteUrlField),
      'https://gitee.com/alice/demo',
    );
    await tester.tap(find.byKey(AppKeys.autogenPasteUrlDone));
    await tester.pumpAndSettle();

    expect(find.text('Gitee'), findsWidgets);
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenAndroidPackageField),
      'org.example.demo',
    );
    await tester.ensureVisible(find.byKey(AppKeys.previewGithubAutogen));
    await tester.tap(find.byKey(AppKeys.previewGithubAutogen));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('android/gitee/alice/demo/org.example.demo'),
      findsWidgets,
    );
  });
}
