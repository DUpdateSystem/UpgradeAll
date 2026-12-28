import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';

class InstalledAutogenPage extends StatefulWidget {
  const InstalledAutogenPage({
    super.key,
    required this.getter,
    this.initialGithubOwner,
    this.initialGithubRepo,
  });

  final GetterAdapter getter;

  /// Prefills the GitHub owner field, for example after Add package detects a URL.
  final String? initialGithubOwner;

  /// Prefills the GitHub repository field.
  final String? initialGithubRepo;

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
  late final TextEditingController _githubOwner;
  late final TextEditingController _githubRepo;
  final TextEditingController _githubAndroidPackage = TextEditingController();
  final TextEditingController _githubDisplayName = TextEditingController();

  @override
  void initState() {
    super.initState();
    _githubOwner = TextEditingController(text: widget.initialGithubOwner ?? '');
    _githubRepo = TextEditingController(text: widget.initialGithubRepo ?? '');
  }

  @override
  void dispose() {
    _githubOwner.dispose();
    _githubRepo.dispose();
    _githubAndroidPackage.dispose();
    _githubDisplayName.dispose();
    super.dispose();
  }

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
    final owner = _githubOwner.text.trim();
    final repo = _githubRepo.text.trim();
    final androidPackage = _githubAndroidPackage.text.trim();
    final displayName = _githubDisplayName.text.trim();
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
    final canUseBridge = widget.getter.supportsInstalledAutogen;
    return Scaffold(
      key: AppKeys.installedAutogenRoute,
      appBar: AppBar(title: const Text('Installed autogen')),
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
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                key: AppKeys.installedAutogenError,
                describeGetterError(_error!, AppLocalizations.of(context)),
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
              '${preview.summary.candidateCount} candidates, ${preview.summary.skippedCount} skipped',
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
            Text('Candidates', style: Theme.of(context).textTheme.titleMedium),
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
                    '${candidate.packageId} • ${candidate.outputRelativePath}',
                  ),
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
                  return ListTile(
                    key: AppKeys.autogenSkipRow(skipped.packageId),
                    title: Text(skipped.packageId),
                    subtitle: Text(
                      '${skipped.reason}${skipped.coveringRepoId == null ? '' : ' • ${skipped.coveringRepoId}'}',
                    ),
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
              label: const Text('Apply all candidates'),
            ),
          ],
          if (applyResult != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(
              key: AppKeys.installedAutogenApplied,
              'Applied ${applyResult.appliedCount} packages',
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
                  subtitle: Text(applied.outputRelativePath),
                );
              },
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'GitHub Android APK autogen',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextField(
            key: AppKeys.githubAutogenOwnerField,
            controller: _githubOwner,
            decoration: const InputDecoration(labelText: 'GitHub owner'),
            textInputAction: TextInputAction.next,
          ),
          TextField(
            key: AppKeys.githubAutogenRepoField,
            controller: _githubRepo,
            decoration: const InputDecoration(labelText: 'GitHub repository'),
            textInputAction: TextInputAction.next,
          ),
          TextField(
            key: AppKeys.githubAutogenAndroidPackageField,
            controller: _githubAndroidPackage,
            decoration: const InputDecoration(labelText: 'Android package'),
            textInputAction: TextInputAction.next,
          ),
          TextField(
            key: AppKeys.githubAutogenDisplayNameField,
            controller: _githubDisplayName,
            decoration: const InputDecoration(
              labelText: 'Display name (optional)',
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            key: AppKeys.previewGithubAutogen,
            onPressed: _running || !canUseBridge ? null : _previewGithubAutogen,
            icon: const Icon(Icons.code),
            label: Text(
              _running ? 'Working…' : 'Preview GitHub Android APK autogen',
            ),
          ),
        ],
      ),
    );
  }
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
            if (preview.targetRepoPath != null) Text(preview.targetRepoPath!),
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
