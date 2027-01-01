import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/appimage_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/self_install_guard.dart';
import '../../shared/self_install_policy.dart';
import '../../shared/user_facing_error.dart';

/// Picks one `.AppImage` with the system file chooser. Injectable for tests.
typedef AppImageFilePicker = Future<String?> Function(String label);

Future<String?> systemAppImageFilePicker(String label) async {
  final file = await openFile(
    acceptedTypeGroups: <XTypeGroup>[
      XTypeGroup(
        label: label,
        extensions: const <String>['AppImage', 'appimage'],
      ),
    ],
  );
  return file?.path;
}

/// Linux page for AppImage files: scans the common folders, lets the user pick
/// any `.AppImage`, binds each one to a source, and updates by replacing the
/// file.
class AppImagePage extends StatefulWidget {
  const AppImagePage({super.key, required this.client, this.pickFile});

  final AppImageRpcClient client;
  final AppImageFilePicker? pickFile;

  @override
  State<AppImagePage> createState() => _AppImagePageState();
}

class _AppImagePageState extends State<AppImagePage> {
  List<AppImageEntry> _tracked = const <AppImageEntry>[];
  List<AppImageEntry> _found = const <AppImageEntry>[];
  List<String> _dirs = const <String>[];
  final Map<String, AppImageCheckResult> _checks =
      <String, AppImageCheckResult>{};
  bool _loading = true;
  bool _busy = false;
  String? _error;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tracked = await widget.client.list();
      final scan = await widget.client.scan();
      if (!mounted) return;
      setState(() {
        _tracked = tracked;
        _found = scan.appimages.where((e) => !e.tracked).toList();
        _dirs = scan.dirs;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = describeUserFacingError(e, AppLocalizations.of(context));
      });
    }
  }

  Future<void> _add(String path) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final entry = await widget.client.add(path);
      if (!mounted) return;
      await _refresh();
      if (!mounted) return;
      setState(() => _notice = l10n.appimageAdded(entry.displayName));
      if (entry.binding == null) {
        await _bind(entry);
      }
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = describeUserFacingError(e, AppLocalizations.of(context)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndAdd() async {
    final l10n = AppLocalizations.of(context);
    final picker = widget.pickFile ?? systemAppImageFilePicker;
    final String? path;
    try {
      path = await picker(l10n.appimageFileTypeLabel);
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = describeUserFacingError(e, AppLocalizations.of(context)),
        );
      }
      return;
    }
    if (path == null || !mounted) return;
    await _add(path);
  }

  Future<void> _bind(AppImageEntry entry) async {
    final binding = await showDialog<_BindChoice>(
      context: context,
      builder: (_) => _BindDialog(
        initial: entry.binding ?? entry.suggestedBinding,
        suggested: entry.binding == null && entry.suggestedBinding != null,
        updateInformation: entry.updateInformation,
      ),
    );
    if (binding == null || !mounted) return;
    try {
      await widget.client.bind(entry.path, binding.binding);
      _checks.remove(entry.path);
      await _refresh();
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = describeUserFacingError(e, AppLocalizations.of(context)),
        );
      }
    }
  }

  Future<void> _check(String? path) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final results = await widget.client.check(path: path);
      if (!mounted) return;
      setState(() {
        for (final r in results) {
          _checks[r.path] = r;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = describeUserFacingError(e, AppLocalizations.of(context)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _update(String path) async {
    final l10n = AppLocalizations.of(context);
    if (selfOverwriteBlocked(path)) {
      setState(() => _notice = l10n.selfInstallManagedExternally);
      return;
    }
    setState(() {
      _busy = true;
      _notice = null;
    });
    try {
      final results = await widget.client.update(path: path);
      if (!mounted) return;
      final r = results.isEmpty ? null : results.first;
      await _refresh();
      if (!mounted || r == null) return;
      setState(() {
        _checks[r.path] = r;
        if (r.updated) {
          _notice = l10n.appimageUpdated(
            r.currentVersion ?? l10n.appimageUnknownVersion,
          );
        } else if (r.reason == 'directory_not_writable') {
          _notice = l10n.appimageNotWritable;
        } else if (r.error != null) {
          _error = r.error;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = describeUserFacingError(e, AppLocalizations.of(context)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(AppImageEntry entry) async {
    try {
      await widget.client.remove(entry.path);
      _checks.remove(entry.path);
      await _refresh();
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _error = describeUserFacingError(e, AppLocalizations.of(context)),
        );
      }
    }
  }

  String _statusText(AppLocalizations l10n, AppImageCheckResult r) {
    switch (r.status) {
      case 'updated':
        return l10n.appimageUpdated(
          r.currentVersion ?? l10n.appimageUnknownVersion,
        );
      case 'update_available':
        return r.directoryWritable
            ? l10n.appimageUpdateAvailable(r.latestVersion ?? '')
            : '${l10n.appimageUpdateAvailable(r.latestVersion ?? '')} ${l10n.appimageNotWritable}';
      case 'up_to_date':
        return l10n.appimageUpToDate;
      case 'unbound':
        return l10n.appimageUnbound;
      case 'no_matching_asset':
        return l10n.appimageNoMatchingAsset;
      case 'unknown_version':
        return l10n.appimageUnknownVersion;
      default:
        return r.error ?? r.status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appimageTitle),
        actions: <Widget>[
          IconButton(
            key: const Key('appimage_rescan'),
            tooltip: l10n.appimageScan,
            icon: const Icon(Icons.refresh),
            onPressed: _busy ? null : _refresh,
          ),
          IconButton(
            key: const Key('appimage_check_all'),
            tooltip: l10n.appimageCheckAll,
            icon: const Icon(Icons.update),
            onPressed: _busy || _tracked.isEmpty ? null : () => _check(null),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('appimage_add_file'),
        onPressed: _busy ? null : _pickAndAdd,
        icon: const Icon(Icons.file_open_outlined),
        label: Text(l10n.appimageAdd),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: <Widget>[
                Text(
                  l10n.appimageDescription,
                  style: theme.textTheme.bodyMedium,
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      _error!,
                      key: const Key('appimage_error'),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                if (_notice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_notice!, key: const Key('appimage_notice')),
                  ),
                const SizedBox(height: 16),
                Text(l10n.appimageFound, style: theme.textTheme.titleMedium),
                if (_dirs.isNotEmpty)
                  Text(
                    l10n.appimageScannedFolders(_dirs.join(', ')),
                    style: theme.textTheme.bodySmall,
                  ),
                if (_found.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.appimageNoFound),
                  ),
                for (final entry in _found)
                  ListTile(
                    key: Key('appimage_found_${entry.path}'),
                    leading: const Icon(Icons.apps_outlined),
                    title: Text(entry.displayName),
                    subtitle: Text(
                      '${l10n.appimageVersion(entry.version ?? l10n.appimageUnknownVersion)}\n${entry.path}',
                    ),
                    isThreeLine: true,
                    trailing: FilledButton.tonal(
                      onPressed: _busy ? null : () => _add(entry.path),
                      child: Text(l10n.appimageAddFound),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(l10n.appimageTracked, style: theme.textTheme.titleMedium),
                if (_tracked.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l10n.appimageEmpty),
                  ),
                for (final entry in _tracked) _trackedTile(l10n, entry),
              ],
            ),
    );
  }

  Widget _trackedTile(AppLocalizations l10n, AppImageEntry entry) {
    final check = _checks[entry.path];
    final binding = entry.binding;
    final lines = <String>[
      l10n.appimageVersion(entry.version ?? l10n.appimageUnknownVersion),
      binding == null
          ? l10n.appimageUnbound
          : l10n.appimageBoundTo(binding.describe()),
      if (check != null) _statusText(l10n, check),
      entry.path,
    ];
    final canUpdate =
        check != null &&
        (check.updateAvailable || check.status == 'unknown_version') &&
        check.directoryWritable;
    return Card(
      key: Key('appimage_tracked_${entry.path}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              entry.displayName,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final line in lines)
              Text(line, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                OutlinedButton(
                  onPressed: _busy ? null : () => _bind(entry),
                  child: Text(l10n.appimageBindSource),
                ),
                OutlinedButton(
                  onPressed: _busy || binding == null
                      ? null
                      : () => _check(entry.path),
                  child: Text(l10n.appimageCheck),
                ),
                SelfInstallActionGuard(
                  targetPath: entry.path,
                  builder: (context, selfDisabled, tooltip) =>
                      selfInstallTooltip(
                        disabled: selfDisabled,
                        tooltip: tooltip,
                        child: FilledButton(
                          onPressed: _busy || !canUpdate || selfDisabled
                              ? null
                              : () => _update(entry.path),
                          child: Text(l10n.appimageUpdate),
                        ),
                      ),
                ),
                TextButton(
                  onPressed: _busy ? null : () => _remove(entry),
                  child: Text(l10n.appimageRemove),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BindChoice {
  const _BindChoice(this.binding);
  final AppImageBinding? binding;
}

class _BindDialog extends StatefulWidget {
  const _BindDialog({
    required this.initial,
    required this.suggested,
    this.updateInformation,
  });

  final AppImageBinding? initial;
  final bool suggested;
  final String? updateInformation;

  @override
  State<_BindDialog> createState() => _BindDialogState();
}

class _BindDialogState extends State<_BindDialog> {
  late String _kind;
  final TextEditingController _owner = TextEditingController();
  final TextEditingController _repo = TextEditingController();
  final TextEditingController _api = TextEditingController();
  final TextEditingController _package = TextEditingController();
  final TextEditingController _repository = TextEditingController();
  final TextEditingController _url = TextEditingController();
  final TextEditingController _include = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initial?.json;
    _kind = (initial?['kind'] as String?) ?? 'github';
    if (initial != null) {
      _owner.text = (initial['owner'] as String?) ?? '';
      _repo.text = (initial['repo'] as String?) ?? '';
      _api.text = (initial['api_base_url'] as String?) ?? '';
      _package.text = (initial['package_id'] as String?) ?? '';
      _repository.text = (initial['repository_id'] as String?) ?? '';
      _url.text = (initial['url'] as String?) ?? '';
      _include.text = (initial['include'] as String?) ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _owner,
      _repo,
      _api,
      _package,
      _repository,
      _url,
      _include,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _opt(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  AppImageBinding? _build() {
    final include = _opt(_include);
    switch (_kind) {
      case 'github':
      case 'gitea':
        return AppImageBinding(<String, Object?>{
          'kind': _kind,
          'owner': _owner.text.trim(),
          'repo': _repo.text.trim(),
          'api_base_url': ?_opt(_api),
          'include': ?include,
        });
      case 'gitlab':
        return AppImageBinding(<String, Object?>{
          'kind': 'gitlab',
          'owner': _owner.text.trim(),
          'repo': _repo.text.trim(),
          'api_base_url': ?_opt(_api),
          'include': ?include,
        });
      case 'package':
        return AppImageBinding(<String, Object?>{
          'kind': 'package',
          'package_id': _package.text.trim(),
          'repository_id': ?_opt(_repository),
          'include': ?include,
        });
      case 'url':
        return AppImageBinding(<String, Object?>{
          'kind': 'url',
          'url': _url.text.trim(),
        });
    }
    return null;
  }

  bool get _valid {
    switch (_kind) {
      case 'github':
      case 'gitlab':
      case 'gitea':
        return _owner.text.trim().isNotEmpty && _repo.text.trim().isNotEmpty;
      case 'package':
        return _package.text.trim().contains('/');
      case 'url':
        return _url.text.trim().startsWith('http');
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final forge = _kind == 'github' || _kind == 'gitlab' || _kind == 'gitea';
    return AlertDialog(
      title: Text(l10n.appimageBindSource),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (widget.suggested)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(l10n.appimageSuggested),
                ),
              DropdownButtonFormField<String>(
                key: const Key('appimage_bind_kind'),
                initialValue: _kind,
                decoration: InputDecoration(labelText: l10n.appimageSourceKind),
                items: <DropdownMenuItem<String>>[
                  const DropdownMenuItem(
                    value: 'github',
                    child: Text('GitHub'),
                  ),
                  const DropdownMenuItem(
                    value: 'gitlab',
                    child: Text('GitLab'),
                  ),
                  DropdownMenuItem(
                    value: 'gitea',
                    child: Text(l10n.appimageKindGitea),
                  ),
                  DropdownMenuItem(
                    value: 'package',
                    child: Text(l10n.appimageKindPackage),
                  ),
                  DropdownMenuItem(
                    value: 'url',
                    child: Text(l10n.appimageKindUrl),
                  ),
                ],
                onChanged: (v) => setState(() => _kind = v ?? _kind),
              ),
              if (forge) ...<Widget>[
                TextField(
                  key: const Key('appimage_bind_owner'),
                  controller: _owner,
                  decoration: InputDecoration(labelText: l10n.appimageOwner),
                  onChanged: (_) => setState(() {}),
                ),
                TextField(
                  key: const Key('appimage_bind_repo'),
                  controller: _repo,
                  decoration: InputDecoration(labelText: l10n.appimageRepo),
                  onChanged: (_) => setState(() {}),
                ),
                if (_kind != 'github' || _api.text.isNotEmpty)
                  TextField(
                    controller: _api,
                    decoration: InputDecoration(
                      labelText: l10n.appimageApiBaseUrl,
                    ),
                  ),
              ],
              if (_kind == 'package') ...<Widget>[
                TextField(
                  key: const Key('appimage_bind_package'),
                  controller: _package,
                  decoration: InputDecoration(
                    labelText: l10n.appimagePackageId,
                    hintText: 'generic/owner/repo',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                TextField(
                  controller: _repository,
                  decoration: InputDecoration(
                    labelText: l10n.appimageRepositoryId,
                  ),
                ),
              ],
              if (_kind == 'url')
                TextField(
                  key: const Key('appimage_bind_url'),
                  controller: _url,
                  decoration: InputDecoration(labelText: l10n.appimageUrl),
                  onChanged: (_) => setState(() {}),
                ),
              if (_kind != 'url')
                TextField(
                  controller: _include,
                  decoration: InputDecoration(labelText: l10n.appimageInclude),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        if (widget.initial != null)
          TextButton(
            onPressed: () => Navigator.of(context).pop(const _BindChoice(null)),
            child: Text(l10n.appimageUnbind),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.appimageCancel),
        ),
        FilledButton(
          key: const Key('appimage_bind_save'),
          onPressed: _valid
              ? () => Navigator.of(context).pop(_BindChoice(_build()))
              : null,
          child: Text(l10n.appimageSave),
        ),
      ],
    );
  }
}
