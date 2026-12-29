import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/backup_bundle.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';

/// Settings → Data: local backup & restore and WebDAV backup & restore
/// (replaces the legacy `RestoreActivity`).
class DataBackupPage extends StatefulWidget {
  const DataBackupPage({super.key, required this.getter, required this.host});

  final Object getter;
  final DataHostClient host;

  @override
  State<DataBackupPage> createState() => _DataBackupPageState();
}

class _DataBackupPageState extends State<DataBackupPage> {
  final TextEditingController _url = TextEditingController();
  final TextEditingController _path = TextEditingController();
  final TextEditingController _filename = TextEditingController();
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  WebDavSettings _webdav = const WebDavSettings();
  bool _loaded = false;
  bool _busy = false;
  String? _status;
  bool _statusError = false;
  List<String> _remoteFiles = const <String>[];

  GetterBackupService? get _service {
    final getter = widget.getter;
    return getter is LocalGetterRpcClient ? GetterBackupService(getter) : null;
  }

  @override
  void initState() {
    super.initState();
    _loadWebDav();
  }

  @override
  void dispose() {
    _url.dispose();
    _path.dispose();
    _filename.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _loadWebDav() async {
    final settings = await widget.host.webdavConfig();
    if (!mounted) return;
    setState(() {
      _webdav = settings;
      _url.text = settings.url;
      _path.text = settings.path;
      _filename.text = settings.filename;
      _username.text = settings.username;
      _loaded = true;
    });
  }

  void _setStatus(String message, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _status = message;
      _statusError = error;
      _busy = false;
    });
  }

  void _start() {
    setState(() {
      _busy = true;
      _status = null;
    });
  }

  String _message(Map<String, Object?> json, String fallback) {
    final m = json['message'];
    return m is String && m.isNotEmpty ? m : fallback;
  }

  Future<BackupBundle?> _export() async {
    final service = _service;
    if (service == null) {
      _setStatus(
        'Backup needs the getter JSON-RPC bridge, which is not available here.',
        error: true,
      );
      return null;
    }
    try {
      return await service.exportBundle();
    } catch (error) {
      _setStatus('Could not read getter configuration: $error', error: true);
      return null;
    }
  }

  Future<void> _exportLocal() async {
    _start();
    final bundle = await _export();
    if (bundle == null) return;
    final text = bundle.content;
    final result = await widget.host.exportBackupDocument(
      content: text,
      suggestedName: backupSuggestedName(),
    );
    final status = result['status'];
    if (status == 'success') {
      _setStatus('Backup saved (${bundle.fileCount} files).');
    } else if (status == 'cancelled') {
      _setStatus('Export cancelled.');
    } else if (status == 'unavailable') {
      if (!mounted) return;
      setState(() => _busy = false);
      await _showTextDialog(
        'Backup (${bundle.fileCount} files)',
        text,
        note:
            'The system file picker is only available on Android. '
            'Copy this backup text and save it somewhere safe.',
      );
    } else {
      _setStatus(_message(result, 'Export failed.'), error: true);
    }
  }

  Future<void> _showTextDialog(String title, String text, {String? note}) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (note != null) ...<Widget>[
                Text(note),
                const SizedBox(height: 8),
              ],
              Flexible(
                child: SingleChildScrollView(child: SelectableText(text)),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<String?> _pasteDialog() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Paste backup'),
        content: SizedBox(
          width: 480,
          child: TextField(
            key: AppKeys.backupPasteField,
            controller: controller,
            maxLines: 12,
            decoration: const InputDecoration(
              hintText: 'Paste the contents of an UpgradeAll backup file',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: AppKeys.backupPasteConfirm,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
    final text = controller.text;
    return ok == true ? text : null;
  }

  Future<void> _importLocal() async {
    _start();
    final result = await widget.host.importBackupDocument();
    final status = result['status'];
    String? text;
    if (status == 'success' && result['content'] is String) {
      text = result['content'] as String;
    } else if (status == 'cancelled') {
      _setStatus('Restore cancelled.');
      return;
    } else if (status == 'unavailable') {
      if (!mounted) return;
      setState(() => _busy = false);
      text = await _pasteDialog();
      if (text == null) return;
      _start();
    } else {
      _setStatus(
        _message(result, 'Could not open the backup file.'),
        error: true,
      );
      return;
    }
    await _restoreText(text);
  }

  Future<void> _showIdHelp() {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.restoreNodeIdHelp),
        content: Text('${l10n.restoreNodeIdUse}\n${l10n.nodeIdWarning}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
  }

  // null cancels the whole restore; false restores configuration only.
  Future<bool?> _confirmRestore(BackupPreview preview, String? source) {
    final l10n = AppLocalizations.of(context);
    var restoreId = false;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        icon: const Icon(Icons.settings_backup_restore),
        title: Text(l10n.restoreBackupTitle),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (source != null) Text(source),
            Text(
              [
                l10n.restoreBackupFiles(preview.fileCount),
                ?preview.createdAt,
              ].join(' · '),
            ),
            const SizedBox(height: 12),
            Text(l10n.restoreBackupBody),
            if (preview.nodeId case final id?) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: StatefulBuilder(
                      builder: (context, setChoice) => CheckboxListTile(
                        key: AppKeys.restoreNodeId,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: restoreId,
                        onChanged: (value) =>
                            setChoice(() => restoreId = value == true),
                        title: Text(l10n.restoreNodeId),
                      ),
                    ),
                  ),
                  IconButton(
                    key: AppKeys.restoreNodeIdHelp,
                    tooltip: l10n.restoreNodeIdHelp,
                    icon: const Icon(Icons.help_outline),
                    onPressed: _showIdHelp,
                  ),
                ],
              ),
              Text(id),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: AppKeys.backupRestoreConfirm,
            onPressed: () => Navigator.pop(context, restoreId),
            child: Text(l10n.restoreBackupAction),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreText(String text, {String? source}) async {
    final service = _service;
    if (service == null) {
      _setStatus(
        'Restore needs the getter JSON-RPC bridge, which is not available here.',
        error: true,
      );
      return;
    }
    final RestoreReport report;
    try {
      final preview = await service.previewBundle(text);
      if (!mounted) return;
      setState(() => _busy = false);
      final restoreId = await _confirmRestore(preview, source);
      if (!mounted) return;
      if (restoreId == null) {
        _setStatus('Restore cancelled.');
        return;
      }
      _start();
      report = await service.restoreBundle(text, restoreId: restoreId);
    } catch (error) {
      _setStatus(
        error is GetterRpcException ? error.message : '$error',
        error: true,
      );
      return;
    }
    if (report.failed.isEmpty) {
      _setStatus('Restored ${report.restored.length} files.');
    } else {
      final details = report.failed.entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; ');
      _setStatus(
        'Restored ${report.restored.length} files, '
        '${report.failed.length} failed — $details',
        error: true,
      );
    }
  }

  Future<bool> _saveWebDav() async {
    final password = _password.text;
    final saved = await widget.host.setWebdavConfig(
      url: _url.text.trim(),
      path: _path.text.trim(),
      filename: _filename.text.trim().isEmpty
          ? WebDavSettings.defaultFilename
          : _filename.text.trim(),
      username: _username.text.trim(),
      password: password.isEmpty ? null : password,
    );
    _password.clear();
    if (!mounted) return false;
    setState(() => _webdav = saved);
    if (!saved.available) {
      _setStatus('WebDAV needs the Android host bridge.', error: true);
      return false;
    }
    return true;
  }

  Future<void> _saveWebDavPressed() async {
    _start();
    if (await _saveWebDav()) _setStatus('WebDAV settings saved.');
  }

  Future<void> _clearWebDavPassword() async {
    _start();
    final saved = await widget.host.setWebdavConfig(
      url: _url.text.trim(),
      path: _path.text.trim(),
      filename: _filename.text.trim(),
      username: _username.text.trim(),
      password: '',
    );
    if (!mounted) return;
    setState(() => _webdav = saved);
    _setStatus('WebDAV password removed.');
  }

  Future<void> _testWebDav() async {
    _start();
    if (!await _saveWebDav()) return;
    final result = await widget.host.webdavTest();
    if (result['ok'] == true) {
      final files = result['files'];
      if (mounted) {
        setState(() {
          _remoteFiles = <String>[
            if (files is List)
              for (final f in files)
                if (f is String) f,
          ];
        });
      }
      _setStatus(_message(result, 'Connected to the WebDAV server.'));
    } else {
      _setStatus(_message(result, 'WebDAV connection failed.'), error: true);
    }
  }

  Future<void> _uploadWebDav() async {
    _start();
    if (!await _saveWebDav()) return;
    final bundle = await _export();
    if (bundle == null) return;
    final result = await widget.host.webdavUpload(content: bundle.content);
    if (result['ok'] == true) {
      _setStatus(
        _message(result, 'Backup uploaded (${bundle.fileCount} files).'),
      );
    } else {
      _setStatus(_message(result, 'WebDAV upload failed.'), error: true);
    }
  }

  Future<void> _downloadWebDav([String? filename]) async {
    _start();
    if (!await _saveWebDav()) return;
    final result = await widget.host.webdavDownload(filename: filename);
    if (result['ok'] != true || result['content'] is! String) {
      _setStatus(_message(result, 'WebDAV download failed.'), error: true);
      return;
    }
    if (!mounted) return;
    await _restoreText(
      result['content'] as String,
      source: 'WebDAV · ${filename ?? _webdav.filename}',
    );
  }

  Future<void> _listWebDav() async {
    _start();
    if (!await _saveWebDav()) return;
    final result = await widget.host.webdavList();
    if (result['ok'] != true) {
      _setStatus(
        _message(result, 'Could not list WebDAV backups.'),
        error: true,
      );
      return;
    }
    final files = result['files'];
    if (mounted) {
      setState(() {
        _remoteFiles = <String>[
          if (files is List)
            for (final f in files)
              if (f is String) f,
        ];
      });
    }
    _setStatus(
      _remoteFiles.isEmpty
          ? 'No backups found in the WebDAV folder.'
          : '${_remoteFiles.length} backups found. Tap one to restore it.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _status;
    return Scaffold(
      key: AppKeys.dataBackupRoute,
      appBar: AppBar(title: const Text('Backup & restore')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: <Widget>[
              if (_busy)
                const LinearProgressIndicator(key: AppKeys.backupProgress),
              if (status != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    key: AppKeys.backupStatus,
                    color: _statusError
                        ? theme.colorScheme.errorContainer
                        : theme.colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: _statusError
                              ? theme.colorScheme.onErrorContainer
                              : theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                ),
              const SectionHeader('Local backup'),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(AppLocalizations.of(context).backupNodeIdNote),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Backs up getter configuration and tracked packages: files '
                  'under etc/portage (including repositories and user hooks), '
                  'world and world_sets. Credentials and secrets (tokens, '
                  'passwords, cookies) are stored in the Android Keystore and '
                  'are excluded from backups for security.',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.icon(
                      key: AppKeys.backupExport,
                      onPressed: _busy ? null : _exportLocal,
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Export backup'),
                    ),
                    OutlinedButton.icon(
                      key: AppKeys.backupImport,
                      onPressed: _busy ? null : _importLocal,
                      icon: const Icon(Icons.settings_backup_restore),
                      label: const Text('Restore from file'),
                    ),
                  ],
                ),
              ),
              const SectionHeader('WebDAV'),
              if (_loaded && !_webdav.available)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Text('WebDAV backup needs the Android host bridge.'),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: <Widget>[
                    TextField(
                      key: AppKeys.webdavUrl,
                      controller: _url,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Server URL',
                        hintText: 'https://dav.example.com/remote.php/dav',
                      ),
                    ),
                    TextField(
                      key: AppKeys.webdavPath,
                      controller: _path,
                      decoration: const InputDecoration(
                        labelText: 'Remote folder (optional)',
                        hintText: 'UpgradeAll',
                      ),
                    ),
                    TextField(
                      key: AppKeys.webdavFilename,
                      controller: _filename,
                      decoration: const InputDecoration(
                        labelText: 'Backup filename',
                      ),
                    ),
                    TextField(
                      key: AppKeys.webdavUsername,
                      controller: _username,
                      decoration: const InputDecoration(
                        labelText: 'Username (optional)',
                      ),
                    ),
                    TextField(
                      key: AppKeys.webdavPassword,
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password (optional)',
                        helperText: _webdav.hasPassword
                            ? 'A password is stored in the Android Keystore. '
                                  'Leave empty to keep it.'
                            : 'Stored encrypted in the Android Keystore.',
                      ),
                    ),
                    if (_webdav.hasPassword)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          onPressed: _busy ? null : _clearWebDavPassword,
                          child: const Text('Remove stored password'),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton(
                          key: AppKeys.webdavSave,
                          onPressed: _busy ? null : _saveWebDavPressed,
                          child: const Text('Save'),
                        ),
                        OutlinedButton.icon(
                          key: AppKeys.webdavTest,
                          onPressed: _busy ? null : _testWebDav,
                          icon: const Icon(Icons.wifi_tethering),
                          label: const Text('Test connection'),
                        ),
                        FilledButton.icon(
                          key: AppKeys.webdavUpload,
                          onPressed: _busy ? null : _uploadWebDav,
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: const Text('Back up to WebDAV'),
                        ),
                        OutlinedButton.icon(
                          key: AppKeys.webdavRestore,
                          onPressed: _busy ? null : () => _downloadWebDav(),
                          icon: const Icon(Icons.cloud_download_outlined),
                          label: const Text('Restore from WebDAV'),
                        ),
                        TextButton.icon(
                          key: AppKeys.webdavList,
                          onPressed: _busy ? null : _listWebDav,
                          icon: const Icon(Icons.list),
                          label: const Text('List backups'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_remoteFiles.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: <Widget>[
                        for (final file in _remoteFiles)
                          ListTile(
                            leading: const Icon(Icons.description_outlined),
                            title: Text(file),
                            trailing: const Icon(Icons.settings_backup_restore),
                            onTap: _busy ? null : () => _downloadWebDav(file),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
