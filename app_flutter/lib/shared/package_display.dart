import 'ui_labels.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';

String displayVersion(String? version, AppLocalizations l10n) =>
    version ?? l10n.versionUnknown;

String displayUpdateStatus(String status, AppLocalizations l10n) =>
    switch (status) {
      'available' => l10n.statusAvailable,
      'up_to_date' => l10n.statusUpToDate,
      'no_candidates' => l10n.statusNoCandidates,
      'not_installed' => l10n.statusNotInstalled,
      'unknown' => l10n.updateStatusUnknown,
      _ => throw StateError('Unsupported getter update status: $status'),
    };

String appSummaryLine(AppSummary app, AppLocalizations l10n) =>
    switch (app.updateStatus) {
      'available' => l10n.installedVersionLine(
        displayVersion(app.installedVersion, l10n),
        displayVersion(app.latestVersion, l10n),
      ),
      'up_to_date' => l10n.upToDateLine(
        displayVersion(app.installedVersion, l10n),
      ),
      'no_candidates' => l10n.noCandidatesLine(
        displayVersion(app.installedVersion, l10n),
      ),
      'not_installed' => l10n.notInstalledLine,
      'unknown' =>
        app.latestVersion != null
            ? l10n.unknownStatusWithLatestLine(app.latestVersion!)
            : l10n.updateStatusUnknown,
      _ => throw StateError(
        'Unsupported getter update status: ${app.updateStatus}',
      ),
    };

String repositoryDisplayName(String id, AppLocalizations l10n) => switch (id) {
  'local' => l10n.repositoryLocal,
  'upgradeall-official' || 'official' => l10n.repositoryOfficial,
  'autogen' => l10n.repositoryAutogen,
  _ => l10n.repositoryOther,
};

/// Human-readable bytes (SI units, matching Android's display convention).
String formatBytes(num bytes) {
  const units = <String>['B', 'kB', 'MB', 'GB', 'TB'];
  var value = bytes.isFinite && bytes > 0 ? bytes.toDouble() : 0.0;
  var unit = 0;
  while (value >= 1000 && unit < units.length - 1) {
    value /= 1000;
    unit++;
  }
  final text = unit == 0
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(value < 10 ? 1 : 0);
  return '$text ${units[unit]}';
}

/// Human-readable transfer speed (SI bytes per second).
String formatSpeed(double bytesPerSecond) {
  if (!bytesPerSecond.isFinite || bytesPerSecond <= 0) return '0 B/s';
  return '${formatBytes(bytesPerSecond)}/s';
}

/// Compact ETA readout (e.g. `< 1s`, `12s`, `2m 15s`, `1h 05m`).
String formatEta(Duration eta) {
  final totalSeconds = eta.inSeconds;
  if (totalSeconds <= 0) return '< 1s';
  if (totalSeconds < 60) return '${totalSeconds}s';
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  if (minutes < 60) {
    return seconds == 0 ? '${minutes}m' : '${minutes}m ${seconds}s';
  }
  final hours = minutes ~/ 60;
  final remMinutes = minutes % 60;
  final paddedMinutes = remMinutes.toString().padLeft(2, '0');
  return '${hours}h ${paddedMinutes}m';
}

/// Normalized view of [RuntimeTaskProgress] accounting for getter's unit
/// conventions.
///
/// Verified against `core-getter/src/main/rust/getter`:
/// - `unit: "bit"` carries genuine **bits** (`bytes * 8`), emitted by
///   `RuntimeFileDownloadSink` (`getter-operations/src/download.rs:585-597`).
/// - `unit: "percent"` carries percentage points (default denominator 100)
///   with no byte counts, so [currentBytes] and [totalBytes] stay `null`.
/// - `unit: "bytes"` / `"byte"` (used by some mocks/callers) carries raw
///   bytes directly.
enum NormalizedProgressKind { bytes, percent, unknown }

