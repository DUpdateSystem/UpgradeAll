import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';
import 'config_raw_file_page.dart';
import 'config_widgets.dart';
import '../../shared/window_size.dart';

/// Hook manager adhering to **U1**:
/// - Hooks are always editor-oriented (never a simple form).
/// - Lists only exposed phases returned by `hooks.list`.
/// - File switch toggles leading dot prefix via `hooks.set_enabled`.
/// - Function switch toggles `-- getter-hook: disabled` via `hooks.set_enabled`.
class HooksPage extends StatefulWidget {
  const HooksPage({super.key, required this.client});

  final GetterConfigRpcClient client;

  @override
  State<HooksPage> createState() => _HooksPageState();
}

class _HooksPageState extends State<HooksPage> {
  HooksListResult? _data;
  bool _loading = true;
  bool _hasConflict = false;
  String? _busyFile;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _hasConflict = false;
    });
    try {
      final result = await widget.client.hooksList();
      if (!mounted) return;
      setState(() {
        _data = result;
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

  Future<void> _toggleFile(HookFileSummary file, bool enabled) async {
    if (_busyFile != null) return;
    setState(() {
      _busyFile = file.file;
      _hasConflict = false;
      _error = null;
    });
    try {
      await widget.client.hooksSetEnabled(
        file: file.file,
        function: null,
        enabled: enabled,
        baseHash: file.baseHash,
      );
      await _load();
    } on GetterRpcException catch (err) {
      if (!mounted) return;
      setState(() {
        _hasConflict = err.isConfigConflict;
        _error = err.isConfigConflict ? null : err.message;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _busyFile = null);
    }
  }

  Future<void> _toggleFunction(
    HookFileSummary file,
    HookFunctionEntry fn,
    bool enabled,
  ) async {
    if (_busyFile != null) return;
    setState(() {
      _busyFile = file.file;
      _hasConflict = false;
      _error = null;
    });
    try {
      await widget.client.hooksSetEnabled(
        file: file.file,
        function: fn.name,
        enabled: enabled,
        baseHash: file.baseHash,
      );
      await _load();
    } on GetterRpcException catch (err) {
      if (!mounted) return;
      setState(() {
        _hasConflict = err.isConfigConflict;
        _error = err.isConfigConflict ? null : err.message;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _error = '$err');
    } finally {
      if (mounted) setState(() => _busyFile = null);
    }
  }

  void _openEditor(String path) {
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                ConfigRawFilePage(client: widget.client, path: path),
          ),
        )
        .then((_) => _load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = _data;

    return Scaffold(
      key: AppKeys.hooksRoute,
      appBar: AppBar(
        title: Text(l10n.configHooksTitle),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.configReload,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeSystemInsets(
        child: _loading
            ? const StateView.loading()
            : data == null
            ? StateView(
                icon: Icons.error_outline,
                title: l10n.configLoadFailed(_error ?? ''),
                action: FilledButton.tonal(
                  onPressed: _load,
                  child: Text(l10n.configReload),
                ),
              )
            : ReadableWidth(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: <Widget>[
                    Text(
                      l10n.configHooksBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (_hasConflict) ...<Widget>[
                      const SizedBox(height: 12),
                      ConfigConflictBanner(onReload: _load),
                    ],
                    if (_error != null) ...<Widget>[
                      const SizedBox(height: 12),
                      StatusBadge(label: _error!, tone: StatusTone.error),
                    ],
                    if (data.exposedPhases.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 16),
                      Text(
                        l10n.configHooksExposedPhases,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final phase in data.exposedPhases)
                            StatusBadge(label: phase, tone: StatusTone.neutral),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (data.files.isEmpty)
                      StateView(
                        icon: Icons.webhook_outlined,
                        title: l10n.configHooksEmpty,
                      )
                    else
                      for (final file in data.files) ...<Widget>[
                        Card(
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              SwitchListTile(
                                key: AppKeys.hookFileSwitch(file.file),
                                secondary: Icon(
                                  file.hidden
                                      ? Icons.visibility_off_outlined
                                      : Icons.code_outlined,
                                ),
                                title: Text(
                                  file.file,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontFamily: 'monospace',
                                  ),
                                ),
                                subtitle: Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: <Widget>[
                                    ConfigModeBadge(mode: ConfigMode.advanced),
                                    if (file.hidden)
                                      StatusBadge(
                                        label: l10n.configHooksFileHidden,
                                        tone: StatusTone.neutral,
                                      ),
                                    if (!file.valid)
                                      StatusBadge(
                                        label:
                                            '${file.diagnostics.length} errors',
                                        tone: StatusTone.error,
                                      ),
                                  ],
                                ),
                                value: file.enabled,
                                onChanged: _busyFile == null
                                    ? (val) => _toggleFile(file, val)
                                    : null,
                              ),
                              if (file.functions.isNotEmpty) ...<Widget>[
                                const Divider(height: 1),
                                for (final fn in file.functions)
                                  SwitchListTile(
                                    key: AppKeys.hookFunctionSwitch(
                                      file.file,
                                      fn.name,
                                    ),
                                    dense: true,
                                    contentPadding: const EdgeInsets.only(
                                      left: 56,
                                      right: 16,
                                    ),
                                    title: Text(
                                      fn.name,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(fontFamily: 'monospace'),
                                    ),
                                    subtitle: Wrap(
                                      spacing: 6,
                                      children: <Widget>[
                                        Text(
                                          '${fn.phase} · ${l10n.configLine(fn.line)}',
                                        ),
                                        if (fn.mayAbort)
                                          StatusBadge(
                                            label: l10n.configHooksMayAbort,
                                            tone: StatusTone.tertiary,
                                          ),
                                      ],
                                    ),
                                    value: fn.functionEnabled,
                                    onChanged: _busyFile == null
                                        ? (val) =>
                                              _toggleFunction(file, fn, val)
                                        : null,
                                  ),
                              ],
                              const Divider(height: 1),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  child: TextButton.icon(
                                    key: AppKeys.hookOpenEditor(file.file),
                                    onPressed: () => _openEditor(file.path),
                                    icon: const Icon(Icons.edit_outlined),
                                    label: Text(l10n.configOpenRawFile),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                  ],
                ),
              ),
      ),
    );
  }
}
