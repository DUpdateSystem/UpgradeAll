import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import 'config_code_editor.dart';
import 'config_widgets.dart';
import '../../shared/window_size.dart';

/// Builder hook allowing callers or tests to substitute a custom editor body
/// while keeping loading, `base_hash` conflict handling, and Save orchestration.
typedef RawFileEditorBodyBuilder =
    Widget Function(
      BuildContext context, {
      required TextEditingController controller,
      required bool readOnly,
      required List<ConfigDiagnostic> diagnostics,
    });

/// Config/hook/text-state viewer and code editor backed by `file.read`,
/// `file.write`, and `editor.*` RPCs.
class ConfigRawFilePage extends StatefulWidget {
  const ConfigRawFilePage({
    super.key,
    required this.client,
    required this.path,
    this.editorBuilder,
    this.diagnosticsDebounce = const Duration(milliseconds: 400),
  });

  final GetterConfigRpcClient client;
  final String path;
  final RawFileEditorBodyBuilder? editorBuilder;
  final Duration diagnosticsDebounce;

  @override
  State<ConfigRawFilePage> createState() => _ConfigRawFilePageState();
}

/// Code needs more room than prose, but still lines up with the title.
const double _editorWidth = 1200;

class _ConfigRawFilePageState extends State<ConfigRawFilePage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _diagnosticsTimer;
  int _diagnosticsRequestId = 0;

  FileReadResult? _file;
  String? _baseHash;
  bool _loading = true;
  bool _saving = false;
  bool _hasConflict = false;
  bool _editorRpcSupported = true;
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
    _diagnosticsTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    _diagnosticsTimer?.cancel();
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
      if (widget.editorBuilder == null) {
        unawaited(_runDiagnostics());
      }
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _error = '$err';
        _loading = false;
      });
    }
  }

  void _scheduleDiagnostics() {
    if (!_editorRpcSupported || widget.editorBuilder != null) return;
    _diagnosticsTimer?.cancel();
    _diagnosticsTimer = Timer(widget.diagnosticsDebounce, () {
      unawaited(_runDiagnostics());
    });
  }

  Future<void> _runDiagnostics() async {
    if (!_editorRpcSupported || _file == null) return;
    final reqId = ++_diagnosticsRequestId;
    final bytes = _controller.text;
    try {
      final result = await widget.client.editorDiagnostics(
        path: widget.path,
        bytes: bytes,
      );
      if (!mounted || reqId != _diagnosticsRequestId) return;
      setState(() {
        _diagnostics = result.diagnostics;
        _file = FileReadResult(
          path: _file!.path,
          kind: result.kind.isNotEmpty ? result.kind : _file!.kind,
          mode: result.mode,
          bytes: _file!.bytes,
          baseHash: _file!.baseHash,
          exists: _file!.exists,
          readonly: _file!.readonly,
          hidden: _file!.hidden,
        );
      });
    } on GetterRpcException catch (err) {
      if (!mounted || reqId != _diagnosticsRequestId) return;
      if (err.isMethodNotFound) {
        setState(() => _editorRpcSupported = false);
      }
    } catch (_) {
      // Non-fatal: Save still validates canonically via file.write.
    }
  }

  Future<List<EditorCompletionItem>> _requestComplete(
    int line,
    int column,
    String bytes,
  ) async {
    final res = await widget.client.editorComplete(
      path: widget.path,
      line: line,
      column: column,
      bytes: bytes,
    );
    return res.items;
  }

  Future<EditorHoverInfo?> _requestHover(int line, int column, String bytes) =>
      widget.client.editorHover(
        path: widget.path,
        line: line,
        column: column,
        bytes: bytes,
      );

  Future<void> _save() async {
    final hash = _baseHash;
    if (hash == null || _saving || (_file?.readonly ?? false)) return;
    _diagnosticsTimer?.cancel();
    final submittedBytes = _controller.text;
    setState(() {
      _saving = true;
      _hasConflict = false;
      _error = null;
    });
    try {
      final written = await widget.client.fileWrite(
        path: widget.path,
        bytes: submittedBytes,
        baseHash: hash,
      );
      if (!mounted) return;
      final formattedChanged = written.bytes != submittedBytes;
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
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              formattedChanged
                  ? l10n.configSavedFormatted(
                      configFileTitle(
                        l10n,
                        path: written.path,
                        kind: written.kind,
                      ),
                    )
                  : l10n.configSaved(
                      configFileTitle(
                        l10n,
                        path: written.path,
                        kind: written.kind,
                      ),
                    ),
            ),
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

  void _onUserEdited() {
    if (!_dirty) {
      setState(() => _dirty = true);
    }
    _scheduleDiagnostics();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final readonly = _file?.readonly ?? false;
    final usingCustomBuilder = widget.editorBuilder != null;

    return Scaffold(
      key: AppKeys.configRawFileRoute,
      appBar: PageAppBar(
        maxContentWidth: _editorWidth,
        title: Text(
          configFileTitle(l10n, path: widget.path, kind: _file?.kind ?? ''),
          overflow: TextOverflow.ellipsis,
        ),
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
      body: SafeSystemInsets(
        child: _loading
            ? const StateView.loading()
            : _file == null
            ? StateView(
                icon: Icons.error_outline,
                title: l10n.configLoadFailed(
                  userFacingDetail(l10n, _error ?? ''),
                ),
                action: FilledButton.tonal(
                  onPressed: _load,
                  child: Text(l10n.configReload),
                ),
              )
            : ReadableWidth(
                maxWidth: _editorWidth,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (configFileDescription(
                            l10n,
                            path: widget.path,
                            kind: _file!.kind,
                          )
                          case final description?)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            description,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      if (readonly)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: StatusBadge(
                              label: l10n.configReadonly,
                              icon: Icons.lock_outline,
                            ),
                          ),
                        ),
                      if (_hasConflict) ...<Widget>[
                        const SizedBox(height: 10),
                        ConfigConflictBanner(onReload: _load),
                      ],
                      if (_error != null && _diagnostics.isEmpty) ...<Widget>[
                        const SizedBox(height: 10),
                        ConfigErrorNotice(error: _error!),
                      ],
                      const SizedBox(height: 10),
                      Expanded(
                        child: usingCustomBuilder
                            ? widget.editorBuilder!(
                                context,
                                controller: _controller,
                                readOnly: readonly,
                                diagnostics: _diagnostics,
                              )
                            : ConfigCodeEditor(
                                controller: _controller,
                                path: widget.path,
                                kind: _file!.kind,
                                readOnly: readonly,
                                diagnostics: _diagnostics,
                                onUserEdited: _onUserEdited,
                                onRequestDiagnostics: _editorRpcSupported
                                    ? () => unawaited(_runDiagnostics())
                                    : null,
                                onRequestComplete: _editorRpcSupported
                                    ? _requestComplete
                                    : null,
                                onRequestHover: _editorRpcSupported
                                    ? _requestHover
                                    : null,
                              ),
                      ),
                      if (usingCustomBuilder &&
                          _diagnostics.isNotEmpty) ...<Widget>[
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
                                    '${l10n.diagPosition(d.line, d.column)} · ${diagnosticSeverityLabel(l10n, d.severity.wire)}: ${configMessageLabel(l10n, d.messageI18n)}',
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
      ),
    );
  }
}