class NormalizedTaskProgress {
  const NormalizedTaskProgress({
    required this.kind,
    required this.rawUnit,
    required this.rawCurrent,
    required this.rawTotal,
    required this.currentBytes,
    required this.totalBytes,
    required this.fraction,
  });

  final NormalizedProgressKind kind;
  final String rawUnit;
  final int rawCurrent;
  final int? rawTotal;

  /// Transferred bytes when the source unit carries byte/bit information.
  /// Always `null` for `percent`-only updates so speed is never fabricated.
  final double? currentBytes;

  /// Total bytes when known and positive.
  final double? totalBytes;

  /// Clamped progress in `[0.0, 1.0]`, or `null` when indeterminate.
  final double? fraction;

  /// Whole-number percentage in `[0, 100]`, or `null` when indeterminate.
  int? get percent =>
      fraction == null ? null : (fraction! * 100).floor().clamp(0, 100);

  /// Whether the task has started transferring positive data or has a known
  /// fraction. Matches getter's `start_download` initial state
  /// (`current: 0, total: null`) as indeterminate preparing.
  bool get isIndeterminate =>
      fraction == null && (currentBytes == null || currentBytes! <= 0);
}

NormalizedTaskProgress? normalizeTaskProgress(RuntimeTaskProgress? progress) {
  if (progress == null) return null;
  final unit = progress.unit.toLowerCase();
  final current = progress.current < 0 ? 0 : progress.current;
  final total = progress.total;

  if (unit == 'bit') {
    final currentBytes = current / 8.0;
    final totalBytes = total != null && total > 0 ? total / 8.0 : null;
    final fraction = totalBytes == null
        ? null
        : (currentBytes / totalBytes).clamp(0.0, 1.0);
    return NormalizedTaskProgress(
      kind: NormalizedProgressKind.bytes,
      rawUnit: progress.unit,
      rawCurrent: current,
      rawTotal: total,
      currentBytes: currentBytes,
      totalBytes: totalBytes,
      fraction: fraction,
    );
  }

  if (unit == 'bytes' || unit == 'byte') {
    final currentBytes = current.toDouble();
    final totalBytes = total != null && total > 0 ? total.toDouble() : null;
    final fraction = totalBytes == null
        ? null
        : (currentBytes / totalBytes).clamp(0.0, 1.0);
    return NormalizedTaskProgress(
      kind: NormalizedProgressKind.bytes,
      rawUnit: progress.unit,
      rawCurrent: current,
      rawTotal: total,
      currentBytes: currentBytes,
      totalBytes: totalBytes,
      fraction: fraction,
    );
  }

  if (unit == 'percent') {
    final denominator = total != null && total > 0 ? total : 100;
    final fraction = (current / denominator).clamp(0.0, 1.0);
    return NormalizedTaskProgress(
      kind: NormalizedProgressKind.percent,
      rawUnit: progress.unit,
      rawCurrent: current,
      rawTotal: total,
      currentBytes: null,
      totalBytes: null,
      fraction: fraction,
    );
  }

  final fraction = total != null && total > 0
      ? (current / total).clamp(0.0, 1.0)
      : null;
  return NormalizedTaskProgress(
    kind: NormalizedProgressKind.unknown,
    rawUnit: progress.unit,
    rawCurrent: current,
    rawTotal: total,
    currentBytes: null,
    totalBytes: null,
    fraction: fraction,
  );
}

/// Formats transferred / total size when byte information is available.
String? formatProgressSize(NormalizedTaskProgress? normalized) {
  if (normalized == null || normalized.currentBytes == null) return null;
  final current = normalized.currentBytes!;
  final total = normalized.totalBytes;
  if (total == null) {
    return current > 0 ? formatBytes(current) : null;
  }
  return '${formatBytes(current)} / ${formatBytes(total)}';
}

