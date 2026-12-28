import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/theme.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/download_speed_estimator.dart';
import 'package:upgradeall/shared/expressive_progress.dart';
import 'package:upgradeall/shared/package_display.dart';
import 'package:upgradeall/shared/widgets.dart';

RuntimeTaskSnapshot _makeTask({
  String taskId = 'task-1',
  String packageId = 'android/org.fdroid.fdroid',
  String status = 'running',
  String phase = 'download',
  RuntimeTaskProgress? progress,
  bool cancel = true,
  bool pause = false,
  int updatedAt = 1,
}) {
  return RuntimeTaskSnapshot(
    taskId: taskId,
    packageId: packageId,
    status: status,
    phase: RuntimeTaskPhase(category: phase, reason: null),
    progress: progress,
    capabilities: RuntimeTaskCapabilities(
      cancel: cancel,
      pause: pause,
      resume: status == 'paused',
      retry: status == 'failed',
    ),
    currentDiagnostic: null,
    downloadedFile: null,
    updatedAt: updatedAt,
  );
}

class _ScriptedTaskAdapter extends FakeGetterAdapter {
  _ScriptedTaskAdapter(this._tasks);

  List<RuntimeTaskSnapshot> _tasks;
  final StreamController<RuntimeNotificationEnvelope> _controller =
      StreamController<RuntimeNotificationEnvelope>.broadcast();
  String? canceledTaskId;

  void setTasks(List<RuntimeTaskSnapshot> tasks) {
    _tasks = tasks;
    _controller.add(
      const RuntimeNotificationEnvelope(kind: 'task_changed', task: null),
    );
  }

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() =>
      _controller.stream;

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async => _tasks;

  @override
  Future<RuntimeTaskSnapshot> cancelRuntimeTask(String taskId) async {
    canceledTaskId = taskId;
    final current = _tasks.firstWhere((t) => t.taskId == taskId);
    final canceled = _makeTask(
      taskId: current.taskId,
      packageId: current.packageId,
      status: 'canceled',
      phase: 'canceled',
      cancel: false,
      updatedAt: current.updatedAt + 1,
    );
    _tasks = _tasks.map((t) => t.taskId == taskId ? canceled : t).toList();
    return canceled;
  }

  void dispose() => _controller.close();
}

Future<AppLocalizations> _loadL10n(Locale locale) =>
    AppLocalizations.delegate.load(locale);

