import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/proposed_getter_api.dart';
import 'package:upgradeall/data/source_permission_grants.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/updates/updates_page.dart';
import 'package:upgradeall/shared/device_segments.dart';

Future<void> pumpUpdatesPage(
  WidgetTester tester, {
  DeviceRegistry? devices,
  SourcePermissionGrantStore? grants,
}) async {
  final nav = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    UpgradeAllApp(
      getter: DemoGetterAdapter(),
      devices: devices,
      grants: grants,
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

const fdroid = 'android/app/org.fdroid.fdroid';
const termux = 'android/app/com.termux';
const newpipe = 'android/app/org.schabi.newpipe';
const messages = 'android/app/com.google.android.apps.messaging';

Future<void> openShellDestination(WidgetTester tester, Key key) async {
  if (key == AppKeys.openRepositories) {
    await tester.tap(find.byKey(AppKeys.openDiscover).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSources));
    await tester.pumpAndSettle();
    return;
  }
  if (key == AppKeys.openApps || key == AppKeys.openDownloads) {
    await tester.pumpAndSettle();
    return;
  }
  await tester.tap(
    find.descendant(
      of: find.byKey(AppKeys.shellNavigation),
      matching: find.byKey(key),
    ),
  );
  await tester.pumpAndSettle();
}

/// Pump fixed frames: running tasks animate indefinitely.
/// Tap a widget, scrolling it into view first.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> pumpFrames(WidgetTester tester, [int ms = 1500]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Checkbox checkboxOf(WidgetTester tester, String id) => tester.widget<Checkbox>(
  find.descendant(
    of: find.byKey(AppKeys.rowCheckbox(id)),
    matching: find.byType(Checkbox),
  ),
);

/// GitHub and F-Droid network already granted, so their packages can be
/// included in Update all. Install permissions stay ungranted.
SourcePermissionGrantStore grantedNetworkSources() {
  final store = SourcePermissionGrantStore();
  store.apply(const <PendingGrant>[
    PendingGrant(
      sectionId: 'github',
      sectionTitle: 'GitHub',
      permissionId: SourcePermissionIds.network,
    ),
    PendingGrant(
      sectionId: 'fdroid',
      sectionTitle: 'F-Droid',
      permissionId: SourcePermissionIds.network,
    ),
  ]);
  return store;
}

DeviceRegistry registryWithRemote() => DeviceRegistry(
  DeviceEndpoint(
    device: const DeviceSummary(
      id: kLocalDeviceId,
      displayName: 'Pixel 8',
      endpoint: 'local',
      local: true,
    ),
    getter: DemoGetterAdapter(),
  ),
  remotes: <DeviceEndpoint>[
    DeviceEndpoint(
      device: const DeviceSummary(
        id: 'pc-1',
        displayName: 'xz-desktop',
        endpoint: 'http://192.168.1.20:7420/rpc',
        local: false,
      ),
      getter: DemoGetterAdapter(remote: true),
    ),
  ],
);