/// Formats a compact transfer detail line such as
/// `18.4 MB / 43.8 MB • 3.2 MB/s • 8s left`.
///
/// Omits speed when [bytesPerSecond] is `null` (for example when getter only
/// reports `unit: "percent"`).
String? formatTransferMetrics({
  required NormalizedTaskProgress? normalized,
  required AppLocalizations l10n,
  double? bytesPerSecond,
  Duration? eta,
  bool includePercent = false,
}) {
  final parts = <String>[];
  final pct = normalized?.percent;
  if (includePercent && pct != null) {
    parts.add(l10n.percent(pct));
  }
  final size = formatProgressSize(normalized);
  if (size != null) {
    parts.add(size);
  }
  if (bytesPerSecond != null && bytesPerSecond.isFinite && bytesPerSecond > 0) {
    parts.add(formatSpeed(bytesPerSecond));
  }
  if (eta != null &&
      !eta.isNegative &&
      eta.inSeconds >= 0 &&
      bytesPerSecond != null &&
      bytesPerSecond > 0) {
    parts.add(l10n.etaRemaining(formatEta(eta)));
  }
  if (parts.isEmpty) return null;
  return parts.join(' • ');
}

/// Status and phase labels for a task card, without repeats.
///
/// A task that is installing or waiting for install confirmation is still
/// `running`, which would read as "Downloading", so only the phase is shown. When the status and the phase read the same (for example both
/// "Done"), the label is shown once.
List<String> taskStateLabels(AppLocalizations l10n, RuntimeTaskSnapshot task) {
  final pastDownload =
      task.status == 'running' &&
      const <String>{
        'install',
        'installing',
        'waiting_user',
        'waiting_for_user',
      }.contains(task.phase.category);
  final phase = taskStatusLabel(l10n, task.phase.category);
  if (pastDownload) return <String>[phase];
  final status = taskStatusLabel(l10n, task.status);
  if (status == phase) return <String>[status];
  return <String>[status, phase];
}

String runtimeTaskSubtitle(
  RuntimeTaskSnapshot task,
  AppLocalizations l10n, {
  double? bytesPerSecond,
}) {
  final parts = <String>[...taskStateLabels(l10n, task)];
  final downloaded = task.downloadedFile;
  if (downloaded != null) {
    parts.add('${downloaded.fileName} (${formatBytes(downloaded.sizeBytes)})');
  } else {
    final normalized = normalizeTaskProgress(task.progress);
    if (normalized != null) {
      switch (normalized.kind) {
        case NormalizedProgressKind.bytes:
          final size = formatProgressSize(normalized);
          if (size != null) {
            parts.add(size);
          } else if (normalized.totalBytes == null) {
            parts.add(formatBytes(normalized.currentBytes ?? 0));
          }
          if (bytesPerSecond != null &&
              bytesPerSecond.isFinite &&
              bytesPerSecond > 0) {
            parts.add(formatSpeed(bytesPerSecond));
          }
        case NormalizedProgressKind.percent:
          if (normalized.percent != null) {
            parts.add(l10n.percent(normalized.percent!));
          }
        case NormalizedProgressKind.unknown:
          final total = normalized.rawTotal;
          parts.add(
            total == null
                ? '${normalized.rawCurrent} ${normalized.rawUnit}'
                : '${normalized.rawCurrent}/$total ${normalized.rawUnit}',
          );
      }
    }
  }
  return parts.join(' • ');
}

String formatGetterError(GetterError error) {
  final detail = error.detail;
  if (detail == null || detail.trim().isEmpty) {
    return '${error.code}: ${error.message}';
  }
  return '${error.code}: ${error.message}\n$detail';
}

/// Diagnostics worth showing for [app].
///
/// Older getter builds report `startup.installed_inventory_missing` ("No
/// matching installed inventory item was supplied") when a tracked app has an
/// installed target but is absent from the scanned inventory. That only means
/// the app is not installed yet, which is a normal installable state, so it is
/// not treated as a problem.
List<GetterDiagnostic> visibleAppDiagnostics(AppSummary app) {
  if (app.updateStatus != 'not_installed') return app.diagnostics;
  return app.diagnostics
      .where(
        (diagnostic) =>
            diagnostic.code != 'startup.installed_inventory_missing',
      )
      .toList(growable: false);
}
