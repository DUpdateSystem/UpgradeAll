import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';

class InstalledAutogenPage extends StatefulWidget {
  const InstalledAutogenPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<InstalledAutogenPage> createState() => _InstalledAutogenPageState();
}

enum _AutogenApplyTarget { installed, installedFdroid, github }

class _InstalledAutogenPageState extends State<InstalledAutogenPage> {
  InstalledAutogenPreview? _preview;
  FdroidCatalogCacheRefreshResult? _fdroidRefresh;
  InstalledAutogenApplyResult? _applyResult;
  GetterError? _error;
  bool _running = false;
  _AutogenApplyTarget _applyTarget = _AutogenApplyTarget.installed;
  String _githubOwner = '';
  String _githubRepo = '';
  String _githubAndroidPackage = '';
  String _githubDisplayName = '';

  Future<void> _refreshDefaultFdroidCatalogCache() async {
    setState(() {
      _running = true;
      _preview = null;
      _fdroidRefresh = null;
      _applyResult = null;
      _error = null;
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

  Future<void> _previewGithubAutogen() {
    final owner = _githubOwner.trim();
    final repo = _githubRepo.trim();
    final androidPackage = _githubAndroidPackage.trim();
    final displayName = _githubDisplayName.trim();
    if (owner.isEmpty || repo.isEmpty || androidPackage.isEmpty) {
      setState(() {
        _preview = null;
        _applyResult = null;
        _error = const GetterError(
          code: 'bridge.github_autogen_input_error',
          message: 'GitHub autogen input is incomplete',
          detail: 'Owner, repository, and Android package are required',
        );
      });
      return Future<void>.value();
    }
    return _runPreview(
      () => widget.getter.previewGithubAutogen(
        GithubAutogenPreviewInput(
          owner: owner,
          repo: repo,
          androidPackage: androidPackage,
          displayName: displayName.isEmpty ? null : displayName,
        ),
      ),
      applyTarget: _AutogenApplyTarget.github,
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
        _AutogenApplyTarget.github => await widget.getter.applyGithubAutogen(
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
    final l10n = AppLocalizations.of(context);
    final canUseBridge = widget.getter.supportsInstalledAutogen;
    return Scaffold(
      key: AppKeys.installedAutogenRoute,
      appBar: AppBar(title: Text(l10n.autogenTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          ElevatedButton.icon(
            key: AppKeys.previewInstalledAutogen,
            onPressed: _running || !canUseBridge
                ? null
                : _previewInstalledAutogen,
            icon: const Icon(Icons.manage_search),
            label: Text(_running ? l10n.autogenWorking : l10n.autogenPreviewInstalled),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            key: AppKeys.refreshDefaultFdroidCatalogCache,
            onPressed: _running || !canUseBridge
                ? null
                : _refreshDefaultFdroidCatalogCache,
            icon: const Icon(Icons.sync),
            label: Text(
              _running ? l10n.autogenWorking : l10n.autogenRefreshFdroid,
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
              _running ? l10n.autogenWorking : l10n.autogenPreviewFdroid,
            ),
          ),
          if (!canUseBridge)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                key: AppKeys.installedAutogenBridgeUnavailable,
                l10n.autogenBridgeUnavailable,
              ),
            ),
          if (preview == null && _error == null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                key: AppKeys.installedAutogenReady,
                l10n.autogenReady,
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                key: AppKeys.installedAutogenError,
                _error!.message.isNotEmpty &&
                        Localizations.localeOf(context).languageCode == 'en'
                    ? _formatGetterError(_error!)
                    : l10n.autogenFailed,
              ),
            ),
          if (_fdroidRefresh != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.fdroidCatalogRefreshStatus,
              l10n.autogenFdroidStatus(
                switch (_fdroidRefresh!.source) {
                  'cache' => l10n.autogenSourceCache,
                  'refreshed' => l10n.autogenSourceRefreshed,
                  'stale' => l10n.autogenSourceStale,
                  final other => other,
                },
                _fdroidRefresh!.appCount,
                _fdroidRefresh!.releaseCount,
              ),
            ),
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
                    title: Text(
                      diagnostic.message.isNotEmpty
                          ? appDiagnosticText(
                              AppLocalizations.of(context),
                              code: diagnostic.code,
                              message: diagnostic.message,
                            )
                          : AppLocalizations.of(context).autogenDiagnostics,
                    ),
                  );
                },
              ),
            ],
          ],
          if (preview != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.installedAutogenPreview,
              l10n.autogenSummary(
                preview.summary.candidateCount,
                preview.summary.skippedCount,
              ),
            ),
            if (preview.scanStats != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  key: AppKeys.installedAutogenScanStats,
                  l10n.autogenScanStats(
                    preview.scanStats!.totalSeen,
                    preview.scanStats!.returned,
                    preview.scanStats!.filteredSystem,
                    preview.scanStats!.filteredSelf,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Text(l10n.autogenCandidates, style: Theme.of(context).textTheme.titleMedium),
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
                  subtitle: Text(
                    candidate.packageId,
                  ),
                );
              },
            ),
            if (preview.skipped.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Text(l10n.autogenSkipped, style: Theme.of(context).textTheme.titleMedium),
              ListView.builder(
                key: AppKeys.installedAutogenSkipsList,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: preview.skipped.length,
                itemBuilder: (context, index) {
                  final skipped = preview.skipped[index];
                  return ListTile(
                    key: AppKeys.autogenSkipRow(skipped.packageId),
                    title: Text(skipped.packageId),
                    subtitle: Text(
                      autogenSkipReason(l10n, skipped.reason, skipped.coveringRepoId),
                    ),
                  );
                },
              ),
            ],
            if (preview.diagnostics.isNotEmpty) ...<Widget>[
              const SizedBox(height: 16),
              Text(
                l10n.autogenDiagnostics,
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
                    title: Text(
                      diagnostic.message.isNotEmpty
                          ? appDiagnosticText(
                              AppLocalizations.of(context),
                              code: diagnostic.code,
                              message: diagnostic.message,
                            )
                          : AppLocalizations.of(context).autogenDiagnostics,
                    ),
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
              label: Text(l10n.autogenApplyAll),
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
                  subtitle: null,
                );
              },
            ),
          ],
          const SizedBox(height: 24),
          Text(
            l10n.autogenGithubSection,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            key: AppKeys.githubAutogenOwnerField,
            decoration: InputDecoration(labelText: l10n.autogenGithubOwner),
            textInputAction: TextInputAction.next,
            onChanged: (value) => _githubOwner = value,
          ),
          TextField(
            key: AppKeys.githubAutogenRepoField,
            decoration: InputDecoration(labelText: l10n.autogenGithubRepo),
            textInputAction: TextInputAction.next,
            onChanged: (value) => _githubRepo = value,
          ),
          TextField(
            key: AppKeys.githubAutogenAndroidPackageField,
            decoration: InputDecoration(labelText: l10n.autogenAndroidPackage),
            textInputAction: TextInputAction.next,
            onChanged: (value) => _githubAndroidPackage = value,
          ),
          TextField(
            key: AppKeys.githubAutogenDisplayNameField,
            decoration: InputDecoration(
              labelText: l10n.autogenDisplayName,
            ),
            textInputAction: TextInputAction.done,
            onChanged: (value) => _githubDisplayName = value,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            key: AppKeys.previewGithubAutogen,
            onPressed: _running || !canUseBridge ? null : _previewGithubAutogen,
            icon: const Icon(Icons.code),
            label: Text(
              _running ? l10n.autogenWorking : l10n.autogenPreviewGithub,
            ),
          ),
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
      title: Text(AppLocalizations.of(context).autogenConfirmTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              AppLocalizations.of(
                context,
              ).autogenTargetRepo(preview.targetRepoId),
            ),
            if (preview.targetRepoPath != null) Text(preview.targetRepoPath!),
            const SizedBox(height: 12),
            Text(AppLocalizations.of(context).autogenPackagesToWrite),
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
          child: Text(AppLocalizations.of(context).cancel),
        ),
        FilledButton(
          key: AppKeys.confirmInstalledAutogenApply,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(AppLocalizations.of(context).apply),
        ),
      ],
    );
  }
}
