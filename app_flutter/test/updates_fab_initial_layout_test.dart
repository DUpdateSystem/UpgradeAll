import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/features/onboarding/migration_page.dart';
import 'package:upgradeall/features/updates/updates_page.dart';
import 'package:upgradeall/getter_adapter.dart';

const _diagnostics = <GetterDiagnostic>[
  GetterDiagnostic(
    code: 'startup.migration',
    message: 'Main storage schema migrations were applied',
  ),
  GetterDiagnostic(
    code: 'startup.cache',
    message: 'Cache storage schema migrations were applied',
  ),
  GetterDiagnostic(
    code: 'startup.state',
    message: 'Migrated user state from main.db to Portage-style text state',
  ),
];

class _UpdatesGetter extends FakeGetterAdapter {
  _UpdatesGetter({required this.withDiagnostics, this.count = 0});

  final bool withDiagnostics;
  final int count;

  @override
  Future<GetterSnapshot> loadSnapshot() async => GetterSnapshot(
    status: 'Getter initialized',
    updateCount: count,
    apps: <AppSummary>[
      for (var i = 0; i < count; i++)
        AppSummary(
          id: 'android/app/test$i',
          name: 'Test $i',
          installedVersion: '1',
          latestVersion: '2',
          hasFreeNetworkWarning: false,
          updateStatus: 'available',
        ),
    ],
    repositories: const <RepositorySummary>[],
    diagnostics: withDiagnostics ? _diagnostics : const <GetterDiagnostic>[],
  );
}

class _Phone {
  const _Phone(
    this.physicalSize,
    this.density, {
    this.requiresVisibleImport = true,
  });

  final Size physicalSize;
  final double density;
  final bool requiresVisibleImport;

  Size get logicalSize => physicalSize / density;
  @override
  String toString() =>
      '${logicalSize.width.toStringAsFixed(1)}x'
      '${logicalSize.height.toStringAsFixed(1)} @ ${density}x';
}

const _emulator = _Phone(Size(1080, 2280), 2.75);
const _phones = <_Phone>[
  _emulator,
  _Phone(Size(640, 1136), 2, requiresVisibleImport: false),
  _Phone(Size(1080, 1920), 3),
  _Phone(Size(1080, 2400), 3),
  _Phone(Size(750, 1334), 2),
  _Phone(Size(1170, 2532), 3),
  _Phone(Size(1080, 2401), 2.625),
  _Phone(Size(1290, 2796), 3),
];