void main() {
  group('normalizeTaskProgress & formatting', () {
    test('unit: "bit" converts genuine bits (bytes * 8) to bytes', () {
      const progress = RuntimeTaskProgress(
        unit: 'bit',
        current: 24000000, // 3 MB in bits
        total: 96000000, // 12 MB in bits
      );
      final normalized = normalizeTaskProgress(progress)!;
      expect(normalized.kind, NormalizedProgressKind.bytes);
      expect(normalized.currentBytes, 3000000);
      expect(normalized.totalBytes, 12000000);
      expect(normalized.fraction, closeTo(0.25, 1e-9));
      expect(normalized.percent, 25);
      expect(normalized.isIndeterminate, isFalse);
      expect(formatProgressSize(normalized), '3.0 MB / 12 MB');
    });

    test(
      'unit: "bit" with current 0 and null total is indeterminate preparing',
      () {
        const progress = RuntimeTaskProgress(
          unit: 'bit',
          current: 0,
          total: null,
        );
        final normalized = normalizeTaskProgress(progress)!;
        expect(normalized.isIndeterminate, isTrue);
        expect(normalized.fraction, isNull);
        expect(normalized.percent, isNull);
        expect(normalized.currentBytes, 0);
        expect(normalized.totalBytes, isNull);
        expect(formatProgressSize(normalized), isNull);
      },
    );

    test(
      'unit: "bit" with positive current and null total reports bytes only',
      () {
        const progress = RuntimeTaskProgress(
          unit: 'bit',
          current: 800000, // 100 kB
          total: null,
        );
        final normalized = normalizeTaskProgress(progress)!;
        expect(normalized.isIndeterminate, isFalse);
        expect(normalized.fraction, isNull);
        expect(normalized.currentBytes, 100000);
        expect(formatProgressSize(normalized), '100 kB');
      },
    );

    test('unit: "bytes" and "byte" read raw bytes directly', () {
      final b1 = normalizeTaskProgress(
        const RuntimeTaskProgress(unit: 'bytes', current: 500, total: 1000),
      )!;
      final b2 = normalizeTaskProgress(
        const RuntimeTaskProgress(unit: 'byte', current: 500, total: 1000),
      )!;
      expect(b1.currentBytes, 500);
      expect(b1.totalBytes, 1000);
      expect(b1.percent, 50);
      expect(b2.currentBytes, 500);
      expect(b2.percent, 50);
    });

    test(
      'unit: "percent" keeps currentBytes null and defaults total to 100',
      () {
        final normalized = normalizeTaskProgress(
          const RuntimeTaskProgress(unit: 'percent', current: 42, total: null),
        )!;
        expect(normalized.kind, NormalizedProgressKind.percent);
        expect(normalized.currentBytes, isNull);
        expect(normalized.totalBytes, isNull);
        expect(normalized.fraction, closeTo(0.42, 1e-9));
        expect(normalized.percent, 42);
        expect(formatProgressSize(normalized), isNull);
      },
    );

    test('unit: unknown preserves fraction when total is positive', () {
      final normalized = normalizeTaskProgress(
        const RuntimeTaskProgress(unit: 'items', current: 3, total: 6),
      )!;
      expect(normalized.kind, NormalizedProgressKind.unknown);
      expect(normalized.currentBytes, isNull);
      expect(normalized.fraction, closeTo(0.5, 1e-9));
    });

    test('formatSpeed & formatEta handle normal and edge cases', () {
      expect(formatSpeed(0), '0 B/s');
      expect(formatSpeed(-100), '0 B/s');
      expect(formatSpeed(double.nan), '0 B/s');
      expect(formatSpeed(3200000), '3.2 MB/s');
      expect(formatSpeed(480000), '480 kB/s');

      expect(formatEta(Duration.zero), '< 1s');
      expect(formatEta(const Duration(seconds: 12)), '12s');
      expect(formatEta(const Duration(minutes: 2, seconds: 15)), '2m 15s');
      expect(formatEta(const Duration(minutes: 3)), '3m');
      expect(formatEta(const Duration(hours: 1, minutes: 5)), '1h 05m');
    });

    test('runtimeTaskSubtitle formats bit/bytes/percent cleanly', () async {
      final l10n = await _loadL10n(const Locale('en'));
      expect(
        runtimeTaskSubtitle(_makeTask(status: 'queued', phase: 'queued'), l10n),
        'Queued • Queued',
      );
      expect(runtimeTaskSubtitle(_makeTask(), l10n), 'Downloading • Downloading');
      expect(
        runtimeTaskSubtitle(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 16000000, // 2 MB
              total: 80000000, // 10 MB
            ),
          ),
          l10n,
          bytesPerSecond: 1500000,
        ),
        'Downloading • Downloading • 2.0 MB / 10 MB • 1.5 MB/s',
      );
      expect(
        runtimeTaskSubtitle(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'percent',
              current: 64,
              total: 100,
            ),
          ),
          l10n,
          bytesPerSecond: 999999,
        ),
        'Downloading • Downloading • 64%',
      );
    });
  });

  group('DownloadSpeedEstimator', () {
    test('measures real throughput from unit: "bit" using injected clock', () {
      var now = DateTime.utc(2026, 12, 25, 12, 0, 0);
      final estimator = DownloadSpeedEstimator(
        clock: () => now,
        smoothingAlpha: 0.5,
      );

      // First sample establishes baseline (updatedAt is logical tick 1).
      expect(
        estimator.record(
          _makeTask(
            updatedAt: 1,
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 0,
              total: 80000000, // 10 MB
            ),
          ),
        ),
        isNull,
      );

      // 1 second later: 2 MB transferred (16,000,000 bits). updatedAt only +1 tick.
      now = now.add(const Duration(seconds: 1));
      final s1 = estimator.record(
        _makeTask(
          updatedAt: 2,
          progress: const RuntimeTaskProgress(
            unit: 'bit',
            current: 16000000,
            total: 80000000,
          ),
        ),
      )!;
      expect(s1.bytesPerSecond, closeTo(2000000, 1));
      expect(s1.eta, const Duration(seconds: 4));
      expect(s1.isStalled, isFalse);

      // 1 second later: +4 MB -> EMA(0.5): 0.5 * 4MB/s + 0.5 * 2MB/s = 3MB/s.
      now = now.add(const Duration(seconds: 1));
      final s2 = estimator.record(
        _makeTask(
          updatedAt: 3,
          progress: const RuntimeTaskProgress(
            unit: 'bit',
            current: 48000000,
            total: 80000000,
          ),
        ),
      )!;
      expect(s2.bytesPerSecond, closeTo(3000000, 1));
      expect(s2.isStalled, isFalse);
    });

    test(
      'handles zero-delta stall, identical timestamps, restart & phase change',
      () {
        var now = DateTime.utc(2026, 12, 25, 12, 0, 0);
        final estimator = DownloadSpeedEstimator(
          clock: () => now,
          stallThreshold: const Duration(seconds: 3),
        );

        estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bytes',
              current: 0,
              total: 10000000,
            ),
          ),
        );
        now = now.add(const Duration(seconds: 1));
        final first = estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bytes',
              current: 2000000,
              total: 10000000,
            ),
          ),
        )!;
        expect(first.bytesPerSecond, closeTo(2000000, 1));

        // Identical timestamp keeps previous value safely (no NaN/Infinity).
        final sameTick = estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bytes',
              current: 3000000,
              total: 10000000,
            ),
          ),
        )!;
        expect(sameTick.bytesPerSecond, closeTo(2000000, 1));

        // Brief zero-delta keeps estimate without flicker.
        now = now.add(const Duration(seconds: 1));
        final briefZero = estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bytes',
              current: 2000000,
              total: 10000000,
            ),
          ),
        )!;
        expect(briefZero.isStalled, isFalse);
        expect(briefZero.bytesPerSecond, closeTo(2000000, 1));

        // Exceeding stallThreshold clears speed and marks stalled.
        now = now.add(const Duration(seconds: 3));
        final stalled = estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bytes',
              current: 2000000,
              total: 10000000,
            ),
          ),
        )!;
        expect(stalled.bytesPerSecond, isNull);
        expect(stalled.eta, isNull);
        expect(stalled.isStalled, isTrue);

        // Restart (bytes dropped) resets baseline cleanly.
        now = now.add(const Duration(seconds: 1));
        expect(
          estimator.record(
            _makeTask(
              progress: const RuntimeTaskProgress(
                unit: 'bytes',
                current: 100000,
                total: 10000000,
              ),
            ),
          ),
          isNull,
        );
        expect(estimator.estimateFor('task-1'), isNull);

        // Phase transition to install clears state.
        estimator.record(_makeTask(phase: 'install', progress: null));
        expect(estimator.estimateFor('task-1'), isNull);
      },
    );

    test('never fabricates speed for percent-only progress', () {
      var now = DateTime.utc(2026, 12, 25, 12, 0, 0);
      final estimator = DownloadSpeedEstimator(clock: () => now);
      expect(
        estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'percent',
              current: 20,
              total: 100,
            ),
          ),
        ),
        isNull,
      );
      now = now.add(const Duration(seconds: 1));
      expect(
        estimator.record(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'percent',
              current: 55,
              total: 100,
            ),
          ),
        ),
        isNull,
      );
      expect(estimator.estimateFor('task-1'), isNull);
    });
  });

  group('Expressive progress widgets', () {
    testWidgets(
      'renders wavy circular/linear indicators in light & dark themes',
      (tester) async {
        for (final brightness in <Brightness>[
          Brightness.light,
          Brightness.dark,
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: buildUpgradeAllTheme(brightness: brightness),
              home: const MediaQuery(
                data: MediaQueryData(disableAnimations: true),
                child: Scaffold(
                  body: Column(
                    children: <Widget>[
                      PlayStoreAvatarProgress(
                        size: 56,
                        phase: TaskVisualPhase.preparing,
                        child: PackageAvatar(name: 'F-Droid', size: 56),
                      ),
                      PlayStoreAvatarProgress(
                        size: 56,
                        phase: TaskVisualPhase.downloading,
                        progress: 0.42,
                        child: PackageAvatar(name: 'Termux', size: 56),
                      ),
                      ExpressiveLinearProgress(value: 0.42),
                      ExpressiveLinearProgress(value: null),
                    ],
                  ),
                ),
              ),
            ),
          );
          // Reduced motion keeps pumpAndSettle terminating immediately.
          await tester.pumpAndSettle();
          expect(find.byType(ExpressiveCircularProgress), findsNWidgets(2));
          expect(find.byType(ExpressiveLinearProgress), findsNWidgets(2));
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Tasks page shows preparing state, percent, speed, and cancels cleanly',
      (tester) async {
        final adapter = _ScriptedTaskAdapter(<RuntimeTaskSnapshot>[
          _makeTask(
            taskId: 't-prep',
            packageId: 'android/org.fdroid.fdroid',
            status: 'running',
            phase: 'download',
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 0,
              total: null,
            ),
          ),
        ]);
        addTearDown(adapter.dispose);

        // Narrow phone width to verify zero overflow.
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(UpgradeAllApp(getter: adapter));
        await tester.pump();
        await tester.tap(
          find.descendant(
            of: find.byKey(AppKeys.shellNavigation),
            matching: find.byKey(AppKeys.openDownloads),
          ),
        );
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Preparing…'), findsOneWidget);
        expect(find.byType(ExpressiveCircularProgress), findsOneWidget);
        expect(find.byType(ExpressiveLinearProgress), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Transition to determinate downloading with unit: "bit".
        adapter.setTasks(<RuntimeTaskSnapshot>[
          _makeTask(
            taskId: 't-prep',
            packageId: 'android/org.fdroid.fdroid',
            status: 'running',
            phase: 'download',
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 32000000, // 4 MB
              total: 96000000, // 12 MB
            ),
            updatedAt: 2,
          ),
        ]);
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('33%'), findsOneWidget);
        expect(find.textContaining('4.0 MB / 12 MB'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Cancel button remains preserved and wired.
        await tester.tap(find.byKey(AppKeys.taskAction('t-prep', 'cancel')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(adapter.canceledTaskId, 't-prep');
      },
    );

    testWidgets('percent-only download shows % without fabricating speed', (
      tester,
    ) async {
      final adapter = _ScriptedTaskAdapter(<RuntimeTaskSnapshot>[
        _makeTask(
          taskId: 't-pct',
          packageId: 'android/com.termux',
          status: 'running',
          phase: 'download',
          progress: const RuntimeTaskProgress(
            unit: 'percent',
            current: 68,
            total: null,
          ),
        ),
      ]);
      addTearDown(adapter.dispose);

      await tester.pumpWidget(UpgradeAllApp(getter: adapter));
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byKey(AppKeys.shellNavigation),
          matching: find.byKey(AppKeys.openDownloads),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('68%'), findsOneWidget);
      expect(find.textContaining('/s'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    test('Chinese phase labels localize properly', () async {
      final zh = await _loadL10n(const Locale('zh'));
      expect(taskVisualPhaseLabel(TaskVisualPhase.queued, zh), '等待中…');
      expect(taskVisualPhaseLabel(TaskVisualPhase.preparing, zh), '准备中…');
      expect(taskVisualPhaseLabel(TaskVisualPhase.verifying, zh), '校验中…');
      expect(taskVisualPhaseLabel(TaskVisualPhase.paused, zh), '已暂停');
      expect(zh.etaRemaining('12s'), '剩余 12s');
    });
  });

  group('resolveTaskVisualPhase', () {
    test('maps getter phases accurately', () {
      expect(
        resolveTaskVisualPhase(_makeTask(status: 'queued', phase: 'queued')),
        TaskVisualPhase.queued,
      );
      expect(
        resolveTaskVisualPhase(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 0,
              total: null,
            ),
          ),
        ),
        TaskVisualPhase.preparing,
      );
      expect(
        resolveTaskVisualPhase(
          _makeTask(
            progress: const RuntimeTaskProgress(
              unit: 'bit',
              current: 8000,
              total: 80000,
            ),
          ),
        ),
        TaskVisualPhase.downloading,
      );
      expect(
        resolveTaskVisualPhase(_makeTask(phase: 'verify', progress: null)),
        TaskVisualPhase.verifying,
      );
      expect(
        resolveTaskVisualPhase(_makeTask(phase: 'install', progress: null)),
        TaskVisualPhase.installing,
      );
      expect(
        resolveTaskVisualPhase(_makeTask(status: 'paused', phase: 'download')),
        TaskVisualPhase.paused,
      );
      expect(
        resolveTaskVisualPhase(
          _makeTask(status: 'completed', phase: 'completed'),
        ),
        TaskVisualPhase.completed,
      );
      expect(
        resolveTaskVisualPhase(_makeTask(status: 'failed', phase: 'download')),
        TaskVisualPhase.failed,
      );
      expect(
        resolveTaskVisualPhase(
          _makeTask(status: 'canceled', phase: 'canceled'),
        ),
        TaskVisualPhase.canceled,
      );
    });
  });
}
