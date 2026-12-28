import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/features/settings/background_settings_section.dart';
import 'package:upgradeall/features/settings/installation_settings_section.dart';
import 'package:upgradeall/features/sources/sources_page.dart';
import 'package:upgradeall/main.dart';

/// Host bridge that answers like an Android device, after a short delay, and
/// counts how often the settings sections load their data.
class _DelayedAndroidHost {
  int backgroundLoads = 0;
  int installLoads = 0;

  void install(WidgetTester tester) {
    const channel = MethodChannel('net.xzos.upgradeall/host_bridge');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      switch (call.method) {
        case 'backgroundCheck.config':
          backgroundLoads++;
          return jsonEncode(<String, Object?>{
            'enabled': true,
            'interval_hours': 18,
            'wifi_only': false,
            'charging_only': false,
            'require_battery_not_low': true,
            'notify_updates': true,
            'interval_options_hours': <int>[6, 12, 18, 24, 48],
            'notifications': <String, Object?>{
              'granted': true,
              'can_request': false,
            },
          });
        case 'install.preferences':
          installLoads++;
          return jsonEncode(<String, Object?>{
            'method': 'system',
            'auto_delete_file': true,
          });
        case 'shizuku.status':
          return jsonEncode(<String, Object?>{'state': 'unavailable'});
        case 'root.detect':
          return jsonEncode(<String, Object?>{'root': false});
        default:
          return jsonEncode(<String, Object?>{'ok': true});
      }
    });
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
  }
}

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
      final host = _DelayedAndroidHost()..install(tester);

      await tester.pumpWidget(const UpgradeAllApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openSettings).first);
      await tester.pumpAndSettle();

      final scrollable = find.descendant(
        of: find.byKey(AppKeys.settingsShell),
        matching: find.byType(Scrollable),
      );
      final background = tester.state(
        find.byType(BackgroundSettingsSection, skipOffstage: false),
      );
      final installation = tester.state(
        find.byType(InstallationSettingsSection, skipOffstage: false),
      );
      final devices = tester.state(
        find.byType(DevicesSection, skipOffstage: false),
      );
      final backgroundLoads = host.backgroundLoads;
      final installLoads = host.installLoads;
      expect(backgroundLoads, greaterThan(0));
      expect(installLoads, greaterThan(0));

      await _scrollToBottom(tester, scrollable);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final samples = await _dragUpSlowly(tester, scrollable);
      _expectNoUpwardJump(samples);

      expect(background.mounted, isTrue);
      expect(installation.mounted, isTrue);
      expect(devices.mounted, isTrue);
      expect(
        identical(
          tester.state(
            find.byType(BackgroundSettingsSection, skipOffstage: false),
          ),
          background,
        ),
        isTrue,
      );
      expect(
        identical(
          tester.state(
            find.byType(InstallationSettingsSection, skipOffstage: false),
          ),
          installation,
        ),
        isTrue,
      );
      expect(host.backgroundLoads, backgroundLoads);
      expect(host.installLoads, installLoads);
      expect(find.text('Loading background check settings…'), findsNothing);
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
      final devices = tester.state(
        find.byType(DevicesSection, skipOffstage: false),
      );
      final grantCard = find.byKey(AppKeys.grantBuiltinSources);
      final grantVisibleAtTop = grantCard.evaluate().isNotEmpty;

      await _scrollToBottom(tester, scrollable);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final samples = await _dragUpSlowly(tester, scrollable);
      _expectNoUpwardJump(samples);

      expect(devices.mounted, isTrue);
      expect(
        identical(
          tester.state(find.byType(DevicesSection, skipOffstage: false)),
          devices,
        ),
        isTrue,
      );
      if (grantVisibleAtTop) {
        expect(grantCard, findsOneWidget);
      }
    },
  );
}
