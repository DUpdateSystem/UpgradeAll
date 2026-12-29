import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/launch_logo.dart';
import 'package:upgradeall/shared/upgradeall_logo.dart';

/// Fake getter whose snapshot loads wait for the completer at the front of
/// [gates] (when present), so tests can hold startup or refresh pending.
class _GatedGetterAdapter extends FakeGetterAdapter {
  final List<Completer<void>> gates = <Completer<void>>[];
  int loads = 0;

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    loads++;
    if (gates.isNotEmpty) await gates.removeAt(0).future;
    return super.loadSnapshot();
  }
}

LaunchLogoController _launchOf(WidgetTester tester) =>
    tester.widget<LaunchLogoHost>(find.byType(LaunchLogoHost)).controller;

Finder get _launchLogo => find.byKey(LaunchLogoKeys.logo);

Finder get _refreshLogo => find.descendant(
  of: find.byKey(AppKeys.refreshUpdates),
  matching: find.byType(UpgradeAllLogo),
);

double _turns(WidgetTester tester, Finder finder) =>
    tester.widget<UpgradeAllLogo>(finder.first).turns;

Future<bool> _rotates(
  WidgetTester tester,
  Finder finder, {
  int frames = 4,
}) async {
  final start = _turns(tester, finder);
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if ((_turns(tester, finder) - start).abs() > 1e-6) return true;
  }
  return false;
}

void main() {
  testWidgets('startup shows the centered spinning logo while loading', (
    tester,
  ) async {
    final getter = _GatedGetterAdapter();
    final gate = Completer<void>();
    getter.gates.add(gate);
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pump();

    expect(find.byKey(LaunchLogoKeys.surface), findsOneWidget);
    expect(_launchLogo, findsOneWidget);
    final logo = tester.widget<UpgradeAllLogo>(_launchLogo);
    expect(logo.size, 96);

    // Centered on the launch surface.
    final surfaceCenter = tester.getCenter(find.byKey(LaunchLogoKeys.surface));
    final logoCenter = tester.getCenter(_launchLogo);
    expect((logoCenter - surfaceCenter).distance, lessThan(1));

    // It spins while the initial snapshot is genuinely pending, and keeps
    // waiting (no artificial completion) while the load is pending.
    expect(await _rotates(tester, _launchLogo), isTrue);
    await tester.pump(const Duration(seconds: 2));
    expect(_launchOf(tester).waiting, isTrue);
    expect(find.byKey(LaunchLogoKeys.surface), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(_launchOf(tester).finished, isTrue);
  });

  testWidgets('logo flies into the Updates refresh button and settles', (
    tester,
  ) async {
    final getter = _GatedGetterAdapter();
    final gate = Completer<void>();
    getter.gates.add(gate);
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pump();
    final startCenter = tester.getCenter(_launchLogo);
    final startSize = tester.getSize(_launchLogo);

    gate.complete();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_launchOf(tester).flying, isTrue);

    // Part-way through the flight the logo has moved and shrunk, and the
    // refresh button's own logo is hidden to avoid a double logo.
    await tester.pump(const Duration(milliseconds: 250));
    final midCenter = tester.getCenter(_launchLogo);
    final midSize = tester.getSize(_launchLogo);
    final target = tester.getRect(find.byKey(LaunchLogoKeys.refreshLogo));
    expect(midCenter.dx, greaterThan(startCenter.dx));
    expect(midCenter.dy, lessThan(startCenter.dy));
    expect(midSize.width, lessThan(startSize.width));
    expect(midSize.width, greaterThan(target.width));
    final hidden = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byKey(LaunchLogoKeys.refreshLogo),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(hidden.opacity, 0);

    await tester.pumpAndSettle();
    expect(_launchOf(tester).finished, isTrue);
    expect(find.byKey(LaunchLogoKeys.surface), findsNothing);
    expect(_launchLogo, findsNothing);
    expect(_refreshLogo, findsOneWidget);
    expect(tester.getSize(_refreshLogo), const Size(24, 24));
    expect(
      (tester.getCenter(_refreshLogo) - target.center).distance,
      lessThan(0.5),
    );
    final shown = tester.widget<Opacity>(
      find
          .ancestor(
            of: find.byKey(LaunchLogoKeys.refreshLogo),
            matching: find.byType(Opacity),
          )
          .first,
    );
    expect(shown.opacity, 1);
    // Idle: upright and no animation running.
    expect(_turns(tester, _refreshLogo) % 1.0, 0);
    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byKey(AppKeys.homeRoute), findsOneWidget);
  });

  testWidgets('tapping refresh spins the logo until the refresh finishes', (
    tester,
  ) async {
    final getter = _GatedGetterAdapter();
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pumpAndSettle();
    expect(_refreshLogo, findsOneWidget);
    expect(find.byIcon(Icons.refresh), findsNothing);
    // Tooltip and key are preserved.
    final button = tester.widget<IconButton>(
      find.byKey(AppKeys.refreshUpdates),
    );
    expect(button.tooltip, isNotNull);
    expect(await _rotates(tester, _refreshLogo, frames: 2), isFalse);

    final gate = Completer<void>();
    getter.gates.add(gate);
    await tester.tap(find.byKey(AppKeys.refreshUpdates));
    await tester.pump();
    await tester.pump();
    expect(getter.loads, 2);
    expect(await _rotates(tester, _refreshLogo), isTrue);

    gate.complete();
    await tester.pumpAndSettle();
    expect(_turns(tester, _refreshLogo) % 1.0, 0);
    expect(tester.binding.transientCallbackCount, 0);
    expect(await _rotates(tester, _refreshLogo, frames: 2), isFalse);
  });

  testWidgets('reduced motion skips spinning and the flight', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final getter = _GatedGetterAdapter();
    final gate = Completer<void>();
    getter.gates.add(gate);
    await tester.pumpWidget(UpgradeAllApp(getter: getter));
    await tester.pump();
    expect(_launchLogo, findsOneWidget);
    expect(await _rotates(tester, _launchLogo), isFalse);

    gate.complete();
    await tester.pumpAndSettle();
    expect(_launchOf(tester).finished, isTrue);
    expect(find.byKey(LaunchLogoKeys.surface), findsNothing);

    final refreshGate = Completer<void>();
    getter.gates.add(refreshGate);
    await tester.tap(find.byKey(AppKeys.refreshUpdates));
    await tester.pump();
    await tester.pump();
    expect(await _rotates(tester, _refreshLogo), isFalse);
    refreshGate.complete();
    await tester.pumpAndSettle();
    expect(getter.loads, 2);
  });

  testWidgets(
    'starting on another destination reveals the app without flight',
    (tester) async {
      final getter = _GatedGetterAdapter();
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: getter,
          initialDestination: ShellDestination.library,
        ),
      );
      await tester.pumpAndSettle();
      expect(_launchOf(tester).finished, isTrue);
      expect(find.byKey(LaunchLogoKeys.surface), findsNothing);
    },
  );
}
