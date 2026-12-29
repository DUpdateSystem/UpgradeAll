import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../sources/permission_grant_sheet.dart';
import 'autogen_skipped_tile.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';

class InstalledAutogenScanPage extends StatefulWidget {
  const InstalledAutogenScanPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<InstalledAutogenScanPage> createState() =>
      _InstalledAutogenScanPageState();
}

enum _AutogenApplyTarget { installed, installedFdroid }

class _InstalledAutogenScanPageState extends State<InstalledAutogenScanPage> {
  InstalledAutogenPreview? _preview;
  FdroidCatalogCacheRefreshResult? _fdroidRefresh;
  InstalledAutogenApplyResult? _applyResult;
  GetterError? _error;
  bool _running = false;

  /// Permission ids missing for the last F-Droid catalog refresh, if it
  /// failed with `getter.permission_required`.
  List<String> _fdroidMissingPermissions = const <String>[];
  _AutogenApplyTarget _applyTarget = _AutogenApplyTarget.installed;

  Future<void> _refreshDefaultFdroidCatalogCache() async {
    setState(() {
      _running = true;
      _preview = null;
      _fdroidRefresh = null;
      _applyResult = null;
      _error = null;
      _fdroidMissingPermissions = const <String>[];
    });
    try {
      final refresh = await widget.getter.refreshDefaultFdroidCatalogCache();
      if (!mounted) return;
      setState(() {
        _fdroidRefresh = refresh;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _fdroidMissingPermissions = fdroidRefreshMissingPermissions(error.error);
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.fdroid_catalog_refresh_error',
          message: 'F-Droid catalog refresh bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Future<void> _grantFdroidRefreshPermissions() async {
    final ids = _fdroidMissingPermissions;
    if (ids.isEmpty) return;
    final lines = <PendingGrant>[
      for (final id in ids)
        PendingGrant(
          sectionId: 'fdroid',
          sectionTitle: 'F-Droid',
          permissionId: id,
        ),
    ];
    final ok = await confirmPermissionGrants(context, lines);
    if (!ok || !mounted) return;
    try {
      await AppServices.of(context).grants.apply(lines);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    if (!mounted) return;
    await _refreshDefaultFdroidCatalogCache();
  }

  Future<void> _previewInstalledAutogen() {
    return _runPreview(
      () => widget.getter.previewInstalledAutogen(),
      applyTarget: _AutogenApplyTarget.installed,
    );
  }

  Future<void> _previewInstalledFdroidAutogen() {
    return _runPreview(
      () => widget.getter.previewInstalledFdroidAutogen(),
      applyTarget: _AutogenApplyTarget.installedFdroid,
    );
  }

  Future<void> _runPreview(
    Future<InstalledAutogenPreview> Function() previewer, {
    required _AutogenApplyTarget applyTarget,
  }) async {
    setState(() {
      _running = true;
      _preview = null;
      _applyTarget = applyTarget;
      _error = null;
      _applyResult = null;
    });
    try {
      final preview = await previewer();
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _applyTarget = applyTarget;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.installed_autogen_error',
          message: 'Installed autogen bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Future<void> _confirmAndApplyInstalledAutogen() async {
    final preview = _preview;
    if (preview == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _InstalledAutogenApplyDialog(preview: preview),
    );
    if (confirmed != true || !mounted) return;
    await _applyInstalledAutogen(preview);
  }

  Future<void> _applyInstalledAutogen(InstalledAutogenPreview preview) async {
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final acceptedPackageIds = preview.candidates
          .map((candidate) => candidate.packageId)
          .toList(growable: false);
      final result = switch (_applyTarget) {
        _AutogenApplyTarget.installed =>
          await widget.getter.applyInstalledAutogen(
            preview,
            acceptedPackageIds: acceptedPackageIds,
          ),
        _AutogenApplyTarget.installedFdroid =>
          await widget.getter.applyInstalledFdroidAutogen(
            preview,
            acceptedPackageIds: acceptedPackageIds,
          ),
      };
      if (!mounted) return;
      setState(() {
        _preview = null;
        _applyResult = result;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.installed_autogen_error',
          message: 'Installed autogen bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final applyResult = _applyResult;
    final canUseBridge = widget.getter.supportsInstalledAutogen;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.installedAutogenRoute,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).autogenInstalledSourceTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ElevatedButton.icon(
            key: AppKeys.previewInstalledAutogen,
            onPressed: _running || !canUseBridge
                ? null
                : _previewInstalledAutogen,
            icon: const Icon(Icons.manage_search),
            label: Text(_running ? 'Working…' : 'Preview installed autogen'),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            key: AppKeys.refreshDefaultFdroidCatalogCache,
            onPressed: _running || !canUseBridge
                ? null
                : _refreshDefaultFdroidCatalogCache,
            icon: const Icon(Icons.sync),
            label: Text(
              _running ? 'Working…' : 'Refresh F-Droid catalog cache',
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            key: AppKeys.previewInstalledFdroidAutogen,
            onPressed: _running || !canUseBridge
                ? null
                : _previewInstalledFdroidAutogen,
            icon: const Icon(Icons.apps_outage),
            label: Text(
              _running ? 'Working…' : 'Preview installed F-Droid autogen',
            ),
          ),
          if (!canUseBridge)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                key: AppKeys.installedAutogenBridgeUnavailable,
                'Getter installed-autogen bridge is not connected',
              ),
            ),
          if (preview == null && _error == null)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Text(
                key: AppKeys.installedAutogenReady,
                'Ready to preview installed app fallback packages',
              ),
            ),
          if (_error != null && _fdroidMissingPermissions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    key: AppKeys.installedAutogenError,
                    AppLocalizations.of(context).fdroidRefreshNeedsPermission,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    key: fdroidRefreshGrantKey,
                    onPressed: _running ? null : _grantFdroidRefreshPermissions,
                    icon: const Icon(Icons.shield_outlined),
                    label: Text(AppLocalizations.of(context).grantAll),
                  ),
                ],
              ),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                key: AppKeys.installedAutogenError,
                _formatGetterError(_error!),
              ),
            ),
          if (_fdroidRefresh != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.fdroidCatalogRefreshStatus,
              'F-Droid catalog ${_fdroidRefresh!.source}: ${_fdroidRefresh!.appCount} apps, ${_fdroidRefresh!.releaseCount} releases',
            ),
            Text('Cache key: ${_fdroidRefresh!.cacheKey}'),
            if (_fdroidRefresh!.diagnostics.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              ListView.builder(
                key: AppKeys.fdroidCatalogRefreshDiagnosticsList,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _fdroidRefresh!.diagnostics.length,
                itemBuilder: (context, index) {
                  final diagnostic = _fdroidRefresh!.diagnostics[index];
                  return ListTile(
                    key: AppKeys.fdroidCatalogRefreshDiagnosticRow(index),
                    title: Text(diagnostic.code),
                    subtitle: Text(diagnostic.message),
                  );
                },
              ),
            ],
          ],
          if (preview != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.installedAutogenPreview,
              l10n.autogenPreviewSummary(
                preview.summary.candidateCount,
                preview.summary.skippedCount,
              ),
            ),
            if (preview.scanStats != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  key: AppKeys.installedAutogenScanStats,
                  'Seen ${preview.scanStats!.totalSeen}, returned ${preview.scanStats!.returned}, filtered system ${preview.scanStats!.filteredSystem}, filtered self ${preview.scanStats!.filteredSelf}',
                ),
              ),
            const SizedBox(height: 16),
            Text(l10n.autogenCandidatesTitle, style: Theme.of(context).textTheme.titleMedium),
            ListView.builder(
              key: AppKeys.installedAutogenCandidatesList,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: preview.candidates.length,
              itemBuilder: (context, index) {
                final candidate = preview.candidates[index];
                return ListTile(
                  key: AppKeys.autogenCandidateRow(candidate.packageId),
                  title: Text(candidate.displayName),
                  subtitle: Text(candidate.packageId),
                );
              },
            ),
            if (preview.skipped.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Text('Skipped', style: Theme.of(context).textTheme.titleMedium),
              ListView.builder(
                key: AppKeys.installedAutogenSkipsList,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: preview.skipped.length,
                itemBuilder: (context, index) {
                  final skipped = preview.skipped[index];
                  return AutogenSkippedTile(
                    skipped: skipped,
                    getter: widget.getter,
                  );
                },
              ),
            ],
            if (preview.diagnostics.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Text(
                'Diagnostics',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ListView.builder(
                key: AppKeys.installedAutogenDiagnosticsList,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: preview.diagnostics.length,
                itemBuilder: (context, index) {
                  final diagnostic = preview.diagnostics[index];
                  return ListTile(
                    key: AppKeys.autogenDiagnosticRow(index),
                    title: Text(diagnostic.code),
                    subtitle: Text(diagnostic.message),
                  );
                },
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              key: AppKeys.applyInstalledAutogen,
              onPressed: _running || preview.candidates.isEmpty
                  ? null
                  : _confirmAndApplyInstalledAutogen,
              icon: const Icon(Icons.check),
              label: Text(l10n.autogenApply),
            ),
          ],
          if (applyResult != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.installedAutogenApplied,
              l10n.autogenApplied(applyResult.appliedCount),
            ),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: applyResult.applied.length,
              itemBuilder: (context, index) {
                final applied = applyResult.applied[index];
                return ListTile(
                  key: AppKeys.autogenAppliedRow(applied.packageId),
                  title: Text(applied.packageId),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

String _formatGetterError(GetterError error) {
  final detail = error.detail;
  if (detail == null || detail.trim().isEmpty) {
    return '${error.code}: ${error.message}';
  }
  return '${error.code}: ${error.message}\n$detail';
}

class _InstalledAutogenApplyDialog extends StatelessWidget {
  const _InstalledAutogenApplyDialog({required this.preview});

  final InstalledAutogenPreview preview;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: AppKeys.installedAutogenConfirmDialog,
      title: const Text('Apply generated packages?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Target repository: ${preview.targetRepoId}'),
            const SizedBox(height: 12),
            const Text('Packages to write:'),
            const SizedBox(height: 8),
            ...preview.candidates.map(
              (candidate) => Padding(
                key: AppKeys.autogenConfirmCandidateRow(candidate.packageId),
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(candidate.packageId),
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          key: AppKeys.cancelInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: AppKeys.confirmInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

/// Key of the grant action shown when the F-Droid catalog refresh needs
/// permissions.
const Key fdroidRefreshGrantKey = ValueKey<String>(
  'action.fdroid_refresh_grant_permissions',
);

/// Permission ids from a `getter.permission_required` refresh error.
///
/// The bridge reports code `getter.permission_required` and detail
/// `getter.permission_required:<id>,<id>`. Returns an empty list for any
/// other error.
List<String> fdroidRefreshMissingPermissions(GetterError error) {
  const prefix = 'getter.permission_required';
  if (error.code != prefix) return const <String>[];
  final text = '${error.detail ?? ''} ${error.message}';
  final start = text.indexOf('$prefix:');
  if (start < 0) return const <String>[];
  var rest = text.substring(start + prefix.length + 1).trim();
  final end = rest.indexOf(RegExp(r'''[\s"']'''));
  if (end >= 0) rest = rest.substring(0, end);
  return <String>[
    for (final id in rest.split(','))
      if (id.trim().isNotEmpty) id.trim(),
  ];
}
