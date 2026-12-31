import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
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
    this.requiresVisibleAction = true,
  });

  final Size physicalSize;
  final double density;
  final bool requiresVisibleAction;

  @override
  String toString() =>
      '${(physicalSize.width / density).toStringAsFixed(1)}'
      'x${(physicalSize.height / density).toStringAsFixed(1)} @ ${density}x';
}

const _emulator = _Phone(Size(1080, 2280), 2.75);
const _phones = <_Phone>[
  _emulator,
  _Phone(Size(640, 1136), 2.0, requiresVisibleAction: false),
  _Phone(Size(1080, 1920), 3.0),
  _Phone(Size(1080, 2400), 3.0),
  _Phone(Size(750, 1334), 2.0),
];

void _setPhone(WidgetTester tester, _Phone phone, {double textScale = 1.0}) {
  tester.view.devicePixelRatio = phone.density;
  tester.view.physicalSize = phone.physicalSize;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.platformDispatcher.clearTextScaleFactorTestValue();
    tester.view.reset();
  });
}

void main() {
  final discoverButton = find.descendant(
    of: find.byKey(AppKeys.appsList),
    matching: find.byWidgetPredicate((w) => w is FilledButton),
  );

  for (final phone in _phones) {
    for (final withDiagnostics in <bool>[false, true]) {
      for (final scale in phone == _emulator ? <double>[1.0, 1.15, 1.5] : <double>[1.0]) {
        testWidgets(
          'Library empty-state action is visible initially on $phone '
          '(diagnostics: $withDiagnostics, text scale: $scale)',
          (tester) async {
            _setPhone(tester, phone, textScale: scale);
            await tester.pumpWidget(
              UpgradeAllApp(
                getter: _UpdatesGetter(withDiagnostics: withDiagnostics),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.byType(FloatingActionButton), findsNothing);
            expect(find.byKey(AppKeys.openDiscover), findsOneWidget);
            expect(discoverButton, findsOneWidget);

            if (phone.requiresVisibleAction && scale <= 1.15) {
              final viewport = tester.getRect(find.byKey(AppKeys.appsList));
              final rect = tester.getRect(discoverButton);
              expect(rect.top, greaterThanOrEqualTo(viewport.top));
              expect(rect.bottom, lessThanOrEqualTo(viewport.bottom + 0.01));
              expect(discoverButton.hitTestable(), findsOneWidget);
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('Empty-state Discover apps opens DiscoverPage', (tester) async {
    _setPhone(tester, _emulator);
    await tester.pumpWidget(
      UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(discoverButton);
    await tester.pumpAndSettle();
    expect(find.byType(DiscoverPage), findsOneWidget);
  });

  for (final size in const <Size>[Size(700, 1000), Size(1280, 800)]) {
    testWidgets('Wide empty Library exposes Discover entry at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true)),
      );
      await tester.pumpAndSettle();

      final railDiscover = find.byKey(AppKeys.openDiscover);
      expect(railDiscover.hitTestable(), findsOneWidget);
      expect(discoverButton.hitTestable(), findsOneWidget);

      await tester.tap(discoverButton);
      await tester.pumpAndSettle();
      expect(find.byType(DiscoverPage), findsOneWidget);

      Navigator.of(tester.element(find.byType(DiscoverPage))).pop();
      await tester.pumpAndSettle();
      await tester.tap(railDiscover);
      await tester.pumpAndSettle();
      expect(find.byType(DiscoverPage), findsOneWidget);
    });
  }

  testWidgets('Populated unified Library scrolls cleanly on compact phone', (
    tester,
  ) async {
    _setPhone(tester, const _Phone(Size(1080, 1920), 3));
    await tester.pumpWidget(
      UpgradeAllApp(getter: _UpdatesGetter(withDiagnostics: true, count: 8)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byKey(AppKeys.appsList), findsOneWidget);
    expect(find.byKey(AppKeys.libraryUpdatesSection), findsOneWidget);
  });
}
