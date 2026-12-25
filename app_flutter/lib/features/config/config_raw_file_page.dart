import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';
import 'config_widgets.dart';

/// Builder hook allowing Slice 2b to replace the plain-text field with
/// `re_editor` + `re_highlight` + `editor.*` diagnostics without rewriting
/// loading, `base_hash` conflict handling, or Save orchestration.
typedef RawFileEditorBodyBuilder =
    Widget Function(
      BuildContext context, {
      required TextEditingController controller,
      required bool readOnly,
      required List<ConfigDiagnostic> diagnostics,
    });

/// Plain-text viewer/editor backed by `file.read` and `file.write`.
class ConfigRawFilePage extends StatefulWidget {
  const ConfigRawFilePage({
    super.key,
    required this.client,
    required this.path,
    this.editorBuilder,
  });

  final GetterConfigRpcClient client;
  final String path;
  final RawFileEditorBodyBuilder? editorBuilder;

  @override
  State<ConfigRawFilePage> createState() => _ConfigRawFilePageState();
}

class _ConfigRawFilePageState extends State<ConfigRawFilePage> {
  final TextEditingController _controller = TextEditingController();
  FileReadResult? _file;
  String? _baseHash;
  bool _loading = true;
  bool _saving = false;
  bool _hasConflict = false;
  String? _error;
  List<ConfigDiagnostic> _diagnostics = const <ConfigDiagnostic>[];
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _hasConflict = false;
      _diagnostics = const <ConfigDiagnostic>[];
    });
    try {
      final result = await widget.client.fileRead(widget.path);
      if (!mounted) return;
      _controller.text = result.bytes;
      setState(() {
        _file = result;
        _baseHash = result.baseHash;
        _dirty = false;
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final hash = _baseHash;
    if (hash == null || _saving || (_file?.readonly ?? false)) return;
    setState(() {
      _saving = true;
      _hasConflict = false;
      _diagnostics = const <ConfigDiagnostic>[];
      _error = null;
    });
    try {
      final written = await widget.client.fileWrite(
        path: widget.path,
        bytes: _controller.text,
        baseHash: hash,
      );
      if (!mounted) return;
      _controller.text = written.bytes;
      setState(() {
        _baseHash = written.baseHash;
        _file = FileReadResult(
          path: written.path,
          kind: written.kind,
          mode: written.mode,
          bytes: written.bytes,
          baseHash: written.baseHash,
          exists: true,
          readonly: false,
          hidden: _file?.hidden ?? false,
        );
        _diagnostics = written.diagnostics;
        _dirty = false;
        _saving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).configSaved(widget.path)),
        ),
      );
    } on GetterRpcException catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (err.isConfigConflict) {
          _hasConflict = true;
        } else {
          _diagnostics = err.configDiagnostics;
          _error = err.message;
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$err';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readonly = _file?.readonly ?? false;

    return Scaffold(
      key: AppKeys.configRawFileRoute,
      appBar: AppBar(
        title: Text(widget.path, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.configReload,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          if (!readonly)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.icon(
                key: AppKeys.configRawSaveButton,
                onPressed: _loading || _saving || !_dirty ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.configSave),
              ),
            ),
        ],
      ),
      body: _loading
          ? const StateView.loading()
          : _file == null
          ? StateView(
              icon: Icons.error_outline,
              title: l10n.configLoadFailed(_error ?? ''),
              action: FilledButton.tonal(
                onPressed: _load,
                child: Text(l10n.configReload),
              ),
            )
          : ReadableWidth(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        ConfigModeBadge(mode: _file!.mode),
                        if (readonly)
                          StatusBadge(
                            label: l10n.configReadonly,
                            tone: StatusTone.neutral,
                            icon: Icons.lock_outline,
                          ),
                        StatusBadge(
                          label: _file!.kind,
                          tone: StatusTone.neutral,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.configRawEditorSlice2bNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (_hasConflict) ...<Widget>[
                      const SizedBox(height: 12),
                      ConfigConflictBanner(onReload: _load),
                    ],
                    if (_error != null && _diagnostics.isEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      StatusBadge(
                        label: _error!,
                        tone: StatusTone.error,
                        icon: Icons.error_outline,
                      ),
                    ],
                    const SizedBox(height: 12),
                    Expanded(
                      child: widget.editorBuilder != null
                          ? widget.editorBuilder!(
                              context,
                              controller: _controller,
                              readOnly: readonly,
                              diagnostics: _diagnostics,
                            )
                          : TextField(
                              key: AppKeys.configRawEditorField,
                              controller: _controller,
                              readOnly: readonly,
                              expands: true,
                              maxLines: null,
                              minLines: null,
                              textAlignVertical: TextAlignVertical.top,
                              onChanged: (_) {
                                if (!_dirty) setState(() => _dirty = true);
                              },
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontFamily: 'monospace',
                              ),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.all(12),
                              ),
                            ),
                    ),
                    if (_diagnostics.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 12),
                      Text(
                        l10n.configValidationErrors,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 120),
                        child: ListView(
                          shrinkWrap: true,
                          children: <Widget>[
                            for (final d in _diagnostics)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Text(
                                  'L${d.line}:${d.column} [${d.severity.wire}] ${d.messageI18n}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontFamily: 'monospace',
                                    color:
                                        d.severity ==
                                            ConfigDiagnosticSeverity.error
                                        ? scheme.error
                                        : scheme.tertiary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
