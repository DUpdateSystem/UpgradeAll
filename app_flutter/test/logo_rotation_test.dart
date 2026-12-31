import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/launch_logo.dart';
import 'package:upgradeall/shared/upgradeall_logo.dart';

class _GatedGetterAdapter extends FakeGetterAdapter {
  final Completer<void> gate = Completer<void>();

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    await gate.future;
    return super.loadSnapshot();
  }
}

Finder _part(Finder logo, Key key) {
  final part = find.descendant(of: logo, matching: find.byKey(key));
  if (key == UpgradeAllLogo.refreshGlyphKey) {
    return find.descendant(of: part, matching: find.byType(CustomPaint));
  }
  return part;
}

// Position of the top-left corner of a logo layer relative to the logo.
Offset _corner(WidgetTester tester, Finder logo, Key key) {
  final layer = tester.renderObject<RenderBox>(_part(logo, key));
  final outer = tester.renderObject<RenderBox>(logo);
  return outer.globalToLocal(layer.localToGlobal(Offset.zero));
}

void _expectCorner(WidgetTester tester, Finder logo, Key key, Offset expected) {
  final actual = _corner(tester, logo, key);
  expect(
    (actual - expected).distance,
    lessThan(0.01),
    reason: 'Unexpected corner for $key: $actual',
  );
}

void _expectRefreshOnly(
  WidgetTester tester,
  Finder logo, {
  required bool rotated,
}) {
  final size = tester.getSize(logo);
  for (final key in <Key>[
    UpgradeAllLogo.backgroundKey,
    UpgradeAllLogo.checkKey,
  ]) {
    _expectCorner(tester, logo, key, Offset.zero);
    final bottomRight = _part(logo, key);
    final layer = tester.renderObject<RenderBox>(bottomRight);
    final outer = tester.renderObject<RenderBox>(logo);
    final actual = outer.globalToLocal(
      layer.localToGlobal(layer.size.bottomRight(Offset.zero)),
    );
    expect((actual - Offset(size.width, size.height)).distance, lessThan(0.01));
  }
  final refresh = _part(logo, UpgradeAllLogo.refreshGlyphKey);
  final corner = _corner(tester, logo, UpgradeAllLogo.refreshGlyphKey);
  if (rotated) {
    expect(corner.distance, greaterThan(1));
  } else {
    expect(corner.distance, lessThan(0.01));
  }
  expect(
    (tester.getCenter(refresh) - tester.getCenter(logo)).distance,
    lessThan(0.01),
  );

  expect(
    _part(logo, UpgradeAllLogo.backgroundKey),
    paintsExactlyCountTimes(#drawRRect, 9),
  );
  expect(
    find.descendant(
      of: refresh,
      matching: find.byKey(UpgradeAllLogo.backgroundKey),
    ),
    findsNothing,
  );
}

void main() {
  testWidgets('only the refresh glyph rotates inside the UpgradeAll logo', (
    tester,
  ) async {
    const key = Key('logo');
    final logo = find.byKey(key);
    Future<void> show(double turns) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: UpgradeAllLogo(key: key, size: 96, turns: turns),
        ),
      ),
    );

    await show(0);
    _expectRefreshOnly(tester, logo, rotated: false);

    await show(0.25);
    _expectRefreshOnly(tester, logo, rotated: true);
    // A clockwise quarter turn moves the top-left corner to the top-right.
    _expectCorner(
      tester,
      logo,
      UpgradeAllLogo.refreshGlyphKey,
      const Offset(96, 0),
    );
    final glyphPaint = _part(logo, UpgradeAllLogo.refreshGlyphKey);
    expect(glyphPaint, paintsExactlyCountTimes(#drawPath, 2));

    await show(1);
    _expectRefreshOnly(tester, logo, rotated: false);
  });

  testWidgets('spinning logo keeps its background stationary', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: SpinningUpgradeAllLogo(spinning: true, size: 96)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    _expectRefreshOnly(tester, find.byType(UpgradeAllLogo), rotated: true);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('startup screen rotates only the refresh glyph', (tester) async {
    final getter = _GatedGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(LaunchLogoKeys.surface), findsOneWidget);
    _expectRefreshOnly(tester, find.byKey(LaunchLogoKeys.logo), rotated: true);

    getter.gate.complete();
    await tester.pumpAndSettle();
  });
}
