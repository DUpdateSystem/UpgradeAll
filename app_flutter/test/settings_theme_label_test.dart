import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/main.dart';

void main() {
  testWidgets('theme segment label stays on one line on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const UpgradeAllApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();

    final label = find.descendant(
      of: find.byKey(AppKeys.themeModeTile),
      matching: find.text('Follow system'),
    );
    expect(label, findsOneWidget);
    final size = tester.getSize(label);
    final light = tester.getSize(
      find.descendant(
        of: find.byKey(AppKeys.themeModeTile),
        matching: find.text('Light'),
      ),
    );
    // One line: no taller than the single-word "Light" label.
    expect(size.height, lessThanOrEqualTo(light.height + 0.5));
  });
}
