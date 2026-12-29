import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/package_detail/package_detail_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/device_segments.dart';
import 'package:upgradeall/shared/widgets.dart';

const _missingId = 'android/app/org.fdroid.fdroid';
const _remoteId = 'pc/github/zed-industries/zed';

class _Adapter extends DemoGetterAdapter {
  _Adapter(this.apps, {super.remote});

  final List<AppSummary> apps;
  final List<String> checked = <String>[];

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async =>
      const <String, PackageFacts>{};

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: apps
        .where((a) => a.updateStatus == 'available' && a.pinVersion == null)
        .length,
    apps: apps,
    repositories: const <RepositorySummary>[
      RepositorySummary(id: 'official', priority: 0),
    ],
  );

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
  }) {
    checked.add(packageId);
    return super.checkPackageForUpdate(
      packageId,
      repositoryId: repositoryId,
      installedVersion: installedVersion,
      pinVersion: pinVersion,
    );
  }
}

AppSummary _missing({
  List<GetterDiagnostic> diagnostics = const <GetterDiagnostic>[
    GetterDiagnostic(
      code: 'startup.installed_inventory_missing',
      message: 'No matching installed inventory item was supplied',
    ),
  ],
}) => AppSummary(
  id: _missingId,
  name: 'Missing app',
  installedVersion: null,
  latestVersion: '9.0.0',
  updateStatus: 'not_installed',
  hasFreeNetworkWarning: false,
  diagnostics: diagnostics,
);

const _current = AppSummary(
  id: 'android/app/com.termux',
  name: 'Current app',
  installedVersion: '1.0.0',
  latestVersion: '1.0.0',
  hasFreeNetworkWarning: false,
);

const _update = AppSummary(
  id: 'android/app/org.schabi.newpipe',
  name: 'Updatable app',
  installedVersion: '1.0.0',
  latestVersion: '2.0.0',
  updateStatus: 'available',
  hasFreeNetworkWarning: false,
);

Finder _summary(String text) => find.descendant(
  of: find.byKey(AppKeys.updateSummary),
  matching: find.textContaining(text),
);

Future<void> _frames(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  Future<void> pump(
    WidgetTester tester,
    _Adapter adapter, {
    DeviceRegistry? devices,
    bool chinese = false,
  }) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()
      ..setLocaleOverride(Locale(chinese ? 'zh' : 'en'));
    await tester.pumpWidget(
      UpgradeAllApp(getter: adapter, devices: devices, settings: settings),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('not-installed apps are visible before the up-to-date group', (
    tester,
  ) async {
    final adapter = _Adapter(<AppSummary>[_current, _missing()]);
    await pump(tester, adapter);

    final header = find.descendant(
      of: find.byType(SectionHeader),
      matching: find.text(en.statusNotInstalled),
    );
    final row = find.byKey(AppKeys.updateRow(_missingId));
    final upToDate = find.text(en.showUpToDate(1));
    expect(header.hitTestable(), findsOneWidget);
    expect(row.hitTestable(), findsOneWidget);
    expect(
      find.ancestor(of: row, matching: find.byType(ExpansionTile)),
      findsNothing,
    );
    expect(find.text(en.sectionAttention), findsNothing);
    expect(upToDate, findsOneWidget);
    expect(tester.getTopLeft(header).dy, lessThan(tester.getTopLeft(row).dy));
    expect(tester.getTopLeft(row).dy, lessThan(tester.getTopLeft(upToDate).dy));
    expect(_summary(en.summaryNotInstalled(1)), findsOneWidget);
    expect(find.text(en.updatesAvailable(0)), findsNothing);
    expect(find.byKey(AppKeys.updateAll), findsNothing);

    await tester.tap(find.text('Missing app'));
    await tester.pumpAndSettle();
    expect(find.byType(PackageDetailView), findsOneWidget);
    expect(find.byKey(AppKeys.checkPackageUpdate(_missingId)), findsOneWidget);
    expect(adapter.checked, isEmpty);

    await tester.tap(find.byKey(AppKeys.checkPackageUpdate(_missingId)));
    await _frames(tester, 1000);
    expect(adapter.checked, <String>[_missingId]);
    await _frames(tester, 8000);
  });

  testWidgets('Chinese summary reports not-installed apps', (tester) async {
    await pump(
      tester,
      _Adapter(<AppSummary>[_missing(diagnostics: const <GetterDiagnostic>[])]),
      chinese: true,
    );
    expect(find.text('未安装'), findsWidgets);
    expect(find.text('1 个软件包未安装'), findsOneWidget);
    expect(find.text(zh.updatesAvailable(0)), findsNothing);
    expect(
      find.byKey(AppKeys.updateRow(_missingId)).hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('Update all excludes not-installed apps', (tester) async {
    final adapter = _Adapter(<AppSummary>[_missing(), _update, _current]);
    await pump(tester, adapter);
    expect(_summary(en.updatesAvailable(1)), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.updateAll));
    await _frames(tester, 1000);
    expect(adapter.checked, <String>[_update.id]);
    expect(find.byKey(AppKeys.rowCheckbox(_missingId)), findsNothing);
    await _frames(tester, 8000);
  });

  testWidgets('real errors stay in Needs attention', (tester) async {
    await pump(
      tester,
      _Adapter(<AppSummary>[
        _missing(
          diagnostics: const <GetterDiagnostic>[
            GetterDiagnostic(
              code: 'startup.package_eval_failed',
              message: 'evaluation failed',
            ),
          ],
        ),
      ]),
    );
    expect(find.text(en.sectionAttention), findsOneWidget);
    expect(find.text('evaluation failed'), findsOneWidget);
    expect(_summary(en.updatesAvailable(0)), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, _Adapter(<AppSummary>[_current]));
    expect(_summary(en.updatesAvailable(0)), findsOneWidget);
    expect(find.text(en.statusNotInstalled), findsNothing);
  });

  testWidgets('device status lines report not-installed apps per device', (
    tester,
  ) async {
    final local = _Adapter(<AppSummary>[_missing()]);
    final remote = _Adapter(<AppSummary>[
      AppSummary(
        id: _remoteId,
        name: 'Zed',
        installedVersion: '1.0.0',
        latestVersion: '1.0.0',
        hasFreeNetworkWarning: false,
      ),
    ], remote: true);
    await pump(
      tester,
      local,
      devices: DeviceRegistry(
        DeviceEndpoint(
          device: const DeviceSummary(
            id: kLocalDeviceId,
            displayName: 'Pixel 8',
            endpoint: 'local',
            local: true,
          ),
          getter: local,
        ),
        remotes: <DeviceEndpoint>[
          DeviceEndpoint(
            device: const DeviceSummary(
              id: 'pc-1',
              displayName: 'Desktop',
              endpoint: 'http://192.168.1.20:7420/rpc',
              local: false,
            ),
            getter: remote,
          ),
        ],
      ),
    );
    expect(find.text('Pixel 8 · 1 package not installed'), findsOneWidget);
    expect(find.text('Desktop · ${en.updatesAvailable(0)}'), findsOneWidget);
    expect(
      find.text('1 package not installed · ${en.deviceCount(2)}'),
      findsOneWidget,
    );
  });
}
