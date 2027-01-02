import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/getter_adapter.dart';

class _Adapter extends DemoGetterAdapter {
  _Adapter(this.apps);

  final List<AppSummary> apps;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: apps,
    repositories: const <RepositorySummary>[
      RepositorySummary(id: 'local', priority: 0),
    ],
  );
}

const _apps = <AppSummary>[
  AppSummary(
    id: 'android/ceui.lisa.slinky',
    name: 'Clover',
    repositoryId: 'local',
    installedVersion: '0.2.4',
    latestVersion: 'v0.2.4',
    updateStatus: 'up_to_date',
    hasFreeNetworkWarning: true,
  ),
  AppSummary(
    id: 'android/com.hoptodesk.app',
    name: 'Hoptodesk',
    repositoryId: 'local',
    installedVersion: '1.46.40',
    latestVersion: null,
    updateStatus: 'no_candidates',
    hasFreeNetworkWarning: true,
  ),
];

void main() {
  Future<void> pump(
    WidgetTester tester,
    SourcePermissionGrantStore grants,
  ) async {
    tester.view.physicalSize = const Size(599, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: _Adapter(_apps),
        grants: grants,
        settings: AppSettings()..setLocaleOverride(const Locale('zh')),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('granted network permission is not repeated on library rows', (
    tester,
  ) async {
    final grants = SourcePermissionGrantStore();
    await grants.grantPermission(SourcePermissionIds.network);
    await pump(tester, grants);

    expect(find.textContaining('联网权限'), findsWidgets); // filter chip only
    final clover = find.byKey(AppKeys.appRow('android/ceui.lisa.slinky'));
    expect(
      find.descendant(of: clover, matching: find.textContaining('联网权限')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: clover,
        matching: find.byIcon(Icons.warning_amber_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('missing network permission is explained on library rows', (
    tester,
  ) async {
    await pump(tester, SourcePermissionGrantStore());

    final clover = find.byKey(AppKeys.appRow('android/ceui.lisa.slinky'));
    expect(
      find.descendant(of: clover, matching: find.textContaining('需要网络访问权限')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: clover,
        matching: find.byIcon(Icons.warning_amber_rounded),
      ),
      findsOneWidget,
    );
  });

  testWidgets('no_candidates attention row does not say try again later', (
    tester,
  ) async {
    final grants = SourcePermissionGrantStore();
    await grants.grantPermission(SourcePermissionIds.network);
    await pump(tester, grants);

    expect(find.text('请稍后重试。'), findsNothing);
    expect(find.text('暂未找到可下载的版本'), findsOneWidget);
  });
}
