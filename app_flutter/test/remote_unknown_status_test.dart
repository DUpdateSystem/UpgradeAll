import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/data/remote_getter_rpc.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/updates/updates_page.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/device_segments.dart';
import 'package:upgradeall/shared/package_display.dart';
import 'package:upgradeall/shared/widgets.dart';

const _remoteId = 'cli/gentoo/foo';

class _LocalAdapter extends DemoGetterAdapter {
  _LocalAdapter(this.apps);

  final List<AppSummary> apps;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'ready',
    updateCount: apps
        .where((a) => a.updateStatus == 'available' && a.pinVersion == null)
        .length,
    apps: apps,
    repositories: const <RepositorySummary>[],
  );

  @override
  Future<Map<String, PackageFacts>> loadPackageFacts() async =>
      const <String, PackageFacts>{};
}

class _RemoteAdapter extends DemoGetterAdapter {
  _RemoteAdapter(this.apps) : super(remote: true);

  final List<AppSummary> apps;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'Remote getter pc',
    updateCount: 0,
    apps: apps,
    repositories: const <RepositorySummary>[],
    updateStatusKnown: false,
  );
}

const _localCurrent = AppSummary(
  id: 'android/app/com.termux',
  name: 'Current app',
  installedVersion: '1.0.0',
  latestVersion: '1.0.0',
  hasFreeNetworkWarning: false,
);

AppSummary _remoteUnknown() => const AppSummary(
  id: _remoteId,
  name: 'gentoo/foo',
  installedVersion: null,
  latestVersion: null,
  hasFreeNetworkWarning: false,
  updateStatus: 'unknown',
);

DeviceRegistry _registry(GetterAdapter local, GetterAdapter remote) =>
    DeviceRegistry(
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
    );

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  test('unknown status has plain labels', () {
    expect(displayUpdateStatus('unknown', en), 'Status unknown');
    expect(displayUpdateStatus('unknown', zh), '状态未知');
    expect(appSummaryLine(_remoteUnknown(), en), 'Status unknown');
    expect(appSummaryLine(_remoteUnknown(), zh), '状态未知');
  });

  test('remote world.list packages are unknown, not up to date', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((socket) {
      socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen((line) {
            final request = jsonDecode(line) as Map<String, Object?>;
            socket.write(
              '${jsonEncode(<String, Object?>{
                'jsonrpc': '2.0',
                'id': request['id'],
                'result': <String, Object?>{
                  'entries': <Object?>[
                    <String, Object?>{'package_id': _remoteId, 'repository': 'gentoo'},
                  ],
                },
              })}\n',
            );
            socket.close();
          });
    });
    addTearDown(server.close);
    final snapshot = await RemoteGetterAdapter(
      RemoteGetterRpcClient(parseRemoteEndpoint('127.0.0.1:${server.port}')!),
      displayName: 'pc',
    ).loadSnapshot();
    expect(snapshot.updateStatusKnown, isFalse);
    expect(snapshot.apps.single.updateStatus, 'unknown');
    expect(snapshot.updateCount, 0);
  });

  Future<void> pump(
    WidgetTester tester,
    DeviceRegistry devices, {
    bool chinese = false,
  }) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()
      ..setLocaleOverride(Locale(chinese ? 'zh' : 'en'));
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: devices.local.getter,
        devices: devices,
        settings: settings,
        navigatorKey: nav,
      ),
    );
    await tester.pumpAndSettle();
    final shell = ShellScope.read(
      tester.element(find.byKey(AppKeys.appsRoute)),
    );
    nav.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => ShellScope(controller: shell, child: const UpdatesPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('remote packages appear in a visible unknown section', (
    tester,
  ) async {
    await pump(
      tester,
      _registry(
        _LocalAdapter(const <AppSummary>[_localCurrent]),
        _RemoteAdapter(<AppSummary>[_remoteUnknown()]),
      ),
    );

    final header = find.descendant(
      of: find.byType(SectionHeader),
      matching: find.text(en.updateStatusUnknown),
    );
    final row = find.byKey(AppKeys.updateRow(_remoteId));
    expect(header.hitTestable(), findsOneWidget);
    expect(row.hitTestable(), findsOneWidget);
    expect(
      find.ancestor(of: row, matching: find.byType(ExpansionTile)),
      findsNothing,
    );
    expect(
      tester.getTopLeft(row).dy,
      lessThan(tester.getTopLeft(find.text(en.showUpToDate(1))).dy),
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.updateSummary),
        matching: find.text('${en.summaryUnknown(1)} · ${en.deviceCount(2)}'),
      ),
      findsOneWidget,
    );
    expect(find.text(en.updatesAvailable(0)), findsNothing);
    expect(find.text('Desktop · ${en.summaryUnknown(1)}'), findsOneWidget);
    expect(find.text('Pixel 8 · ${en.updatesAvailable(0)}'), findsOneWidget);
    expect(find.byKey(AppKeys.updateAll), findsNothing);
  });

  testWidgets('Chinese summary says the remote status is unknown', (
    tester,
  ) async {
    await pump(
      tester,
      _registry(
        _LocalAdapter(const <AppSummary>[_localCurrent]),
        _RemoteAdapter(<AppSummary>[_remoteUnknown()]),
      ),
      chinese: true,
    );
    expect(find.textContaining('1 个软件包状态未知'), findsWidgets);
    expect(find.text(zh.updatesAvailable(0)), findsNothing);
    expect(find.text('状态未知'), findsWidgets);
  });

  testWidgets('unreachable remote with no packages is not called up to date', (
    tester,
  ) async {
    await pump(
      tester,
      _registry(
        _LocalAdapter(const <AppSummary>[_localCurrent]),
        _RemoteAdapter(const <AppSummary>[]),
      ),
    );
    expect(find.text('Desktop · ${en.updateStatusUnknown}'), findsOneWidget);
    expect(find.text('Desktop · ${en.updatesAvailable(0)}'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(AppKeys.updateSummary),
        matching: find.text('${en.updateStatusUnknown} · ${en.deviceCount(2)}'),
      ),
      findsOneWidget,
    );
    expect(find.text(en.updatesAvailable(0)), findsNothing);
  });
}
