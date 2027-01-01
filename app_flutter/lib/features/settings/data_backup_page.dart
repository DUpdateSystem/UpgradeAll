import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_locales.dart';
import '../../l10n/gen/app_localizations.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../../getter_adapter.dart';
import '../../data/backup_bundle.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../shared/ui_labels.dart';
import '../../shared/page_layout.dart';
import '../../shared/widgets.dart';
import 'backup_messages.dart';
import '../../shared/unsaved_changes_guard.dart';
import '../../shared/window_size.dart';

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
    return getter is GetterRpcClient ? GetterBackupService(getter) : null;
  }

  bool get _hasUnsavedChanges =>
      _loaded &&
      (_url.text.trim() != _webdav.url.trim() ||
          _path.text.trim() != _webdav.path.trim() ||
          _filename.text.trim() != _webdav.filename.trim() ||
          _username.text.trim() != _webdav.username.trim() ||
          _password.text.isNotEmpty);

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    for (final c in <TextEditingController>[
      _url,
      _path,
      _filename,
      _username,
      _password,
    ]) {
      c.addListener(_onFormChanged);
    }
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

  AppLocalizations get _l10n => AppLocalizations.of(context);

  /// Host messages are English, so they are only shown in the English UI;
  /// other languages get the localized [fallback].
  String _message(Map<String, Object?> json, String fallback) {
    final m = json['message'];
    final english = Localizations.localeOf(context).languageCode == 'en';
    return english && m is String && m.isNotEmpty ? m : fallback;
  }

  Future<BackupBundle?> _export() async {
    final service = _service;
    if (service == null) {
      _setStatus(_l10n.backupNeedsService, error: true);
      return null;
    }
    try {
      var bundle = await service.exportBundle();
      if (!mounted) return null;
      final prefs = _collectAppPreferences();
      if (prefs.isNotEmpty) {
        bundle = bundle.withAppPreferences(prefs);
      }
      if (bundle.fileCount == 0) {
        _setStatus(_l10n.backupNothingToSave, error: true);
        return null;
      }
      // Import, the Android file picker and WebDAV all cap a backup at
      // kMaxBackupBytes, so refuse to produce one that cannot be restored.
      if (utf8.encode(bundle.encode()).length > kMaxBackupBytes) {
        if (!mounted) return null;
        _setStatus(
          _l10n.backupTooLarge(kMaxBackupBytes ~/ (1024 * 1024)),
          error: true,
        );
        return null;
      }
      return bundle;
    } catch (error) {
      _setStatus(
        _l10n.backupReadFailed(userFacingDetail(_l10n, '$error')),
        error: true,
      );
      return null;
    }
  }

  Future<void> _exportLocal() async {
    _start();
    final bundle = await _export();
    if (bundle == null) return;
    final text = bundle.encode();
    final result = await widget.host.exportBackupDocument(
      content: text,
      suggestedName: backupSuggestedName(),
    );
    final status = result['status'];
    if (status == 'success') {
      if (!mounted) return;
      _setStatus(
        _withWarnings(_l10n.backupSaved(bundle.fileCount), bundle.warnings),
      );
    } else if (status == 'cancelled') {
      _setStatus(_l10n.backupExportCancelled);
    } else if (status == 'unavailable') {
      if (!mounted) return;
      setState(() => _busy = false);
      await _showTextDialog(
        _l10n.backupTextTitle(bundle.fileCount),
        text,
        note: _withWarnings(_l10n.backupTextNote, bundle.warnings),
      );
    } else {
      _setStatus(_message(result, _l10n.backupExportFailed), error: true);
    }
  }

  String _withWarnings(String status, List<BackupWarning> warnings) {
    if (warnings.isEmpty) return status;
    return appendBackupWarnings(AppLocalizations.of(context), status, warnings);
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
            child: Text(AppLocalizations.of(context).close),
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
        title: Text(AppLocalizations.of(context).backupPasteTitle),
        content: SizedBox(
          width: 480,
          child: TextField(
            key: AppKeys.backupPasteField,
            controller: controller,
            maxLines: 12,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context).backupPasteHint,
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppLocalizations.of(context).backupCancel),
          ),
          FilledButton(
            key: AppKeys.backupPasteConfirm,
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppLocalizations.of(context).continueAction),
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
      _setStatus(_l10n.restoreCancelled);
      return;
    } else if (status == 'unavailable') {
      if (!mounted) return;
      setState(() => _busy = false);
      text = await _pasteDialog();
      if (text == null) return;
      _start();
    } else {
      _setStatus(_message(result, _l10n.restoreOpenFailed), error: true);
      return;
    }
    await _restoreText(text);
  }

  Map<String, Object?> _collectAppPreferences() {
    final prefs = <String, Object?>{};
    final scope = context.getInheritedWidgetOfExactType<AppSettingsScope>();
    final settings = scope?.notifier;
    if (settings != null) {
      prefs['theme_mode'] = settings.themeMode.name;
      prefs['use_dynamic_color'] = settings.useDynamicColor;
      prefs['locale'] = encodeLocalePreference(settings.localeOverride);
      if (settings.sidebarWidth case final width?) {
        prefs['sidebar_width'] = width;
      }
      if (settings.libraryListWidth case final width?) {
        prefs['library_list_width'] = width;
      }
    }
    final getter = widget.getter;
    if (getter is HttpTimeoutConfigurable) {
      prefs['http_timeout_seconds'] = getter.httpTimeoutSeconds;
    }
    return sanitizeBackupAppPreferences(prefs);
  }

  bool _applyAppPreferences(Map<String, Object?> prefs) {
    final safe = sanitizeBackupAppPreferences(prefs);
    if (safe.isEmpty) return false;
    var applied = false;
    final scope = context.getInheritedWidgetOfExactType<AppSettingsScope>();
    final settings = scope?.notifier;
    if (settings != null) {
      final mode = safe['theme_mode'];
      if (mode is String) {
        settings.setThemeMode(switch (mode) {
          'dark' => ThemeMode.dark,
          'light' => ThemeMode.light,
          _ => ThemeMode.system,
        });
        applied = true;
      }
      final dynamicColor = safe['use_dynamic_color'];
      if (dynamicColor is bool) {
        settings.setUseDynamicColor(dynamicColor);
        applied = true;
      }
      final sidebarWidth = safe['sidebar_width'];
      if (sidebarWidth is num) {
        settings.setSidebarWidth(
          sidebarWidth > 0 ? sidebarWidth.toDouble() : null,
        );
        applied = true;
      }
      final listWidth = safe['library_list_width'];
      if (listWidth is num) {
        settings.setLibraryListWidth(
          listWidth > 0 ? listWidth.toDouble() : null,
        );
        applied = true;
      }
      final locale = safe['locale'];
      if (locale is String) {
        settings.setLocaleOverride(parseLocalePreference(locale));
        applied = true;
      }
    }
    final getter = widget.getter;
    final timeout = safe['http_timeout_seconds'];
    if (getter is HttpTimeoutConfigurable && timeout is int && timeout >= 1) {
      getter.setHttpTimeoutSeconds(timeout);
      applied = true;
    }
    return applied;
  }

  Future<void> _showIdHelp() {
    final l10n = _l10n;
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(l10n.restoreNodeIdHelp),
        content: Text('${l10n.restoreNodeIdUse}\n${l10n.nodeIdWarning}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Future<({bool restoreId, bool restorePermissions, bool replace})?>
  _confirmRestore(BackupBundle bundle, String source) async {
    final inspection = inspectBackupBundle(bundle);
    var restoreId = false;
    var restorePermissions = false;
    var replaceMode = false;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          icon: const Icon(Icons.settings_backup_restore),
          title: Text(AppLocalizations.of(context).backupConfirmTitle),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppLocalizations.of(context).backupConfirmBody(
                      source,
                      bundle.fileCount,
                      bundle.createdAt == null
                          ? ''
                          : AppLocalizations.of(context).backupConfirmCreated(
                              formatBackupCreatedAt(context, bundle.createdAt!),
                            ),
                    ),
                  ),
                  if (bundle.localPreview?.nodeId case final id?) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: CheckboxListTile(
                            key: AppKeys.restoreNodeId,
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            value: restoreId,
                            onChanged: (value) =>
                                setDialogState(() => restoreId = value == true),
                            title: Text(_l10n.restoreNodeId),
                          ),
                        ),
                        IconButton(
                          key: AppKeys.restoreNodeIdHelp,
                          tooltip: _l10n.restoreNodeIdHelp,
                          icon: const Icon(Icons.help_outline),
                          onPressed: _showIdHelp,
                        ),
                      ],
                    ),
                    Text(id),
                  ],
                  if (bundle.appPreferences.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(AppLocalizations.of(context).backupConfirmPreferences),
                  ],
                  if (inspection.hasLocalRepoFiles) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context).backupConfirmLocalRecipes(
                        inspection.localRepoFiles.length,
                      ),
                    ),
                  ],
                  if (inspection.hasHooksOrScripts) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context).backupConfirmScriptsWarning,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inspection.hooksAndScripts.map((p) => '• $p').join('\n'),
                    ),
                  ],
                  if (inspection.hasPermissions) ...<Widget>[
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(
                        context,
                      ).backupConfirmPermissions(inspection.permissions.length),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      inspection.permissions
                          .map(
                            (p) =>
                                '• ${backupPermissionLabel(p, AppLocalizations.of(context))}',
                          )
                          .join('\n'),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: restorePermissions,
                      onChanged: (value) => setDialogState(
                        () => restorePermissions = value ?? false,
                      ),
                      title: Text(
                        AppLocalizations.of(
                          context,
                        ).backupConfirmRestorePermissions,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  if (bundle.files.isNotEmpty)
                    SwitchListTile(
                      key: AppKeys.backupReplaceSwitch,
                      contentPadding: EdgeInsets.zero,
                      value: replaceMode,
                      onChanged: (value) =>
                          setDialogState(() => replaceMode = value),
                      title: Text(
                        AppLocalizations.of(context).backupReplaceModeTitle,
                      ),
                      subtitle: Text(
                        AppLocalizations.of(context).backupReplaceModeBody,
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context).backupCancel),
            ),
            FilledButton(
              key: AppKeys.backupRestoreConfirm,
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppLocalizations.of(context).backupRestoreAction),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return null;
    if (replaceMode) {
      final confirmReplace = await showDialog<bool>(
        context: context,
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final scheme = Theme.of(context).colorScheme;
          return AlertDialog(
            icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
            title: Text(l10n.backupReplaceConfirmTitle),
            content: Text(l10n.backupReplaceConfirmBody),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.backupCancel),
              ),
              FilledButton(
                key: AppKeys.backupReplaceConfirm,
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.error,
                  foregroundColor: scheme.onError,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.backupReplaceConfirmAction),
              ),
            ],
          );
        },
      );
      if (confirmReplace != true) return null;
    }
    return (
      restoreId: restoreId,
      restorePermissions: restorePermissions,
      replace: replaceMode,
    );
  }

  Future<void> _restoreText(String text, {String? source}) async {
    final service = _service;
    if (service == null) {
      _setStatus(_l10n.restoreNeedsService, error: true);
      return;
    }
    final BackupBundle bundle;
    try {
      bundle = await service.previewBundle(text);
    } on BackupValidationException catch (error) {
      if (!mounted) return;
      _setStatus(backupValidationText(_l10n, error), error: true);
      return;
    } catch (error) {
      _setStatus(
        error is GetterRpcException ? error.message : '$error',
        error: true,
      );
      return;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final decision = await _confirmRestore(
      bundle,
      source ?? _l10n.restoreSourceFile,
    );
    if (!mounted) return;
    if (decision == null) {
      _setStatus(_l10n.restoreCancelled);
      return;
    }
    _start();
    final RestoreReport report;
    try {
      report = await service.restoreBundle(
        bundle,
        restoreId: decision.restoreId,
        restorePermissions: decision.restorePermissions,
        replace: decision.replace,
      );
    } catch (error) {
      _setStatus('$error', error: true);
      return;
    }
    if (!mounted) return;
    if (report.restored.isNotEmpty || report.removed.isNotEmpty) {
      // The tracked apps, repositories and permission grants on disk changed:
      // reload them from getter so Updates, Library and Sources show the
      // restored data right away instead of the stale in-memory snapshot.
      ShellScope.maybeRead(context)?.reloadSnapshot();
      final grants = AppServices.maybeOf(context)?.grants;
      if (grants != null && grants.hasRpc) {
        try {
          await grants.refresh();
        } catch (_) {
          // Best effort; the snapshot reload above already ran.
        }
        if (!mounted) return;
      }
    }
    if (report.ok) {
      final prefsRestored = _applyAppPreferences(bundle.appPreferences);
      final l10n = AppLocalizations.of(context);
      final base = backupRestoreStatus(l10n, report);
      _setStatus(
        prefsRestored
            ? '$base${l10n.backupSentenceSeparator}${l10n.backupPreferencesRestored}'
            : base,
      );
    } else {
      final details = report.failed.entries
          .map((e) => '${e.key}: ${e.value}')
          .join('; ');
      final l10n = AppLocalizations.of(context);
      final skippedPermissions = report.skipped.contains(kPermissionsPath);
      final status = <String>[
        _l10n.restorePartial(
          report.restored.length,
          report.failed.length,
          details,
        ),
        if (report.removed.isNotEmpty)
          l10n.backupRemovedCount(report.removed.length),
        if (skippedPermissions) l10n.backupPermissionsNotRestored,
      ].join('\n');
      _setStatus(
        appendBackupWarnings(
          l10n,
          status,
          report.warnings,
          permissionsAlreadyShown: skippedPermissions,
        ),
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
    if (!mounted) return false;
    if (!saved.available) {
      setState(() => _webdav = saved);
      _setStatus(_l10n.webdavUnavailable, error: true);
      return false;
    }
    if (!saved.ok) {
      _setStatus(
        saved.errorMessage == null
            ? _l10n.webdavSaveFailed
            : userFacingDetail(_l10n, saved.errorMessage!),
        error: true,
      );
      return false;
    }
    _password.clear();
    setState(() => _webdav = saved);
    return true;
  }

  Future<void> _saveWebDavPressed() async {
    _start();
    if (await _saveWebDav()) _setStatus(_l10n.webdavSaved);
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
    _setStatus(_l10n.webdavPasswordRemoved);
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
      _setStatus(_message(result, _l10n.webdavConnected));
    } else {
      _setStatus(_message(result, _l10n.webdavConnectFailed), error: true);
    }
  }

  Future<void> _uploadWebDav() async {
    _start();
    if (!await _saveWebDav()) return;
    final bundle = await _export();
    if (bundle == null) return;
    final result = await widget.host.webdavUpload(content: bundle.encode());
    if (result['ok'] == true) {
      _setStatus(
        _withWarnings(
          _message(result, _l10n.webdavUploaded(bundle.fileCount)),
          bundle.warnings,
        ),
      );
    } else {
      _setStatus(_message(result, _l10n.webdavUploadFailed), error: true);
    }
  }

  Future<void> _downloadWebDav([String? filename]) async {
    _start();
    if (!await _saveWebDav()) return;
    final result = await widget.host.webdavDownload(filename: filename);
    if (!mounted) return;
    if (result['ok'] != true || result['content'] is! String) {
      _setStatus(_message(result, _l10n.webdavDownloadFailed), error: true);
      return;
    }
    await _restoreText(
      result['content'] as String,
      source: _l10n.restoreSourceWebdav(filename ?? _webdav.filename),
    );
  }

  Future<void> _listWebDav() async {
    _start();
    if (!await _saveWebDav()) return;
    final result = await widget.host.webdavList();
    if (result['ok'] != true) {
      _setStatus(_message(result, _l10n.webdavListFailed), error: true);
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
          ? _l10n.webdavNoBackups
          : _l10n.webdavFoundBackups(_remoteFiles.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    final margin = narrowWindow(context) ? 4.0 : 16.0;
    return UnsavedChangesGuard(
      hasUnsavedChanges: _hasUnsavedChanges,
      onSave: _saveWebDav,
      child: Scaffold(
        key: AppKeys.dataBackupRoute,
        appBar: PageAppBar(title: Text(_l10n.backupTitle)),
        body: SafeSystemInsets(
          child: ReadableWidth(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
                if (_busy)
                  const LinearProgressIndicator(key: AppKeys.backupProgress),
                if (status != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: NoticeCard(
                      key: AppKeys.backupStatus,
                      tone: _statusError
                          ? StatusTone.error
                          : StatusTone.primary,
                      icon: _statusError
                          ? Icons.error_outline
                          : Icons.info_outline,
                      title: status,
                    ),
                  ),
                SectionHeader(
                  _l10n.backupLocalSection,
                  subtitle: _l10n.backupLocalBody,
                ),
                if (widget.getter is LocalGetterRpcClient)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Text(_l10n.backupNodeIdNote),
                  ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        key: AppKeys.backupExport,
                        onPressed: _busy ? null : _exportLocal,
                        icon: const Icon(Icons.upload_file_outlined),
                        label: Text(_l10n.backupExport),
                      ),
                      OutlinedButton.icon(
                        key: AppKeys.backupImport,
                        onPressed: _busy ? null : _importLocal,
                        icon: const Icon(Icons.settings_backup_restore),
                        label: Text(_l10n.backupRestoreFile),
                      ),
                    ],
                  ),
                ),
                SectionHeader(
                  _l10n.webdavSection,
                  subtitle: _loaded && !_webdav.available
                      ? _l10n.webdavUnavailable
                      : null,
                ),
                GroupedCard(
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          TextField(
                            key: AppKeys.webdavUrl,
                            controller: _url,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: _l10n.webdavUrl,
                              hintText:
                                  'https://dav.example.com/remote.php/dav',
                            ),
                          ),
                          const SizedBox(height: 16),
                          _FieldPair(
                            first: TextField(
                              key: AppKeys.webdavPath,
                              controller: _path,
                              decoration: InputDecoration(
                                labelText: _l10n.webdavPath,
                                hintText: 'UpgradeAll',
                              ),
                            ),
                            second: TextField(
                              key: AppKeys.webdavFilename,
                              controller: _filename,
                              decoration: InputDecoration(
                                labelText: _l10n.webdavFilename,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          _FieldPair(
                            first: TextField(
                              key: AppKeys.webdavUsername,
                              controller: _username,
                              decoration: InputDecoration(
                                labelText: _l10n.webdavUsername,
                              ),
                            ),
                            second: TextField(
                              key: AppKeys.webdavPassword,
                              controller: _password,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: _l10n.webdavPassword,
                                helperText: _webdav.hasPassword
                                    ? _l10n.webdavPasswordStored
                                    : _l10n.webdavPasswordNotStored,
                                helperMaxLines: 3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: <Widget>[
                              OutlinedButton(
                                key: AppKeys.webdavSave,
                                onPressed: _busy ? null : _saveWebDavPressed,
                                child: Text(_l10n.save),
                              ),
                              TextButton.icon(
                                key: AppKeys.webdavTest,
                                onPressed: _busy ? null : _testWebDav,
                                icon: const Icon(Icons.wifi_tethering),
                                label: Text(_l10n.deviceTestConnection),
                              ),
                              if (_webdav.hasPassword)
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : _clearWebDavPassword,
                                  child: Text(_l10n.webdavRemovePassword),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(margin, 16, margin, 0),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        key: AppKeys.webdavUpload,
                        onPressed: _busy ? null : _uploadWebDav,
                        icon: const Icon(Icons.cloud_upload_outlined),
                        label: Text(_l10n.webdavUpload),
                      ),
                      OutlinedButton.icon(
                        key: AppKeys.webdavRestore,
                        onPressed: _busy ? null : () => _downloadWebDav(),
                        icon: const Icon(Icons.cloud_download_outlined),
                        label: Text(_l10n.webdavRestore),
                      ),
                      TextButton.icon(
                        key: AppKeys.webdavList,
                        onPressed: _busy ? null : _listWebDav,
                        icon: const Icon(Icons.list),
                        label: Text(_l10n.webdavList),
                      ),
                    ],
                  ),
                ),
                if (_remoteFiles.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: GroupedCard(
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two related fields side by side when there is room, stacked otherwise.
class _FieldPair extends StatelessWidget {
  const _FieldPair({required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    // A Flex in both cases, so rotating never resets a focused field.
    final wide = !windowSizeClassOf(context).usesNavigationBar;
    return Flex(
      direction: wide ? Axis.horizontal : Axis.vertical,
      mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Flexible(flex: wide ? 1 : 0, child: first),
        const SizedBox.square(dimension: 16),
        Flexible(flex: wide ? 1 : 0, child: second),
      ],
    );
  }
}

/// Localized, human-readable label for a permission ID listed in a backup's
/// restore confirmation. Never shows the raw identifier.
String backupPermissionLabel(String permissionId, AppLocalizations l10n) {
  final label = permissionDisplayName(permissionId, l10n);
  if (label != permissionId) return label;
  if (permissionId.startsWith('script:')) {
    final parts = permissionId.split(':');
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return l10n.permissionUseSource(parts[1].split('/').last);
    }
  }
  return l10n.backupConfirmOtherPermission;
}
