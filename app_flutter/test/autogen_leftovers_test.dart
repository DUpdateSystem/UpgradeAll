import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/features/autogen/autogen_skipped_tile.dart';
import 'package:upgradeall/features/autogen/installed_autogen_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

const coveredId = 'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall';

class _CoveredGithubAdapter extends FakeGetterAdapter {
  @override
  Future<InstalledAutogenPreview> previewGithubAutogen(
    GithubAutogenPreviewInput input,
  ) async {
    return InstalledAutogenPreview.fromJson(<String, Object?>{
      'operation': 'github.autogen.preview',
      'target_repo_id': 'autogen',
      'target_repo_path':
          '/data/user/0/net.xzos.upgradeall/files/getter/repo/autogen',
      'summary': <String, Object?>{
        'candidate_count': 0,
        'skipped_count': 1,
        'write_count': 0,
        'delete_count': 0,
      },
      'candidates': <Object?>[],
      'skipped': <Object?>[
        <String, Object?>{
          'package_id': coveredId,
          'reason': 'covered_by_higher_priority_repo',
          'covering_repo_id': 'upgradeall-official',
        },
      ],
      'diagnostics': <Object?>[],
    });
  }
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Future<void> _openGithubAndPreview(WidgetTester tester) async {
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
}

void main() {
  testWidgets('covered package offers to open the existing package', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(InstalledAutogenPage(getter: _CoveredGithubAdapter())),
    );
    await _openGithubAndPreview(tester);
    await tester.scrollUntilVisible(
      find.byKey(AppKeys.autogenSkipRow(coveredId)),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining('covered_by_higher_priority_repo'),
      findsNothing,
    );
    expect(
      find.textContaining('Already provided by Official package catalog'),
      findsOneWidget,
    );
    expect(find.byKey(AutogenSkipKeys.open(coveredId)), findsOneWidget);
    expect(find.text('No new apps to add · 1 not added'), findsOneWidget);
    expect(find.textContaining('candidates'), findsNothing);
    expect(find.textContaining('/data/user/0/'), findsNothing);
  });

  testWidgets('editing a field clears the stale preview', (tester) async {
    await tester.pumpWidget(
      _app(InstalledAutogenPage(getter: _CoveredGithubAdapter())),
    );
    await _openGithubAndPreview(tester);
    expect(find.byKey(AppKeys.installedAutogenPreview), findsOneWidget);
    await tester.enterText(
      find.byKey(AppKeys.githubAutogenRepoField),
      'UpgradeAll2',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.installedAutogenPreview), findsNothing);
  });
}