void main() {
  /// 412x1600 logical phone: set the test view itself (setSurfaceSize does not
  /// change MediaQuery.size, which drives the window size class).
  Future<void> compactPhone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(599, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> phoneTall(
    WidgetTester tester, {
    Size size = const Size(900, 1600),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }

  testWidgets('selection mode: checklist icon, checkboxes, Update (n)', (
    tester,
  ) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester);

    expect(find.byKey(AppKeys.rowCheckbox(fdroid)), findsNothing);
    await tester.tap(find.byKey(AppKeys.selectPackages));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.selectionBar), findsOneWidget);
    expect(find.text('Select apps'), findsOneWidget);
    expect(checkboxOf(tester, fdroid).value, isFalse);
    final updateButton = tester.widget<FloatingActionButton>(
      find.byKey(AppKeys.updateSelected),
    );
    expect(updateButton.onPressed, isNull);

    await tapVisible(tester, find.byKey(AppKeys.rowCheckbox(fdroid)));
    await tester.pumpAndSettle();
    expect(find.text('1 selected'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.cancelSelection));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.selectionBar), findsNothing);
    expect(find.byKey(AppKeys.rowCheckbox(fdroid)), findsNothing);
    await pumpFrames(tester, 8000);
  });

  testWidgets(
    'Update all auto-checks included rows in gray and excludes pinned and '
    'needs-permissions rows; right side shows progress',
    (tester) async {
      await pumpUpdatesPage(tester, grants: grantedNetworkSources());

      // Permission group is shown separately (install permissions still pending).
      expect(find.text('Needs permissions'), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.updateAll));
      await pumpFrames(tester, 400);

      expect(find.text('Update all'), findsWidgets);
      for (final id in <String>[fdroid, termux, newpipe]) {
        final box = checkboxOf(tester, id);
        expect(box.value, isTrue, reason: id);
        // Gray auto-selected style.
        final scheme = Theme.of(
          tester.element(find.byKey(AppKeys.rowCheckbox(id))),
        ).colorScheme;
        expect(box.fillColor!.resolve(<WidgetState>{}), scheme.outline);
      }
      // Install-permission rows stay out until that permission is granted.
      expect(find.byKey(AppKeys.rowCheckbox(messages)), findsNothing);

      // Right side: progress from the runtime.
      await pumpFrames(tester, 2500);
      expect(find.byKey(AppKeys.rowStatus(fdroid)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(AppKeys.rowStatus(fdroid)),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byKey(AppKeys.rowStatus(fdroid)),
          matching: find.textContaining('%'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(AppKeys.rowStatus(messages)), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(AppKeys.rowStatus(fdroid)),
          matching: find.byType(LinearProgressIndicator),
        ),
        findsNothing,
      );
      await pumpFrames(tester, 8000);
    },
  );

  testWidgets('manual check of permission items then Update runs them', (
    tester,
  ) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester);

    await tester.tap(find.byKey(AppKeys.selectPackages));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(AppKeys.rowCheckbox(newpipe)));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.byKey(AppKeys.rowCheckbox(messages)));
    await tester.pumpAndSettle();
    expect(find.text('2 selected'), findsOneWidget);
    expect(find.text('Update (2)'), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.updateSelected));
    await pumpFrames(tester, 2500);

    for (final id in <String>[newpipe, messages]) {
      expect(checkboxOf(tester, id).value, isTrue, reason: id);
      expect(find.byKey(AppKeys.rowStatus(id)), findsOneWidget, reason: id);
    }
    expect(find.byKey(AppKeys.rowCheckbox(fdroid)), findsNothing);
    await pumpFrames(tester, 8000);
  });

  testWidgets('device segments: dashed dividers labelled with device names, '
      'local first', (tester) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester, devices: registryWithRemote());

    final local = find.byKey(AppKeys.deviceDivider(kLocalDeviceId));
    final remote = find.byKey(AppKeys.deviceDivider('pc-1'));
    expect(local, findsWidgets);
    expect(remote, findsWidgets);
    expect(
      find.descendant(
        of: local.first,
        matching: find.textContaining('Pixel 8'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: remote.first,
        matching: find.textContaining('xz-desktop'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(local.first).dy,
      lessThan(tester.getTopLeft(remote.first).dy),
    );

    // Library is segmented too (lazy list: scroll to the remote segment).
    await openShellDestination(tester, AppKeys.openApps);
    final remoteInLibrary = find.byKey(
      AppKeys.deviceDivider('pc-1'),
      skipOffstage: false,
    );
    await tester.scrollUntilVisible(
      remoteInLibrary,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.byKey(AppKeys.deviceDivider('pc-1')), findsOneWidget);
    expect(find.text('xz-desktop'), findsOneWidget);
  });

  testWidgets('single local device: no device divider', (tester) async {
    await phoneTall(tester);
    await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.deviceDivider(kLocalDeviceId)), findsNothing);
  });

  testWidgets('platform filter chips in Library', (tester) async {
    await phoneTall(tester);
    await tester.pumpWidget(
      UpgradeAllApp(getter: DemoGetterAdapter(), devices: registryWithRemote()),
    );
    await tester.pumpAndSettle();
    await openShellDestination(tester, AppKeys.openApps);

    final cliChip = find.byKey(
      AppKeys.platformFilter('cli'),
      skipOffstage: false,
    );
    expect(cliChip, findsOneWidget);
    expect(find.byKey(AppKeys.appRow(fdroid)), findsOneWidget);
    await Scrollable.ensureVisible(tester.element(cliChip));
    await tester.pumpAndSettle();
    await tester.tap(cliChip);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.appRow(fdroid)), findsNothing);
    expect(find.byKey(AppKeys.appRow('cli/nvchecker/neovim')), findsOneWidget);
  });

  testWidgets('add device (name + RPC URL) is mocked in Sources', (
    tester,
  ) async {
    await phoneTall(tester);
    await tester.pumpWidget(UpgradeAllApp(getter: DemoGetterAdapter()));
    await tester.pumpAndSettle();
    await openShellDestination(tester, AppKeys.openRepositories);

    await tester.tap(find.byKey(AppKeys.sourcesDevicesRow));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add device'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'xz-desktop');
    await tester.enterText(
      find.byType(TextField).at(1),
      'http://192.168.1.20:7420/rpc',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    expect(find.text('xz-desktop'), findsOneWidget);
    expect(find.text('http://192.168.1.20:7420/rpc'), findsOneWidget);
  });

  testWidgets('overview card lists every device when remotes exist', (
    tester,
  ) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester, devices: registryWithRemote());

    expect(find.text('7 updates available · 2 devices'), findsOneWidget);
    final lines = find.byKey(AppKeys.summaryDeviceLines);
    expect(lines, findsOneWidget);
    final texts = tester
        .widgetList<Text>(
          find.descendant(of: lines, matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .toList();
    expect(texts, <String>[
      'Pixel 8 · 4 updates available',
      'xz-desktop · 3 updates available',
    ]);
  });

  testWidgets('overview card shows only the getter status for one device', (
    tester,
  ) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester);
    expect(find.byKey(AppKeys.summaryDeviceLines), findsNothing);
    expect(find.textContaining('devices'), findsNothing);
    expect(
      find.text('Pixel 8 · getter 0.1 · checked 5 min ago'),
      findsOneWidget,
    );
  });

  testWidgets('Updates list bottom spacer has breathing room', (tester) async {
    await compactPhone(tester);
    await pumpUpdatesPage(tester);
    final scrollable = find.byType(Scrollable).last;
    final spacer = find.byKey(AppKeys.listBottomSpacer, skipOffstage: false);
    await tester.scrollUntilVisible(spacer, 400, scrollable: scrollable);
    await tester.pumpAndSettle();
    expect(tester.getSize(spacer).height, greaterThanOrEqualTo(16));
  });

  testWidgets('Library list has clean bottom padding without FAB', (tester) async {
    await compactPhone(tester);
    await tester.pumpWidget(
      UpgradeAllApp(getter: DemoGetterAdapter(), devices: registryWithRemote()),
    );
    await tester.pumpAndSettle();

    final list = tester.widget<ListView>(find.byKey(AppKeys.appsList));
    expect((list.padding! as EdgeInsets).bottom, greaterThanOrEqualTo(24));
    expect(find.byKey(AppKeys.openAddPackage), findsNothing);
    expect(find.byKey(AppKeys.openDiscover), findsWidgets);
  });

  CircularProgressIndicator ringOf(WidgetTester tester, String id) =>
      tester.widget<CircularProgressIndicator>(
        find.descendant(
          of: find.byKey(AppKeys.rowStatus(id)),
          matching: find.byType(CircularProgressIndicator),
        ),
      );

  testWidgets('row ring: indeterminate while checking, determinate once '
      'progress is known; no linear bar', (tester) async {
    await phoneTall(tester);
    await pumpUpdatesPage(tester, grants: grantedNetworkSources());

    await tester.tap(find.byKey(AppKeys.updateAll));
    // Initial data request (demo check takes 600 ms): indeterminate ring.
    await tester.pump(const Duration(milliseconds: 100));
    expect(ringOf(tester, fdroid).value, isNull);
    final sizeBefore = tester.getSize(
      find.descendant(
        of: find.byKey(AppKeys.rowStatus(fdroid)),
        matching: find.byType(CircularProgressIndicator),
      ),
    );

    // Progress data arrived: determinate ring, same size/position, % inside.
    await pumpFrames(tester, 2000);
    final ring = ringOf(tester, fdroid);
    expect(ring.value, isNotNull);
    expect(ring.value, greaterThan(0));
    expect(
      tester.getSize(
        find.descendant(
          of: find.byKey(AppKeys.rowStatus(fdroid)),
          matching: find.byType(CircularProgressIndicator),
        ),
      ),
      sizeBefore,
    );
    expect(
      find.descendant(
        of: find.byKey(AppKeys.rowStatus(fdroid)),
        matching: find.textContaining('%'),
      ),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await pumpFrames(tester, 8000);
  });
}
