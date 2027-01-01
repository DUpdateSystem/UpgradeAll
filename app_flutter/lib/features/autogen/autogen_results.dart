import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import 'autogen_skipped_tile.dart';

/// What a preview found, shared by every autogen source: apps that can be
/// added, apps left out, problems, and the button that adds them.
class AutogenPreviewSection extends StatelessWidget {
  const AutogenPreviewSection({
    super.key,
    required this.preview,
    required this.getter,
    required this.onApply,
  });

  final InstalledAutogenPreview preview;
  final GetterAdapter getter;

  /// Null while another action runs.
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final stats = preview.scanStats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                key: AppKeys.installedAutogenPreview,
                l10n.autogenPreviewSummary(
                  preview.summary.candidateCount,
                  preview.summary.skippedCount,
                ),
                style: theme.textTheme.titleMedium,
              ),
              if (stats != null)
                Text(
                  key: AppKeys.installedAutogenScanStats,
                  l10n.autogenScanStats(
                    stats.totalSeen,
                    stats.returned,
                    stats.filteredSystem,
                    stats.filteredSelf,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (preview.candidates.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: FilledButton.icon(
                    key: AppKeys.applyInstalledAutogen,
                    onPressed: onApply,
                    icon: const Icon(Icons.check),
                    label: Text(l10n.autogenApply),
                  ),
                ),
            ],
          ),
        ),
        if (preview.candidates.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.autogenCandidates),
          GroupedCard(
            key: AppKeys.installedAutogenCandidatesList,
            dividerIndent: 72,
            children: <Widget>[
              for (final candidate in preview.candidates)
                ListTile(
                  key: AppKeys.autogenCandidateRow(candidate.packageId),
                  leading: PackageAvatar(name: candidate.displayName),
                  title: Text(candidate.displayName),
                  subtitle: Text(candidate.packageId),
                ),
            ],
          ),
        ],
        if (preview.skipped.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.autogenSkipped),
          GroupedCard(
            key: AppKeys.installedAutogenSkipsList,
            dividerIndent: 16,
            children: <Widget>[
              for (final skipped in preview.skipped)
                AutogenSkippedTile(skipped: skipped, getter: getter),
            ],
          ),
        ],
        if (preview.diagnostics.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.autogenDiagnostics),
          GroupedCard(
            key: AppKeys.installedAutogenDiagnosticsList,
            dividerIndent: 16,
            children: <Widget>[
              for (final (i, diagnostic) in preview.diagnostics.indexed)
                AutogenDiagnosticTile(
                  key: AppKeys.autogenDiagnosticRow(i),
                  code: diagnostic.code,
                  message: diagnostic.message,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class AutogenDiagnosticTile extends StatelessWidget {
  const AutogenDiagnosticTile({
    super.key,
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(
      appDiagnosticText(
        AppLocalizations.of(context),
        code: code,
        message: message,
      ),
    ),
  );
}

/// Confirms how many apps were added and lists them.
class AutogenAppliedSection extends StatelessWidget {
  const AutogenAppliedSection({super.key, required this.result});

  final InstalledAutogenApplyResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Text(
            key: AppKeys.installedAutogenApplied,
            l10n.autogenApplied(result.appliedCount),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        GroupedCard(
          children: <Widget>[
            for (final applied in result.applied)
              ListTile(
                key: AppKeys.autogenAppliedRow(applied.packageId),
                leading: Icon(
                  Icons.check_circle_outline,
                  color: scheme.primary,
                ),
                title: Text(applied.packageId),
              ),
          ],
        ),
      ],
    );
  }
}

/// Asks before writing the previewed apps. Returns true when confirmed.
Future<bool> confirmAutogenApply(
  BuildContext context,
  InstalledAutogenPreview preview,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => _AutogenApplyDialog(preview: preview),
  );
  return confirmed ?? false;
}

class _AutogenApplyDialog extends StatelessWidget {
  const _AutogenApplyDialog({required this.preview});

  final InstalledAutogenPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: AppKeys.installedAutogenConfirmDialog,
      title: Text(l10n.autogenConfirmTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.autogenTargetRepo(
                autogenRepositoryLabel(preview.targetRepoId, l10n),
              ),
            ),
            const SizedBox(height: 12),
            Text(l10n.autogenPackagesToWrite),
            const SizedBox(height: 8),
            for (final candidate in preview.candidates)
              Padding(
                key: AppKeys.autogenConfirmCandidateRow(candidate.packageId),
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(candidate.packageId),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: AppKeys.cancelInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: AppKeys.confirmInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.autogenApplyAction),
        ),
      ],
    );
  }
}
