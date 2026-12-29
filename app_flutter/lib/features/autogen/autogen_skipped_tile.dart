import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_rpc.dart';
import '../../data/repository_catalog.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../config/config_widgets.dart';
import '../package_detail/package_detail_page.dart';

const String kAutogenCoveredReason = 'covered_by_higher_priority_repo';

/// Plain-language reason for a skipped autogen package.
String autogenSkipReasonText(AppLocalizations l10n, InstalledAutogenSkip skip) {
  if (skip.reason == kAutogenCoveredReason) {
    final repo = skip.coveringRepoId;
    return repo == null || repo.isEmpty
        ? l10n.autogenSkipCoveredUnknown
        : l10n.autogenSkipCovered(autogenRepositoryLabel(repo, l10n));
  }
  return l10n.autogenSkipOther;
}

/// Display name for a repository alias; unknown aliases keep their own name.
String autogenRepositoryLabel(String id, AppLocalizations l10n) => switch (id) {
  'upgradeall-official' || 'official' => l10n.repositoryOfficial,
  'local' => l10n.repositoryLocal,
  'autogen' => l10n.repositoryAutogen,
  _ => id,
};

/// One skipped autogen package.
///
/// When the package already exists in a higher-priority repository, the row
/// offers to track that existing package or open it, instead of dead-ending.
class AutogenSkippedTile extends StatefulWidget {
  const AutogenSkippedTile({
    super.key,
    required this.skipped,
    required this.getter,
  });

  final InstalledAutogenSkip skipped;
  final GetterAdapter getter;

  @override
  State<AutogenSkippedTile> createState() => _AutogenSkippedTileState();
}

class _AutogenSkippedTileState extends State<AutogenSkippedTile> {
  bool _busy = false;
  bool _tracked = false;

  @override
  void initState() {
    super.initState();
    _loadTracked();
  }

  /// Hide the Track action when the covered package is already tracked.
  Future<void> _loadTracked() async {
    if (!_covered) return;
    final getter = widget.getter;
    if (getter is! GetterRpcClient) return;
    try {
      final tracked = (await listTrackedPackageIds(
        getter as GetterRpcClient,
      )).contains(widget.skipped.packageId);
      if (mounted && tracked) setState(() => _tracked = true);
    } catch (_) {
      // Keep offering Track; tracking again is harmless.
    }
  }

  bool get _covered => widget.skipped.reason == kAutogenCoveredReason;

  Future<void> _track() async {
    final config = configRpcClientFor(widget.getter);
    if (config == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final getter = widget.getter;
      final already =
          getter is GetterRpcClient &&
          (await listTrackedPackageIds(
            getter as GetterRpcClient,
          )).contains(widget.skipped.packageId);
      if (!already) {
        await trackPackageInWorld(config, widget.skipped.packageId);
      }
      if (!mounted) return;
      setState(() => _tracked = true);
      ShellScope.read(context).reloadSnapshot();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.discoverTracked(widget.skipped.packageId))),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.autogenTrackFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open() async {
    final id = widget.skipped.packageId;
    AppSummary? known;
    try {
      final snapshot = await ShellScope.read(context).snapshot;
      for (final app in snapshot.apps) {
        if (app.id == id) {
          known = app;
          break;
        }
      }
    } catch (_) {
      known = null;
    }
    if (!mounted) return;
    await PackageDetailPage.open(
      context,
      known ??
          AppSummary(
            id: id,
            name: id.split('/').last,
            installedVersion: null,
            latestVersion: null,
            hasFreeNetworkWarning: false,
            repositoryId: widget.skipped.coveringRepoId,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skipped = widget.skipped;
    final canTrack =
        _covered && !_tracked && configRpcClientFor(widget.getter) != null;
    // Keep the plain ListTile shape (no extra height) so pages laid out in a
    // lazy ListView keep the same content below the skipped rows.
    return ListTile(
      key: AppKeys.autogenSkipRow(skipped.packageId),
      contentPadding: EdgeInsets.zero,
      title: Text(skipped.packageId),
      subtitle: Text(autogenSkipReasonText(l10n, skipped)),
      trailing: !_covered
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (canTrack)
                  TextButton(
                    key: AutogenSkipKeys.track(skipped.packageId),
                    onPressed: _busy ? null : _track,
                    child: Text(l10n.discoverTrack),
                  ),
                TextButton(
                  key: AutogenSkipKeys.open(skipped.packageId),
                  onPressed: _open,
                  child: Text(l10n.autogenOpenExisting),
                ),
              ],
            ),
    );
  }
}

abstract final class AutogenSkipKeys {
  static ValueKey<String> track(String id) =>
      ValueKey<String>('autogen-skip-track-$id');
  static ValueKey<String> open(String id) =>
      ValueKey<String>('autogen-skip-open-$id');
}
