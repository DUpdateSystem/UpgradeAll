import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/linux/linux_getter_adapter.dart';
import 'package:upgradeall/shared/horizontal_chip_bar.dart';
import 'package:upgradeall/shared/split_pane.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  Size size, {
  AppSettings? settings,
  ShellDestination destination = ShellDestination.library,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    UpgradeAllApp(
      key: UniqueKey(),
      getter: DemoGetterAdapter(),
      settings: settings,
      initialDestination: destination,
    ),
  );
  await tester.pumpAndSettle();
}

ScrollableState _stripScrollable(WidgetTester tester) {
  final strip = find.byType(HorizontalScrollStrip).first;
  return tester.state<ScrollableState>(
    find.descendant(of: strip, matching: find.byType(Scrollable)).first,
  );
}

double _widthOf(WidgetTester tester, Key key) =>
    tester.getSize(find.byKey(key)).width;

Future<void> _dragDivider(WidgetTester tester, Key divider, double dx) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(divider)),
    kind: PointerDeviceKind.mouse,
  );
  const steps = 8;
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(dx / steps, 0));
    await tester.pump();
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _doubleClick(WidgetTester tester, Key divider) async {
  final center = tester.getCenter(find.byKey(divider));
  await tester.tapAt(center, kind: PointerDeviceKind.mouse);
  await tester.pump(const Duration(milliseconds: 60));
  await tester.tapAt(center, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('filter chips scroll with a mouse drag on desktop', (
    tester,
  ) async {
    await _pumpApp(tester, const Size(420, 860));
    final position = _stripScrollable(tester).position;
    expect(position.maxScrollExtent, greaterThan(0));
    expect(position.pixels, 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(HorizontalScrollStrip).first),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 6; i++) {
      await gesture.moveBy(const Offset(-20, 0));
      await tester.pump();
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(0));
  });

  testWidgets('filter chips scroll horizontally with a vertical mouse wheel', (
    tester,
  ) async {
    await _pumpApp(tester, const Size(420, 860));
    final position = _stripScrollable(tester).position;
    final center = tester.getCenter(find.byType(HorizontalScrollStrip).first);

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(pointer.hover(center));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 60)));
    await tester.pumpAndSettle();
    expect(position.pixels, closeTo(60, 0.1));

    // Scrolling back up returns to the start and clamps at the edge.
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, -400)));
    await tester.pumpAndSettle();
    expect(position.pixels, 0);

    // Past the end clamps to maxScrollExtent.
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 5000)));
    await tester.pumpAndSettle();
    expect(position.pixels, position.maxScrollExtent);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sidebar divider resizes, morphs to icon rail and back', (
    tester,
  ) async {
    final settings = AppSettings();
    await _pumpApp(tester, const Size(1440, 900), settings: settings);
    final sidebar = AppKeys.shellNavigation;
    expect(_widthOf(tester, sidebar), SidebarMetrics.expandedDefault);
    expect(find.byKey(AppKeys.sidebarSplitDivider), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(sidebar), matching: find.text('Settings')),
      findsOneWidget,
    );

    await _dragDivider(tester, AppKeys.sidebarSplitDivider, 40);
    final widened = _widthOf(tester, sidebar);
    expect(widened, greaterThan(SidebarMetrics.expandedDefault + 20));
    expect(widened, lessThanOrEqualTo(SidebarMetrics.expandedDefault + 40));
    expect(settings.sidebarWidth, closeTo(widened, 0.5));

    // Drag narrower than the collapse threshold: icon-only rail.
    await _dragDivider(tester, AppKeys.sidebarSplitDivider, -180);
    expect(_widthOf(tester, sidebar), SidebarMetrics.railWidth);
    expect(settings.sidebarWidth, SidebarMetrics.railWidth);
    expect(
      find.descendant(of: find.byKey(sidebar), matching: find.text('Settings')),
      findsNothing,
    );
    expect(find.byKey(AppKeys.openSettings), findsOneWidget);
    expect(find.byTooltip('Settings'), findsWidgets);

    // Drag the rail wider than the expand threshold: labelled sidebar again.
    await _dragDivider(tester, AppKeys.sidebarSplitDivider, 160);
    expect(_widthOf(tester, sidebar), greaterThanOrEqualTo(180));
    expect(
      find.descendant(of: find.byKey(sidebar), matching: find.text('Settings')),
      findsOneWidget,
    );

    await _doubleClick(tester, AppKeys.sidebarSplitDivider);
    expect(settings.sidebarWidth, isNull);
    expect(_widthOf(tester, sidebar), SidebarMetrics.expandedDefault);
  });

  testWidgets(
    'sidebar width persists across restart and survives narrow windows',
    (tester) async {
      final dir = Directory.systemTemp.createTempSync('upa_panes_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/appearance.json');
      final first = LinuxAppSettings(file: file);
      await tester.runAsync(first.restore);
      await _pumpApp(tester, const Size(1440, 900), settings: first);
      await _dragDivider(tester, AppKeys.sidebarSplitDivider, -60);
      final saved = first.sidebarWidth;
      expect(saved, isNotNull);
      expect(saved, lessThan(SidebarMetrics.expandedDefault - 30));
      expect(saved, greaterThanOrEqualTo(SidebarMetrics.expandedMin));
      expect(_widthOf(tester, AppKeys.shellNavigation), closeTo(saved!, 0.5));

      final second = LinuxAppSettings(file: file);
      await tester.runAsync(second.restore);
      expect(second.sidebarWidth, closeTo(saved, 0.01));
      await _pumpApp(tester, const Size(1440, 900), settings: second);
      expect(_widthOf(tester, AppKeys.shellNavigation), closeTo(saved, 1));

      // Narrow window hides the side navigation preference visually only.
      tester.view.physicalSize = const Size(420, 860);
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.sidebarSplitDivider), findsNothing);
      expect(second.sidebarWidth, closeTo(saved, 0.01));
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpAndSettle();
      expect(_widthOf(tester, AppKeys.shellNavigation), closeTo(saved, 1));
    },
  );

  testWidgets('library split divider resizes list pane, persists and clamps', (
    tester,
  ) async {
    final settings = AppSettings();
    await _pumpApp(tester, const Size(1440, 900), settings: settings);
    final divider = AppKeys.librarySplitDivider;
    expect(find.byKey(divider), findsOneWidget);
    final list = find.byKey(AppKeys.appsList);
    final before = tester.getSize(list).width;

    await _dragDivider(tester, divider, 80);
    final after = tester.getSize(list).width;
    expect(after, greaterThan(before + 50));
    expect(after, lessThanOrEqualTo(before + 80));
    expect(settings.libraryListWidth, isNotNull);

    // Shrink the window: list pane clamps so the detail pane keeps room.
    tester.view.physicalSize = const Size(900, 800);
    await tester.pumpAndSettle();
    final dividerLeft = tester.getTopLeft(find.byKey(divider)).dx;
    final windowRight = 900.0;
    expect(
      windowRight - dividerLeft,
      greaterThanOrEqualTo(ListPaneMetrics.minDetailWidth - 1),
    );
    expect(settings.libraryListWidth, closeTo(after, 2));

    tester.view.physicalSize = const Size(1440, 900);
    await tester.pumpAndSettle();
    expect(tester.getSize(list).width, closeTo(after, 2));

    await _doubleClick(tester, divider);
    expect(settings.libraryListWidth, isNull);
    expect(tester.getSize(list).width, closeTo(before, 2));
  });

  test(
    'pane width preferences round-trip through Linux appearance storage',
    () async {
      final dir = Directory.systemTemp.createTempSync('upa_panes_store_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/appearance.json');
      final settings = LinuxAppSettings(file: file);
      await settings.restore();
      settings.setSidebarWidth(80);
      settings.setLibraryListWidth(333);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final reopened = LinuxAppSettings(file: file);
      await reopened.restore();
      expect(reopened.sidebarWidth, 80);
      expect(reopened.libraryListWidth, 333);
      reopened.setSidebarWidth(null);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final reset = LinuxAppSettings(file: file);
      await reset.restore();
      expect(reset.sidebarWidth, isNull);
    },
  );
}
