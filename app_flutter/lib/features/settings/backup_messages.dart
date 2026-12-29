import 'package:material_ui/material_ui.dart';

import '../../data/backup_bundle.dart';
import '../../l10n/gen/app_localizations.dart';

String backupFileLabel(AppLocalizations l10n, String path) => switch (path) {
  kPermissionsPath => l10n.backupFilePermissions,
  'etc/portage/repos.conf' => l10n.backupFileSources,
  'var/lib/portage/world' ||
  'var/lib/portage/world_sets' => l10n.backupFileTrackedApps,
  _ => path,
};

String _readableIdentifier(String value) {
  final text = value
      .replaceFirst(RegExp(r'^backup\.'), '')
      .split(RegExp(r'[._]+'))
      .where((part) => part.isNotEmpty)
      .join(' ');
  if (text.isEmpty) return value;
  return text[0].toUpperCase() + text.substring(1);
}

String _readableUnknown(AppLocalizations l10n, BackupWarning warning) {
  var message = warning.message.trim();
  if (message.isEmpty) message = warning.code.trim();
  if (message.isEmpty) return l10n.backupWarningUnknown;
  if (RegExp(r'^[a-z][a-z0-9]*(?:[._][a-z0-9]+)+$').hasMatch(message)) {
    return _readableIdentifier(message);
  }
  return message
      .splitMapJoin(
        RegExp(r'\s+'),
        onMatch: (m) => m[0]!,
        onNonMatch: (word) {
          if (word.contains('://')) return word;
          if (word == kPermissionsPath) return l10n.backupFilePermissions;
          if (word.contains('/')) return word;
          return word.replaceAllMapped(
            RegExp(r'\b[a-z][a-z0-9]*(?:_[a-z0-9]+)+\b'),
            (m) => m[0]!.replaceAll('_', ' '),
          );
        },
      )
      .trim();
}

bool _isPermissionsSkipped(BackupWarning warning) =>
    warning.code == 'backup.permissions_skipped' &&
    (warning.path.isEmpty || warning.path == kPermissionsPath);

String backupWarningText(AppLocalizations l10n, BackupWarning warning) {
  if (_isPermissionsSkipped(warning)) {
    return l10n.backupPermissionsNotRestored;
  }
  final String message = switch (warning.code) {
    'backup.preserved_url_credentials' => l10n.backupKeptCredentials,
    'backup.redacted_url_credentials' => l10n.backupRemovedCredentials,
    'backup.possible_secret_token' => l10n.backupPossibleSecret,
    'backup.normalized_repo_location' => l10n.backupPortableSources,
    'backup.skipped_symlink' => l10n.backupSkippedLink,
    'backup.skipped_non_utf8' => l10n.backupSkippedBinary,
    _ => _readableUnknown(l10n, warning),
  };
  if (warning.path.isEmpty) return message;
  return l10n.backupWarningItem(backupFileLabel(l10n, warning.path), message);
}

String appendBackupWarnings(
  AppLocalizations l10n,
  String status,
  List<BackupWarning> warnings, {
  bool permissionsAlreadyShown = false,
}) {
  final lines = <String>{
    for (final warning in warnings)
      if (!(permissionsAlreadyShown && _isPermissionsSkipped(warning)))
        backupWarningText(l10n, warning),
  };
  if (lines.isEmpty) return status;
  final body = lines.map((line) => '• $line').join('\n');
  return '$status\n${l10n.backupWarningsTitle(lines.length)}\n$body';
}

String backupRestoreStatus(AppLocalizations l10n, RestoreReport report) {
  final skippedPermissions = report.skipped.contains(kPermissionsPath);
  final otherSkipped = report.skipped
      .where((path) => path != kPermissionsPath)
      .map((path) => backupFileLabel(l10n, path))
      .toList();
  final parts = <String>[
    otherSkipped.isEmpty
        ? l10n.backupRestored(report.restored.length)
        : l10n.backupRestoredSkipped(
            report.restored.length,
            otherSkipped.join(l10n.backupListSeparator),
          ),
    if (report.removed.isNotEmpty) l10n.backupRemovedCount(report.removed.length),
    if (skippedPermissions) l10n.backupPermissionsNotRestored,
  ];
  return appendBackupWarnings(
    l10n,
    parts.join(l10n.backupSentenceSeparator),
    report.warnings,
    permissionsAlreadyShown: skippedPermissions,
  );
}

String formatBackupCreatedAt(BuildContext context, String value) {
  final l10n = AppLocalizations.of(context);
  final text = value.trim();
  final match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})(?:[Tt ](\d{2}):(\d{2})(?::(\d{2})(?:[.,]\d+)?)?(?:[Zz]|[+-]\d{2}(?::?\d{2})?)?)?$',
  ).firstMatch(text);
  if (match == null) return l10n.backupUnknownDate;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  final hour = int.parse(match[4] ?? '0');
  final minute = int.parse(match[5] ?? '0');
  final second = int.parse(match[6] ?? '0');
  final parsed = DateTime.tryParse(text);
  if (parsed == null ||
      month < 1 ||
      month > 12 ||
      day < 1 ||
      day > DateTime.utc(year, month + 1, 0).day ||
      hour > 23 ||
      minute > 59 ||
      second > 59) {
    return l10n.backupUnknownDate;
  }
  final local = parsed.toLocal();
  final material = MaterialLocalizations.of(context);
  return l10n.backupDateTime(
    material.formatShortDate(local),
    material.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );
}
