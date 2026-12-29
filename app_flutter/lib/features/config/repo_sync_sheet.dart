import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/package_display.dart';
import '../../shared/ui_labels.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/widgets.dart';

/// Runs `repo.sync` and displays per-repository results including partial
/// failures cleanly in a modal bottom sheet.
Future<void> showRepoSyncSheet(
  BuildContext context, {
  required GetterConfigRpcClient client,
  List<String>? repos,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RepoSyncSheet(client: client, repos: repos),
  );
}

class _RepoSyncSheet extends StatefulWidget {
  const _RepoSyncSheet({required this.client, this.repos});

  final GetterConfigRpcClient client;
  final List<String>? repos;

  @override
  State<_RepoSyncSheet> createState() => _RepoSyncSheetState();
}

class _RepoSyncSheetState extends State<_RepoSyncSheet> {
  RepoSyncReport? _report;
  String? _error;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final report = await widget.client.repoSync(repos: widget.repos);
      if (!mounted) return;
      setState(() {
        _report = report;
        _running = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final report = _report;

    return SafeArea(
      key: AppKeys.repoSyncSheet,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 520),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(l10n.configRepoSync, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (_running)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: <Widget>[
                      const CircularProgressIndicator(),
                      const SizedBox(height: 12),
                      Text(l10n.configRepoSyncRunning),
                    ],
                  ),
                )
              else if (_error != null)
                Text(
                  describeRawErrorText(_error!, l10n),
                  style: TextStyle(color: scheme.error),
                )
              else if (report != null) ...<Widget>[
                Text(
                  l10n.configRepoSyncDone(
                    report.syncedCount,
                    report.skippedCount,
                    report.failedCount,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (report.hasPartialFailures) ...<Widget>[
                  const SizedBox(height: 8),
                  StatusBadge(
                    label: l10n.configRepoSyncPartialFailure,
                    tone: StatusTone.tertiary,
                    icon: Icons.warning_amber_outlined,
                  ),
                ],
                const SizedBox(height: 12),
                if (report.repoResults.isEmpty)
                  Text(l10n.configRepoSyncEmpty)
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: report.repoResults.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, idx) {
                        final entry = report.repoResults[idx];
                        final (label, tone) = switch (entry.status) {
                          RepoSyncStatus.synced => (
                            entry.changed
                                ? l10n.configRepoSyncChanged
                                : l10n.configRepoSyncSynced,
                            StatusTone.primary,
                          ),
                          RepoSyncStatus.skipped => (
                            l10n.configRepoSyncSkipped,
                            StatusTone.neutral,
                          ),
                          RepoSyncStatus.failed => (
                            l10n.configRepoSyncFailed,
                            StatusTone.error,
                          ),
                        };
                        final subtitle = switch (entry.status) {
                          RepoSyncStatus.synced => '',
                          RepoSyncStatus.skipped =>
                            entry.reason == null
                                ? ''
                                : userFacingDetail(l10n, entry.reason!),
                          RepoSyncStatus.failed =>
                            entry.error == null
                                ? ''
                                : userFacingDetail(l10n, entry.error!),
                        };
                        return ListTile(
                          key: AppKeys.repoSyncRow(entry.repo),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            const <String>{
                                  'local',
                                  'official',
                                  'autogen',
                                }.contains(entry.repo)
                                ? repositoryDisplayName(entry.repo, l10n)
                                : entry.repo,
                          ),
                          subtitle: subtitle.isEmpty ? null : Text(subtitle),
                          trailing: StatusBadge(label: label, tone: tone),
                        );
                      },
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.configClose),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
