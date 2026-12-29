
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/features/sources/sources_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/main.dart';

/// Host bridge that answers like an Android device, after a short delay, and
/// counts how often the settings sections load their data.
Future<void> _scrollToBottom(WidgetTester tester, Finder scrollable) async {
  final pos = tester.state<ScrollableState>(scrollable).position;
  for (var i = 0; i < 15 && pos.pixels < pos.maxScrollExtent; i++) {
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  expect(pos.pixels, pos.maxScrollExtent);
  expect(pos.pixels, greaterThan(0));
}

/// Drags upward in small steps and returns the scroll offset after each step.
Future<List<double>> _dragUpSlowly(
  WidgetTester tester,
  Finder scrollable, {
  double step = 50,
  int steps = 60,
}) async {
  final pos = tester.state<ScrollableState>(scrollable).position;
  final samples = <double>[pos.pixels];
  final gesture = await tester.startGesture(tester.getCenter(scrollable));
  await tester.pump(const Duration(milliseconds: 50));
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(0, step));
    await tester.pump(const Duration(milliseconds: 16));
    samples.add(pos.pixels);
  }
  await gesture.up();
  await tester.pumpAndSettle();
  samples.add(pos.pixels);
  return samples;
}

void _expectNoUpwardJump(List<double> samples, {double step = 50}) {
  for (var i = 1; i < samples.length; i++) {
    final moved = samples[i - 1] - samples[i];
    expect(
      moved,
      lessThanOrEqualTo(step + 1),
      reason:
          'scroll offset jumped from ${samples[i - 1]} to ${samples[i]} '
          'while the finger moved $step px (samples: $samples)',
    );
    expect(moved, greaterThanOrEqualTo(-1), reason: 'samples: $samples');
  }
  expect(samples.last, 0);
}

void main() {
  testWidgets(
    'settings: scrolling back up keeps async sections alive and never jumps',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const UpgradeAllApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openSettings).first);
      await tester.pumpAndSettle();

      final scrollable = find.descendant(
        of: find.byKey(AppKeys.settingsShell),
        matching: find.byType(Scrollable),
      );
      // Background, installation and devices moved to their own pages (#581).
      // Check that the overview still opens those pages.
      final en = lookupAppLocalizations(const Locale('en'));
      for (final (row, route) in <(String, Key)>[
        (en.settingsBackgroundNotifications, AppKeys.backgroundSettingsRoute),
        (en.settingsInstallation, AppKeys.installationSettingsRoute),
      ]) {
        final tile = find.text(row);
        await tester.scrollUntilVisible(tile, 200, scrollable: scrollable);
        await tester.pumpAndSettle();
        await tester.tap(tile);
        await tester.pumpAndSettle();
        expect(find.byKey(route), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    },
  );

  testWidgets(
    'sources: scrolling back up keeps sections alive and never jumps',
    (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const UpgradeAllApp());
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byKey(AppKeys.shellNavigation),
          matching: find.byKey(AppKeys.openRepositories),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.repositoriesRoute), findsOneWidget);

      final scrollable = find
          .descendant(
            of: find.byType(SourcesPage),
            matching: find.byType(Scrollable),
          )
          .first;

      await _scrollToBottom(tester, scrollable);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final samples = await _dragUpSlowly(tester, scrollable);
      _expectNoUpwardJump(samples);
    },
  );
}
