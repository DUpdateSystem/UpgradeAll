import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/getter_adapter.dart';

const package = {
  'repository_id': 'local',
  'package_id': 'generic/example',
  'display_name': 'Example',
  'platforms': ['android', 'linux'],
};

class _Getter extends FakeGetterAdapter {
  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: [
      AppSummary.fromStartupJson({
        ...package,
        'name': 'Example',
        'warning': {'free_network': false},
        'update_status': 'not_installed',
        'diagnostics': [],
      }),
    ],
    repositories: const [],
  );
}

void main() {
  test('Discover finds the same package by either platform tag', () {
    final entry = RepositoryPackageEntry.fromJson(package);
    expect(entry.matches('Linux'), isTrue);
    expect(entry.matches('ANDROID'), isTrue);
    expect(entry.matches('windows'), isFalse);
  });

  testWidgets('one shared ID stays visible under either platform filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: _Getter(),
        initialDestination: ShellDestination.library,
      ),
    );
    await tester.pumpAndSettle();
    for (final tag in ['android', 'linux']) {
      final filter = find.byKey(
        AppKeys.platformFilter(tag),
        skipOffstage: false,
      );
      expect(filter, findsOneWidget);
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.appRow('generic/example')), findsOneWidget);
    }
  });
}
