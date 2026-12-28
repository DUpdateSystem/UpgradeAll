import '../getter_adapter.dart';
import 'package_display.dart';

/// Snapshot of estimated transfer throughput for an active download task.
class DownloadSpeedSample {
  const DownloadSpeedSample({
    required this.bytesPerSecond,
    required this.eta,
    required this.isStalled,
  });

  /// Smoothed bytes per second, or `null` when not yet measurable, stalled,
  /// or when the task does not report byte/bit progress.
  final double? bytesPerSecond;

  /// Estimated remaining duration based on [bytesPerSecond] and total size.
  final Duration? eta;

  /// True when bytes stopped advancing for longer than the stall threshold.
  final bool isStalled;
}

class _TaskSpeedState {
  _TaskSpeedState({
    required this.phase,
    required this.lastBytes,
    required this.lastSampleTime,
    required this.lastProgressTime,
  });

  String phase;
  double lastBytes;
  DateTime lastSampleTime;
  DateTime lastProgressTime;
  double? emaBytesPerSecond;
  bool isStalled = false;
}

/// Client-side download throughput estimator keyed by `taskId`.
///
/// Rust `getter`'s `TaskProgress` omits `bytes_per_second`, and
/// `TaskSnapshot.updated_at` is a monotonic logical counter rather than a
/// wall-clock timestamp (`getter-core/src/runtime.rs`). This estimator tracks
/// real elapsed time via an injectable clock and converts `unit: "bit"` (real
/// bits = bytes * 8) through [normalizeTaskProgress].
///
/// For `unit: "percent"` progress without byte counts, no speed is fabricated:
/// [record] resets the task entry and returns `null`.
class DownloadSpeedEstimator {
  DownloadSpeedEstimator({
    DateTime Function()? clock,
    this.smoothingAlpha = 0.35,
    this.stallThreshold = const Duration(seconds: 3),
    this.minSampleInterval = Duration.zero,
  }) : assert(smoothingAlpha > 0 && smoothingAlpha <= 1),
       _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Exponential moving average weight applied to each new positive sample.
  final double smoothingAlpha;

  /// Elapsed duration without byte growth before speed clears as stalled.
  final Duration stallThreshold;

  /// Optional minimum interval between rate updates to guard ultra-bursty ticks.
  final Duration minSampleInterval;

  final Map<String, _TaskSpeedState> _states = <String, _TaskSpeedState>{};
  final Map<String, DownloadSpeedSample> _latest =
      <String, DownloadSpeedSample>{};

  static const Set<String> _terminalStatuses = <String>{
    'completed',
    'succeeded',
    'failed',
    'cancelled',
    'canceled',
    'removed',
  };

  /// Records a task snapshot and returns the latest speed sample if active and
  /// byte-addressable.
  DownloadSpeedSample? record(RuntimeTaskSnapshot task) {
    final id = task.taskId;
    final phase = task.phase.category.toLowerCase();
    final status = task.status.toLowerCase();

    if (_terminalStatuses.contains(status) ||
        status == 'paused' ||
        status == 'queued' ||
        phase != 'download') {
      resetTask(id);
      return null;
    }

    final normalized = normalizeTaskProgress(task.progress);
    final currentBytes = normalized?.currentBytes;
    if (currentBytes == null || !currentBytes.isFinite || currentBytes < 0) {
      // Never fabricate throughput when progress is missing or percent-only.
      resetTask(id);
      return null;
    }

    final now = _clock();
    final existing = _states[id];
    if (existing == null ||
        existing.phase != phase ||
        currentBytes < existing.lastBytes) {
      // First observation, phase transition, or task restart/retry.
      _states[id] = _TaskSpeedState(
        phase: phase,
        lastBytes: currentBytes,
        lastSampleTime: now,
        lastProgressTime: now,
      );
      _latest.remove(id);
      return null;
    }

    final totalBytes = normalized!.totalBytes;
    final deltaBytes = currentBytes - existing.lastBytes;
    final dtMicros = now.difference(existing.lastSampleTime).inMicroseconds;

    if (dtMicros <= 0) {
      // Avoid division by zero on identical timestamps.
      return _latest[id];
    }

    if (deltaBytes == 0) {
      final stalledFor = now.difference(existing.lastProgressTime);
      if (stalledFor >= stallThreshold) {
        existing.emaBytesPerSecond = null;
        existing.isStalled = true;
        final sample = const DownloadSpeedSample(
          bytesPerSecond: null,
          eta: null,
          isStalled: true,
        );
        _latest[id] = sample;
        return sample;
      }
      return _latest[id];
    }

    if (now.difference(existing.lastSampleTime) < minSampleInterval) {
      return _latest[id];
    }

    final dtSeconds = dtMicros / Duration.microsecondsPerSecond;
    final instantBps = deltaBytes / dtSeconds;
    if (!instantBps.isFinite || instantBps <= 0) {
      return _latest[id];
    }

    final previous = existing.emaBytesPerSecond;
    final smoothed = previous == null
        ? instantBps
        : smoothingAlpha * instantBps + (1 - smoothingAlpha) * previous;

    existing
      ..lastBytes = currentBytes
      ..lastSampleTime = now
      ..lastProgressTime = now
      ..emaBytesPerSecond = smoothed
      ..isStalled = false;

    final eta = _computeEta(
      currentBytes: currentBytes,
      totalBytes: totalBytes,
      bytesPerSecond: smoothed,
    );
    final sample = DownloadSpeedSample(
      bytesPerSecond: smoothed,
      eta: eta,
      isStalled: false,
    );
    _latest[id] = sample;
    return sample;
  }

  /// Latest cached speed sample for [taskId], if any.
  DownloadSpeedSample? estimateFor(String taskId) => _latest[taskId];

  /// Clears tracking state for a single task.
  void resetTask(String taskId) {
    _states.remove(taskId);
    _latest.remove(taskId);
  }

  /// Drops any task IDs no longer present in [activeTaskIds].
  void prune(Set<String> activeTaskIds) {
    _states.removeWhere((id, _) => !activeTaskIds.contains(id));
    _latest.removeWhere((id, _) => !activeTaskIds.contains(id));
  }

  /// Clears all tracked task state.
  void clear() {
    _states.clear();
    _latest.clear();
  }

  static Duration? _computeEta({
    required double currentBytes,
    required double? totalBytes,
    required double bytesPerSecond,
  }) {
    if (totalBytes == null || !bytesPerSecond.isFinite || bytesPerSecond <= 0) {
      return null;
    }
    final remaining = totalBytes - currentBytes;
    if (remaining <= 0) return Duration.zero;
    final seconds = remaining / bytesPerSecond;
    if (!seconds.isFinite || seconds > const Duration(days: 7).inSeconds) {
      return null;
    }
    return Duration(milliseconds: (seconds * 1000).round());
  }
}
