import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_rpc.dart';
import '../../data/server_tls_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/unsaved_changes_guard.dart';
import '../../shared/window_size.dart';

/// Settings → Server, network & TLS.
///
/// Progressive-disclosure UI for getter's TLS certificate trust policy
/// (`TLS_CERT_PRIORITY`), custom CA certificate paths (`TLS_EXTRA_CA_CERTS`),
/// and local RPC server expose / IP allowlist settings (`rpc.server.*`).
class NetworkTlsSettingsPage extends StatefulWidget {
  const NetworkTlsSettingsPage({super.key, required this.rpc});

  final GetterRpcClient rpc;

  @override
  State<NetworkTlsSettingsPage> createState() => _NetworkTlsSettingsPageState();
}

class _NetworkTlsSettingsPageState extends State<NetworkTlsSettingsPage> {
  late final ServerTlsRpcClient _client;

  bool _loading = true;
  bool _savingTls = false;
  bool _savingServer = false;
  String? _statusMessage;
  bool _statusIsError = false;

  // TLS state
  TlsCertPriority _tlsPriority = TlsCertPriority.system;
  List<String> _extraCaCerts = <String>[];

  // Local RPC server state
  RpcServerConfigState _server = RpcServerConfigState.unavailable;
  bool _expose = false;
  bool _allowlistEnabled = false;
  List<String> _allowIps = <String>[];
  bool _showAdvancedServer = false;
  bool _clearToken = false;
  final TextEditingController _bindController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  bool get _hasUnsavedServerChanges =>
      !_loading &&
      _server.available &&
      (_expose != _server.expose ||
          _allowlistEnabled != _server.allowlistEnabled ||
          _bindController.text.trim() != _server.bind.trim() ||
          _tokenController.text.isNotEmpty ||
          _clearToken);

  void _onServerTextChanged() {
    if (mounted) setState(() {});
  }

  Future<bool> _saveServerForGuard() async {
    await _saveServer();
    return !_statusIsError;
  }

  @override
  void initState() {
    super.initState();
    _bindController.addListener(_onServerTextChanged);
    _tokenController.addListener(_onServerTextChanged);
    _client = ServerTlsRpcClient(widget.rpc);
    _load();
  }

