import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/package_detail/package_detail_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/features/settings/data_backup_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/window_chrome.dart';

Future<AppLocalizations> _l10n(String language) =>
    AppLocalizations.delegate.load(Locale(language));

void main() {
  group('backup permission labels', () {
    test('English labels never expose raw permission IDs', () async {
      final l10n = await _l10n('en');
      expect(
        backupPermissionLabel('allow_free_network', l10n),
        'Internet access for app scripts',
      );
      expect(
        backupPermissionLabel('network:host:api.github.com', l10n),
        'Connect to api.github.com',
      );
      expect(
        backupPermissionLabel('source:github', l10n),
        'Use the GitHub source',
      );
      expect(
        backupPermissionLabel('vendor:custom:thing', l10n),
        'Other permission',
      );
    });

    test('Chinese labels never expose raw permission IDs', () async {
      final l10n = await _l10n('zh');
      expect(backupPermissionLabel('allow_free_network', l10n), '允许应用脚本联网');
      expect(
        backupPermissionLabel('network:host:api.github.com', l10n),
        '连接 api.github.com',
      );
      expect(backupPermissionLabel('source:github', l10n), '使用 GitHub 来源');
      expect(backupPermissionLabel('vendor:custom:thing', l10n), '其他权限');
      // Sanity: helper used elsewhere agrees.
      expect(
        permissionDisplayName('source:github', l10n),
        backupPermissionLabel('source:github', l10n),
      );
    });
  });

  testWidgets('Android host is told the effective dark theme for bar icons', (
    tester,
  ) async {
    final calls = <bool>[];
    const channel = MethodChannel('net.xzos.upgradeall/window');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      if (call.method == 'setSystemBarsDark') calls.add(call.arguments as bool);
      return null;
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
    final settings = AppSettings()..setThemeMode(ThemeMode.dark);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        darkTheme: ThemeData(brightness: Brightness.dark),
        themeMode: ThemeMode.dark,
        home: AppSettingsScope(
          settings: settings,
          child: const WindowChromeSync(child: SizedBox()),
        ),
      ),
    );
    await tester.pump();
    // Widget tests run as Android by default.
    expect(calls, <bool>[true]);

    settings.setThemeMode(ThemeMode.light);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: Brightness.light),
        themeMode: ThemeMode.light,
        home: AppSettingsScope(
          settings: settings,
          child: const WindowChromeSync(child: SizedBox()),
        ),
      ),
    );
    await tester.pump();
    expect(calls.last, isFalse);
  });

  testWidgets('uninstalled app detail says Not installed, not unknown (en)', (
    tester,
  ) async {
    await _openDetail(tester, _notInstalled);
    expect(find.text('unknown'), findsNothing);
    expect(find.text('Not installed'), findsWidgets);
  });

  testWidgets('uninstalled app detail says 未安装 (zh)', (tester) async {
    await _openDetail(tester, _notInstalled, language: 'zh');
    expect(find.text('未知'), findsNothing);
    expect(find.text('未安装'), findsWidgets);
  });

  testWidgets('package detail list can scroll above the 3-button nav bar', (
    tester,
  ) async {
    await _openDetail(tester, _notInstalled);
    final list = tester.widget<ListView>(find.byType(ListView).first);
    final padding = list.padding!.resolve(TextDirection.ltr);
    expect(padding.bottom, greaterThanOrEqualTo(32 + 48));
    final rect = tester.getRect(find.byType(ListView).first);
    expect(rect.bottom, lessThanOrEqualTo(892 - 48));
  });

  testWidgets('pull to refresh on Updates and Library reloads from getter', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(412, 892);
    addTearDown(tester.view.reset);
    final getter = _CountingAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);
    final before = getter.loads;
    await tester.fling(
      find.byType(CustomScrollView).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(getter.loads, greaterThan(before));

    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    expect(find.byType(RefreshIndicator), findsOneWidget);
    final beforeLibrary = getter.loads;
    await tester.fling(
      find.byKey(AppKeys.appsList),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(getter.loads, greaterThan(beforeLibrary));
  });
}

class _CountingAdapter extends DemoGetterAdapter {
  int loads = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    loads++;
    return super.loadSnapshot();
  }
}

class _DetailAdapter extends DemoGetterAdapter {
  _DetailAdapter(this.apps);
  final List<AppSummary> apps;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: 0,
    apps: apps,
    repositories: const <RepositorySummary>[],
  );
}

const _notInstalled = AppSummary(
  id: 'android/github/ekibun/QrCodeScanner/com.inklin.qrcodescanner',
  name: 'QR',
  installedVersion: null,
  latestVersion: '0.2.-1',
  updateStatus: 'not_installed',
  hasFreeNetworkWarning: false,
);

Future<void> _openDetail(
  WidgetTester tester,
  AppSummary app, {
  String language = 'en',
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(412, 892);
  tester.view.padding = const FakeViewPadding(top: 40, bottom: 48);
  tester.view.viewPadding = const FakeViewPadding(top: 40, bottom: 48);
  addTearDown(tester.view.reset);
  final settings = AppSettings()..setLocaleOverride(Locale(language));
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: _DetailAdapter(<AppSummary>[app]),
      settings: settings,
    ),
  );
  await tester.pumpAndSettle();
  PackageDetailPage.open(tester.element(find.byType(Navigator).first), app);
  await tester.pumpAndSettle();
  expect(find.byType(PackageDetailPage), findsOneWidget);
}
