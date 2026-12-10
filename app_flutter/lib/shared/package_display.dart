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
      _ => throw StateError(
        'Unsupported getter update status: ${app.updateStatus}',
      ),
    };

String repositoryDisplayName(String id, AppLocalizations l10n) => switch (id) {
  'local' => l10n.repositoryLocal,
  'official' => l10n.repositoryOfficial,
  'autogen' => l10n.repositoryAutogen,
  _ => l10n.repositoryOther,
};

/// Human-readable bytes (SI units, matching Android's display convention).
String formatBytes(num bytes) {
  const units = <String>['B', 'kB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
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

String runtimeTaskSubtitle(RuntimeTaskSnapshot task, AppLocalizations l10n) {
  final parts = <String>[task.status, task.phase.category];
  final downloaded = task.downloadedFile;
  if (downloaded != null) {
    parts.add('${downloaded.fileName} (${formatBytes(downloaded.sizeBytes)})');
  } else {
    final progress = task.progress;
    if (progress != null) {
      final total = progress.total;
      if (progress.unit == 'bytes') {
        parts.add(
          total == null
              ? formatBytes(progress.current)
              : '${formatBytes(progress.current)} / ${formatBytes(total)}',
        );
      } else {
        parts.add(
          total == null
              ? '${progress.current} ${progress.unit}'
              : '${progress.current}/$total ${progress.unit}',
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