  @override
  void dispose() {
    _bindController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        _client.loadTlsPolicy(),
        _client.loadServerConfig(),
      ]);
      if (!mounted) return;
      final tls = results[0] as TlsPolicySettings;
      final server = results[1] as RpcServerConfigState;
      setState(() {
        _tlsPriority = tls.priority;
        _extraCaCerts = List<String>.of(tls.extraCaCerts);
        _server = server;
        _expose = server.expose;
        _allowlistEnabled = server.allowlistEnabled;
        _allowIps = List<String>.of(server.allowIps);
        _bindController.text = server.bind;
        _tokenController.clear();
        _clearToken = false;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _loading = false;
        _statusMessage = userFacingDetail(l10n, '$error');
        _statusIsError = true;
      });
    }
  }

  void _setStatus(String message, {bool error = false}) {
    if (!mounted) return;
    setState(() {
      _statusMessage = message;
      _statusIsError = error;
    });
  }

  Future<void> _addExtraCaDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    String? errorText;
    final added = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.tlsExtraCaAddTitle),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.tlsExtraCaPathLabel,
                hintText: l10n.tlsExtraCaPathHint,
                errorText: errorText,
              ),
              onSubmitted: (_) {
                final value = controller.text.trim();
                if (value.isEmpty || value.contains('\n')) {
                  setDialogState(() => errorText = l10n.tlsExtraCaPathInvalid);
                  return;
                }
                Navigator.pop(context, value);
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.backupCancel),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty || value.contains('\n')) {
                  setDialogState(() => errorText = l10n.tlsExtraCaPathInvalid);
                  return;
                }
                Navigator.pop(context, value);
              },
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );
    if (added == null || !mounted) return;
    if (!_extraCaCerts.contains(added)) {
      setState(() => _extraCaCerts = <String>[..._extraCaCerts, added]);
    }
  }

  Future<void> _saveTls() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _savingTls = true;
      _statusMessage = null;
    });
    try {
      await _client.saveTlsPolicy(
        priority: _tlsPriority,
        extraCaCerts: _extraCaCerts,
      );
      if (!mounted) return;
      setState(() => _savingTls = false);
      _setStatus(l10n.tlsSaved);
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingTls = false);
      _setStatus(userFacingDetail(l10n, '$error'), error: true);
    }
  }

  Future<void> _addAllowIpDialog() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    String? errorText;
    final added = await showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.serverAllowlistAddTitle),
          content: SizedBox(
            width: 420,
            child: TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.serverAllowlistInputLabel,
                hintText: l10n.serverAllowlistInputHint,
                errorText: errorText,
              ),
              onSubmitted: (_) {
                final value = controller.text.trim();
                if (!isValidIpOrCidr(value)) {
                  setDialogState(() => errorText = l10n.serverAllowlistInvalid);
                  return;
                }
                Navigator.pop(context, value);
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.backupCancel),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (!isValidIpOrCidr(value)) {
                  setDialogState(() => errorText = l10n.serverAllowlistInvalid);
                  return;
                }
                Navigator.pop(context, value);
              },
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );
    if (added == null || !mounted) return;
    if (!_allowIps.contains(added)) {
      setState(() => _allowIps = <String>[..._allowIps, added]);
    }
  }

  Future<void> _saveServer() async {
    final l10n = AppLocalizations.of(context);
    final bind = _bindController.text.trim();
    if (!isValidBindAddress(bind)) {
      _setStatus(l10n.serverBindInvalid, error: true);
      return;
    }
    for (final ip in _allowIps) {
      if (!isValidIpOrCidr(ip)) {
        _setStatus(l10n.serverAllowlistInvalid, error: true);
        return;
      }
    }
    setState(() {
      _savingServer = true;
      _statusMessage = null;
    });
    try {
      final tokenInput = _tokenController.text;
      final String? tokenParam = _clearToken
          ? ''
          : (tokenInput.isNotEmpty ? tokenInput : null);
      final updated = await _client.saveServerConfig(
        expose: _expose,
        bind: bind,
        allowlistEnabled: _allowlistEnabled,
        allowIps: _allowIps,
        token: tokenParam,
      );
      if (!mounted) return;
      setState(() {
        _server = updated;
        _expose = updated.expose;
        _allowlistEnabled = updated.allowlistEnabled;
        _allowIps = List<String>.of(updated.allowIps);
        _bindController.text = updated.bind;
        _tokenController.clear();
        _clearToken = false;
        _savingServer = false;
      });
      _setStatus(
        updated.running ? l10n.serverSavedRestartNote : l10n.serverSaved,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingServer = false);
      _setStatus(userFacingDetail(l10n, '$error'), error: true);
    }
  }

  Future<void> _toggleServerRunning() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _savingServer = true;
      _statusMessage = null;
    });
    try {
      final updated = _server.running
          ? await _client.stopServer()
          : await _client.startServer();
      if (!mounted) return;
      setState(() {
        _server = updated;
        _savingServer = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _savingServer = false);
      _setStatus(userFacingDetail(l10n, '$error'), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return UnsavedChangesGuard(
      hasUnsavedChanges: _hasUnsavedServerChanges,
      onSave: _saveServerForGuard,
      child: Scaffold(
      key: AppKeys.networkTlsRoute,
      appBar: PageAppBar(title: Text(l10n.networkTlsTitle)),
      body: SafeSystemInsets(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ReadableWidth(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 32),
                  children: <Widget>[
                    if (_statusMessage != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Material(
                          color: _statusIsError
                              ? scheme.errorContainer
                              : scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              _statusMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: _statusIsError
                                    ? scheme.onErrorContainer
                                    : scheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                    SectionHeader(l10n.tlsSectionTitle),
                    GroupedCard(
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.tlsPriorityTitle,
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.tlsPriorityBody,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<TlsCertPriority>(
                                  key: AppKeys.tlsPrioritySegment,
                                  segments: <ButtonSegment<TlsCertPriority>>[
                                    ButtonSegment<TlsCertPriority>(
                                      value: TlsCertPriority.system,
                                      label: Text(l10n.tlsPrioritySystem),
                                    ),
                                    ButtonSegment<TlsCertPriority>(
                                      value: TlsCertPriority.builtin,
                                      label: Text(l10n.tlsPriorityBuiltin),
                                    ),
                                  ],
                                  selected: <TlsCertPriority>{_tlsPriority},
                                  onSelectionChanged: (selected) => setState(
                                    () => _tlsPriority = selected.first,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          l10n.tlsExtraCaTitle,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          l10n.tlsExtraCaBody,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: scheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton.icon(
                                    key: AppKeys.tlsAddCaButton,
                                    onPressed: _savingTls
                                        ? null
                                        : _addExtraCaDialog,
                                    icon: const Icon(Icons.add, size: 18),
                                    label: Text(l10n.tlsExtraCaAdd),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (_extraCaCerts.isEmpty)
                                Text(
                                  l10n.tlsExtraCaEmpty,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                )
                              else
                                Column(
                                  children: <Widget>[
                                    for (final path in _extraCaCerts)
                                      ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: const Icon(
                                          Icons.verified_user_outlined,
                                          size: 20,
                                        ),
                                        title: Text(
                                          path,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 20,
                                          ),
                                          onPressed: _savingTls
                                              ? null
                                              : () => setState(
                                                  () => _extraCaCerts = _extraCaCerts
                                                      .where((p) => p != path)
                                                      .toList(),
                                                ),
                                        ),
                                      ),
                                  ],
                                ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: FilledButton(
                                  onPressed: _savingTls ? null : _saveTls,
                                  child: Text(l10n.tlsSaveAction),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SectionHeader(l10n.serverSectionTitle),
                    if (!_server.available)
                      GroupedCard(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              l10n.serverUnavailableNote,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      GroupedCard(
                        children: <Widget>[
                          ListTile(
                            leading: Icon(
                              _server.running
                                  ? Icons.cloud_done_outlined
                                  : Icons.cloud_off_outlined,
                              color: _server.running
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            title: Text(
                              _server.running
                                  ? l10n.serverStatusRunning(
                                      _server.localAddr ??
                                          _server.effectiveBind,
                                    )
                                  : l10n.serverStatusStopped,
                            ),
                            trailing: OutlinedButton(
                              onPressed: _savingServer
                                  ? null
                                  : _toggleServerRunning,
                              child: Text(
                                _server.running
                                    ? l10n.serverStopAction
                                    : l10n.serverStartAction,
                              ),
                            ),
                          ),
                          SwitchListTile(
                            key: AppKeys.serverExposeSwitch,
                            title: Text(l10n.serverExposeTitle),
                            subtitle: Text(l10n.serverExposeBody),
                            value: _expose,
                            onChanged: _savingServer
                                ? null
                                : (value) => setState(() => _expose = value),
                          ),
                          SwitchListTile(
                            key: AppKeys.serverAllowlistSwitch,
                            title: Text(l10n.serverAllowlistTitle),
                            subtitle: Text(l10n.serverAllowlistBody),
                            value: _allowlistEnabled,
                            onChanged: _savingServer
                                ? null
                                : (value) => setState(
                                    () => _allowlistEnabled = value,
                                  ),
                          ),
                          if (_allowlistEnabled)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  if (_allowIps.isEmpty)
                                    Text(
                                      l10n.serverAllowlistEmpty,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    )
                                  else
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: <Widget>[
                                        for (final ip in _allowIps)
                                          InputChip(
                                            label: Text(ip),
                                            onDeleted: _savingServer
                                                ? null
                                                : () => setState(
                                                    () => _allowIps = _allowIps
                                                        .where((e) => e != ip)
                                                        .toList(),
                                                  ),
                                          ),
                                      ],
                                    ),
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    key: AppKeys.serverAddIpButton,
                                    onPressed: _savingServer
                                        ? null
                                        : _addAllowIpDialog,
                                    icon: const Icon(Icons.add, size: 18),
                                    label: Text(l10n.serverAllowlistAdd),
                                  ),
                                ],
                              ),
                            ),
                          ListTile(
                            title: Text(l10n.serverAdvancedToggle),
                            trailing: Icon(
                              _showAdvancedServer
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                            ),
                            onTap: () => setState(
                              () => _showAdvancedServer = !_showAdvancedServer,
                            ),
                          ),
                          if (_showAdvancedServer)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  TextField(
                                    controller: _bindController,
                                    decoration: InputDecoration(
                                      labelText: l10n.serverBindLabel,
                                      hintText: l10n.serverBindHint,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  TextField(
                                    controller: _tokenController,
                                    obscureText: true,
                                    decoration: InputDecoration(
                                      labelText: l10n.serverTokenLabel,
                                      hintText: l10n.serverTokenHint,
                                    ),
                                    onChanged: (v) {
                                      if (v.isNotEmpty && _clearToken) {
                                        setState(() => _clearToken = false);
                                      }
                                    },
                                  ),
                                  if (_server.tokenSet && !_clearToken) ...<Widget>[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            l10n.serverTokenConfigured,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: _savingServer
                                              ? null
                                              : () => setState(
                                                  () => _clearToken = true,
                                                ),
                                          child: Text(l10n.serverTokenClear),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FilledButton(
                                key: AppKeys.serverSaveButton,
                                onPressed: _savingServer ? null : _saveServer,
                                child: Text(l10n.serverSaveAction),
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
      ),
    ),
    );
  }
}