void _setPhone(WidgetTester tester, _Phone phone, {double textScale = 1}) {
  tester.view.devicePixelRatio = phone.density;
  tester.view.physicalSize = phone.physicalSize;
  // The emulator screenshot has an 83 px status bar and a 132 px
  // three-button navigation bar at 440 dpi.
  final insets = phone == _emulator
      ? const FakeViewPadding(top: 83, bottom: 132)
      : FakeViewPadding(top: 24 * phone.density, bottom: 48 * phone.density);
  tester.view.padding = insets;
  tester.view.viewPadding = insets;
  tester.platformDispatcher.localesTestValue = const <Locale>[Locale('en')];
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Finder get _viewport => find
    .descendant(
      of: find.byKey(AppKeys.homeRoute),
      matching: find.byType(CustomScrollView),
    )
    .first;

void _expectClearOfFab(WidgetTester tester, Finder content) {
  final fab = find.byType(FloatingActionButton);
  expect(fab, findsOneWidget);
  final fabRect = tester.getRect(fab);
  final viewportRect = tester.getRect(_viewport);
  for (var i = 0; i < content.evaluate().length; i++) {
    final rect = tester.getRect(content.at(i));
    final visible = rect.intersect(viewportRect);
    final paintsOverFab =
        visible.width > 0 && visible.height > 0 && visible.overlaps(fabRect);
    expect(
      paintsOverFab,
      isFalse,
      reason: 'Updates content $rect overlaps Add package $fabRect',
    );
  }
  expect(
    viewportRect.bottom,
    lessThanOrEqualTo(fabRect.top),
    reason: 'Updates viewport $viewportRect extends under FAB $fabRect',
  );
}

void _expectInitialScroll(WidgetTester tester) {
  final scrollable = find
      .descendant(of: _viewport, matching: find.byType(Scrollable))
      .first;
  expect(tester.state<ScrollableState>(scrollable).position.pixels, 0);
}

void main() {
  setUpAll(() async {
    Directory? root;
    final env = Platform.environment['FLUTTER_ROOT'];
    if (env != null) root = Directory(env);
    root ??= File(Platform.resolvedExecutable).parent;
    while (root != null &&
        !Directory(
          '${root.path}/bin/cache/artifacts/material_fonts',
        ).existsSync()) {
      final parent = root.parent;
      root = parent.path == root.path ? null : parent;
    }
    if (root == null) {
      throw StateError('Flutter SDK material fonts were not found');
    }
    final dir = Directory('${root.path}/bin/cache/artifacts/material_fonts');
    final loader = FontLoader('Roboto');
    for (final name in const [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]) {
      loader.addFont(
        Future.value(
          ByteData.sublistView(File('${dir.path}/$name').readAsBytesSync()),
        ),
      );
    }
    await loader.load();
  });

  final importButton = find.byKey(
    AppKeys.updatesEmptyImport,
    skipOffstage: false,
  );

  for (final phone in _phones) {
    for (final withDiagnostics in [false, true]) {
      for (final scale in phone == _emulator ? [1.0, 1.15, 1.5] : [1.0]) {
        testWidgets(
          'Updates empty-state actions avoid the FAB initially on $phone '
          '(diagnostics: $withDiagnostics, text scale: $scale)',
          (tester) async {
            _setPhone(tester, phone, textScale: scale);
            await tester.pumpWidget(
              UpgradeAllApp(
                getter: _UpdatesGetter(withDiagnostics: withDiagnostics),
              ),
            );

            // Check the first frame that contains the empty state, without
            // scrolling, as well as every subsequent frame until it settles.
            var seen = false;
            for (var frame = 0; frame < 30; frame++) {
              if (importButton.evaluate().isNotEmpty) {
                seen = true;
                _expectClearOfFab(tester, importButton);
              }
              await tester.pump(const Duration(milliseconds: 50));
            }
            await tester.pumpAndSettle();
            expect(seen, isTrue);
            _expectInitialScroll(tester);
            expect(
              find.text('Startup diagnostics', skipOffstage: false),
              withDiagnostics ? findsOneWidget : findsNothing,
            );

            final fabRect = tester.getRect(find.byKey(AppKeys.openAddPackage));
            final importRect = tester.getRect(importButton);
            final viewportRect = tester.getRect(_viewport);
            if (phone.requiresVisibleImport && scale <= 1.15) {
              expect(
                importRect.overlaps(fabRect),
                isFalse,
                reason: 'Import $importRect overlaps Add package $fabRect',
              );
              expect(
                importRect.bottom,
                lessThanOrEqualTo(viewportRect.bottom + 0.01),
                reason: 'Import $importRect is outside $viewportRect',
              );
              expect(importButton.hitTestable(), findsOneWidget);
            } else {
              // On very small screens or with large text, the action may be
              // below the viewport. It must still be reachable by scrolling.
              final scrollable = find
                  .descendant(of: _viewport, matching: find.byType(Scrollable))
                  .first;
              await tester.scrollUntilVisible(
                importButton,
                100,
                scrollable: scrollable,
              );
              await tester.pumpAndSettle();
              _expectClearOfFab(tester, importButton);
            }

            await tester.tap(importButton);
            await tester.pumpAndSettle();
            expect(find.byType(MigrationPage), findsOneWidget);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  for (final phone in _phones) {
    testWidgets('Populated Updates rows avoid the FAB initially on $phone', (
      tester,
    ) async {
      _setPhone(tester, phone);
      await tester.pumpWidget(
        UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true, count: 5)),
      );
      await tester.pump();
      final rows = find.byType(UpdateRow, skipOffstage: false);
      _expectClearOfFab(tester, rows);
      await tester.pumpAndSettle();
      expect(rows, findsWidgets);
      _expectInitialScroll(tester);
      _expectClearOfFab(tester, rows);

      await tester.drag(_viewport, const Offset(0, -3000));
      await tester.pumpAndSettle();
      _expectClearOfFab(tester, rows);
      expect(
        tester.getRect(rows.last).bottom,
        lessThanOrEqualTo(
          tester.getRect(find.byType(FloatingActionButton)).top,
        ),
      );

      await tester.drag(_viewport, const Offset(0, 3000));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.selectPackages));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.updateSelected), findsOneWidget);
      _expectClearOfFab(tester, rows);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Sources has no floating action button covering its content', (
    tester,
  ) async {
    _setPhone(tester, _emulator);
    await tester.pumpWidget(
      UpgradeAllApp(
        getter: _UpdatesGetter(withDiagnostics: true),
        initialDestination: ShellDestination.sources,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.repositoriesRoute), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
