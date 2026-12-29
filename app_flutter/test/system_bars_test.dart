import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/shared/window_size.dart';

const _shotDir = '/var/tmp/upa-systembars/shots';
const _boundary = ValueKey<String>('shot-boundary');

/// Phone with a status bar, a 3-button navigation bar and, in landscape, a
/// side navigation bar.
void _phone(
  WidgetTester tester, {
  Size size = const Size(412, 892),
  FakeViewPadding padding = const FakeViewPadding(top: 40, bottom: 48),
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
}

Widget _framed(Widget child, {Widget? background}) => RepaintBoundary(
  key: _boundary,
  child: Stack(
    fit: StackFit.expand,
    textDirection: TextDirection.ltr,
    children: <Widget>[?background, child],
  ),
);

Future<ui.Image> _capture(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final image = await boundary.toImage(pixelRatio: 1);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  Directory(_shotDir).createSync(recursive: true);
  File('$_shotDir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  return image;
}

Future<Color> _pixel(ui.Image image, int x, int y) async {
  final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
  final i = (y * image.width + x) * 4;
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

/// A background that changes along both axes, so any fixed-color strip or
/// seam shows up as pixels that do not match it.
class _Rainbow extends StatelessWidget {
  const _Rainbow();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFFFF0000),
          Color(0xFFFFFF00),
          Color(0xFF00FF00),
          Color(0xFF00FFFF),
          Color(0xFF0000FF),
          Color(0xFFFF00FF),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('navigator fills the window behind every system bar', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _framed(UpgradeAllApp(getter: DemoGetterAdapter())),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(Navigator).first),
      const Rect.fromLTWH(0, 0, 412, 892),
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('bars blend with app bar and NavigationBar ($brightness)', (
      tester,
    ) async {
      _phone(tester);
      final settings = AppSettings()
        ..setThemeMode(
          brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light,
        );
      await tester.pumpWidget(
        _framed(UpgradeAllApp(getter: DemoGetterAdapter(), settings: settings)),
      );
      await tester.pumpAndSettle();

      final appBar = tester.getRect(find.byType(AppBar).first);
      expect(appBar.top, 0, reason: 'app bar starts at the top edge');
      final navBar = tester.getRect(find.byType(NavigationBar));
      expect(navBar.bottom, 892, reason: 'NavigationBar reaches the bottom');
      // Destinations stay above the 3-button bar.
      final destination = tester.getRect(find.byKey(AppKeys.openUpdates));
      expect(destination.bottom, lessThanOrEqualTo(892 - 48));

      final image = await tester.runAsync(
        () => _capture(tester, 'updates-${brightness.name}'),
      );
      final top = await tester.runAsync(() => _pixel(image!, 206, 4));
      final belowStatus = await tester.runAsync(() => _pixel(image!, 206, 44));
      expect(top, belowStatus, reason: 'status bar area matches the app bar');
      final bottom = await tester.runAsync(() => _pixel(image!, 4, 888));
      final aboveNav = await tester.runAsync(() => _pixel(image!, 4, 892 - 52));
      expect(bottom, aboveNav, reason: 'system nav area matches NavigationBar');
      expect(top!.a, 1);
    });
  }

  testWidgets('scrolled-under app bar color continues behind the status bar', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _framed(UpgradeAllApp(getter: DemoGetterAdapter())),
    );
    await tester.pumpAndSettle();
    final before = await tester.runAsync(() => _capture(tester, 'updates-top'));
    final beforeTop = await tester.runAsync(() => _pixel(before!, 206, 4));
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pumpAndSettle();
    final image = await tester.runAsync(
      () => _capture(tester, 'updates-scrolled'),
    );
    final top = await tester.runAsync(() => _pixel(image!, 206, 4));
    final below = await tester.runAsync(() => _pixel(image!, 206, 44));
    expect(top, below);
    expect(top, isNot(beforeTop), reason: 'scrolled-under tint applied');
  });

  testWidgets('pushed page background reaches the bottom system bar', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _framed(UpgradeAllApp(getter: DemoGetterAdapter())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings));
    await tester.pumpAndSettle();
    final image = await tester.runAsync(() => _capture(tester, 'settings'));
    final bottom = await tester.runAsync(() => _pixel(image!, 4, 888));
    final above = await tester.runAsync(() => _pixel(image!, 4, 892 - 60));
    expect(bottom, above);
    final list = tester.getRect(find.byKey(AppKeys.settingsShell));
    expect(list.bottom, lessThanOrEqualTo(892 - 48));
  });

  testWidgets('landscape side navigation bar sits over the page surface', (
    tester,
  ) async {
    _phone(
      tester,
      size: const Size(892, 412),
      padding: const FakeViewPadding(top: 40, right: 48),
    );
    await tester.pumpWidget(
      _framed(UpgradeAllApp(getter: DemoGetterAdapter())),
    );
    await tester.pumpAndSettle();
    final settings = find.byKey(AppKeys.openSettings);
    await tester.ensureVisible(settings);
    await tester.pumpAndSettle();
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);
    final image = await tester.runAsync(
      () => _capture(tester, 'settings-landscape'),
    );
    final edge = await tester.runAsync(() => _pixel(image!, 888, 300));
    final inside = await tester.runAsync(() => _pixel(image!, 892 - 60, 300));
    expect(edge, inside);
    expect(tester.getRect(find.byType(Navigator).first).right, 892);
  });

  testWidgets('a non-solid background shows through behind the bars', (
    tester,
  ) async {
    _phone(
      tester,
      padding: const FakeViewPadding(top: 40, bottom: 48, left: 12, right: 8),
    );
    // Reference: the background alone.
    await tester.pumpWidget(
      _framed(const SizedBox.expand(), background: const _Rainbow()),
    );
    final reference = await tester.runAsync(
      () => _capture(tester, 'background-reference'),
    );

    // The future custom background sits behind the app; pages that would
    // show it paint no flat color of their own.
    await tester.pumpWidget(
      _framed(
        MaterialApp(
          builder: (_, child) => AdaptiveWindow(child: child!),
          home: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: const Text('Title'),
            ),
            body: const SafeSystemInsets(child: SizedBox.expand()),
          ),
        ),
        background: const _Rainbow(),
      ),
    );
    await tester.pumpAndSettle();
    final image = await tester.runAsync(
      () => _capture(tester, 'background-through-bars'),
    );
    for (final (x, y) in const <(int, int)>[
      (206, 4), // behind the status bar
      (206, 888), // behind the navigation bar
      (2, 450), // behind the left cutout inset
      (409, 450), // behind the right cutout inset
      (206, 450), // page middle
    ]) {
      final got = await tester.runAsync(() => _pixel(image!, x, y));
      final want = await tester.runAsync(() => _pixel(reference!, x, y));
      expect(got, want, reason: 'pixel ($x, $y) shows the background');
    }
    expect(
      tester.getRect(find.byType(Navigator).first),
      const Rect.fromLTWH(0, 0, 412, 892),
    );
  });
}
