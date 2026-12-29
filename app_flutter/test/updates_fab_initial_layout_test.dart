import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/features/add_package/add_package_page.dart';
import 'package:upgradeall/features/onboarding/migration_page.dart';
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

  final addButton = find.descendant(
    of: find.byKey(AppKeys.updatesEmpty, skipOffstage: false),
    matching: find.byKey(AppKeys.openAddPackage, skipOffstage: false),
    skipOffstage: false,
  );

  for (final phone in _phones) {
    for (final withDiagnostics in [false, true]) {
      for (final scale in phone == _emulator ? [1.0, 1.15, 1.5] : [1.0]) {
        testWidgets(
          'Updates empty-state actions are visible initially on $phone '
          '(diagnostics: $withDiagnostics, text scale: $scale)',
          (tester) async {
            _setPhone(tester, phone, textScale: scale);
            await tester.pumpWidget(
              UpgradeAllApp(
                getter: _UpdatesGetter(withDiagnostics: withDiagnostics),
              ),
            );

            final mustBeVisible = phone.requiresVisibleImport && scale <= 1.15;
            void expectVisibleActions() {
              expect(find.byType(FloatingActionButton), findsNothing);
              expect(
                find.byKey(AppKeys.openAddPackage, skipOffstage: false),
                findsOneWidget,
              );
              _expectInitialScroll(tester);
              if (!mustBeVisible) return;
              final viewport = tester.getRect(_viewport);
              final summary = tester.getRect(find.byKey(AppKeys.updateSummary));
              for (final action in [addButton, importButton]) {
                expect(action, findsOneWidget);
                final rect = tester.getRect(action);
                expect(
                  rect.top,
                  greaterThanOrEqualTo(summary.bottom),
                  reason: '$action at $rect is above the summary $summary',
                );
                expect(rect.top, greaterThanOrEqualTo(viewport.top));
                expect(
                  rect.bottom,
                  lessThanOrEqualTo(viewport.bottom + 0.01),
                  reason: '$action at $rect is outside $viewport',
                );
                expect(rect.left, greaterThanOrEqualTo(viewport.left));
                expect(rect.right, lessThanOrEqualTo(viewport.right));
                expect(action.hitTestable(), findsOneWidget);
                if (withDiagnostics) {
                  final diagnostics = find.text(
                    'Startup problems',
                    skipOffstage: false,
                  );
                  if (diagnostics.evaluate().isNotEmpty) {
                    expect(
                      rect.bottom,
                      lessThanOrEqualTo(tester.getRect(diagnostics).top),
                    );
                  }
                }
              }
              expect(
                tester
                    .getRect(addButton)
                    .overlaps(tester.getRect(importButton)),
                isFalse,
              );
            }

            // Check the first frame that contains the empty state, without
            // scrolling, as well as every subsequent frame until it settles.
            var seen = false;
            for (var frame = 0; frame < 30; frame++) {
              if (importButton.evaluate().isNotEmpty) {
                seen = true;
                expectVisibleActions();
              }
              await tester.pump(const Duration(milliseconds: 50));
            }
            await tester.pumpAndSettle();
            expect(seen, isTrue);
            expectVisibleActions();
            expect(
              find.text('Startup problems', skipOffstage: false),
              withDiagnostics ? findsOneWidget : findsNothing,
            );
            expect(tester.widget<FilledButton>(addButton), isA<FilledButton>());
            expect(tester.widget(importButton), isA<TextButton>());

            if (!mustBeVisible) {
              // On very small screens or with large text, the actions may be
              // below the viewport. They must still be reachable by scrolling.
              await tester.ensureVisible(importButton);
              await tester.pumpAndSettle();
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

  testWidgets('Empty-state Add package opens the add page', (tester) async {
    _setPhone(tester, _emulator);
    await tester.pumpWidget(
      UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(find.byType(AddPackagePage), findsOneWidget);
  });

  for (final size in const [Size(700, 1000), Size(1280, 800)]) {
    testWidgets('Wide empty Updates keeps Add package at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true)),
      );
      await tester.pumpAndSettle();

      final railAdd = find.descendant(
        of: find.byKey(AppKeys.shellNavigation),
        matching: find.byKey(AppKeys.openAddPackage),
      );
      expect(
        find.byKey(AppKeys.openAddPackage, skipOffstage: false),
        findsOneWidget,
      );
      expect(railAdd.hitTestable(), findsOneWidget);
      final inlineAdd = find.descendant(
        of: find.byKey(AppKeys.updatesEmpty),
        matching: find.byWidgetPredicate((widget) => widget is FilledButton),
      );
      expect(inlineAdd.hitTestable(), findsOneWidget);
      await tester.tap(inlineAdd);
      await tester.pumpAndSettle();
      expect(find.byType(AddPackagePage), findsOneWidget);

      Navigator.of(tester.element(find.byType(AddPackagePage))).pop();
      await tester.pumpAndSettle();
      await tester.tap(railAdd);
      await tester.pumpAndSettle();
      expect(find.byType(AddPackagePage), findsOneWidget);
    });
  }

  testWidgets('Populated Updates and Library scroll underneath the FAB', (
    tester,
  ) async {
    _setPhone(tester, const _Phone(Size(1080, 1920), 3));
    await tester.pumpWidget(
      UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true, count: 8)),
    );
    await tester.pumpAndSettle();
    final fab = find.byKey(AppKeys.openAddPackage);
    expect(tester.widget(fab), isA<FloatingActionButton>());
    expect(
      tester.getRect(_viewport).bottom,
      greaterThanOrEqualTo(tester.getRect(fab).bottom),
    );
    expect(
      tester
          .widget<SizedBox>(
            find.byKey(AppKeys.listBottomSpacer, skipOffstage: false),
          )
          .height,
      88,
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(AppKeys.shellNavigation),
        matching: find.byKey(AppKeys.openApps),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget(fab), isA<FloatingActionButton>());
    final library = find.byKey(AppKeys.appsList);
    expect(
      tester.getRect(library).bottom,
      greaterThanOrEqualTo(tester.getRect(fab).bottom),
    );
    expect(
      (tester.widget<ListView>(library).padding! as EdgeInsets).bottom,
      88,
    );
  });

  testWidgets('Empty Updates shows the Library FAB after switching pages', (
    tester,
  ) async {
    _setPhone(tester, _emulator);
    await tester.pumpWidget(
      UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: false)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);

    Future<void> open(Key key) async {
      await tester.tap(
        find.descendant(
          of: find.byKey(AppKeys.shellNavigation),
          matching: find.byKey(key),
        ),
      );
      await tester.pumpAndSettle();
    }

    await open(AppKeys.openApps);
    expect(
      tester.widget(find.byKey(AppKeys.openAddPackage)),
      isA<FloatingActionButton>(),
    );
    await open(AppKeys.openUpdates);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(addButton.hitTestable(), findsOneWidget);
    await open(AppKeys.openRepositories);
    expect(find.byType(FloatingActionButton), findsNothing);
  });
}
