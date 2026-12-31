import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../data/remote_hosts_rpc.dart';
import '../../l10n/gen/app_localizations.dart';

/// Manage SSH remote hosts and run getter operations on them.
class RemoteHostsPage extends StatefulWidget {
  const RemoteHostsPage({super.key, required this.client});

  final RemoteHostsRpcClient client;

  @override
  State<RemoteHostsPage> createState() => _RemoteHostsPageState();
}

class _RemoteHostsPageState extends State<RemoteHostsPage> {
  List<RemoteHostModel> _hosts = const <RemoteHostModel>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final hosts = await widget.client.listHosts();
      if (!mounted) return;
      setState(() {
        _hosts = hosts;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _describe(error);
        _loading = false;
      });
    }
  }

  Future<void> _edit([RemoteHostModel? host]) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _RemoteHostDialog(client: widget.client, host: host),
    );
    if (saved == true) await _reload();
  }

  Future<void> _delete(RemoteHostModel host) async {
    await widget.client.deleteHost(host.id);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.remoteHostsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('remote_host_add'),
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: Text(l10n.remoteHostAdd),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _hosts.isEmpty
          ? Center(child: Text(l10n.remoteHostsEmpty))
          : ListView.builder(
              itemCount: _hosts.length,
              itemBuilder: (context, index) {
                final host = _hosts[index];
                final target = <String>[
                  if (host.user != null) '${host.user}@',
                  host.host,
                  if (host.port != null) ':${host.port}',
                ].join();
                return ListTile(
                  key: Key('remote_host_${host.id}'),
                  leading: const Icon(Icons.dns_outlined),
                  title: Text(host.label.isEmpty ? host.host : host.label),
                  subtitle: Text(
                    host.shellCommand != null
                        ? host.shellCommand!.join(' ')
                        : target,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RemoteHostDetailPage(
                        client: widget.client,
                        host: host,
                      ),
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      IconButton(
                        tooltip: l10n.remoteHostEdit,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _edit(host),
                      ),
                      IconButton(
                        tooltip: l10n.remoteHostDelete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(host),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

String _describe(Object error) {
  if (error is GetterRpcException) return error.message;
  return error.toString();
}

class _RemoteHostDialog extends StatefulWidget {
  const _RemoteHostDialog({required this.client, this.host});

  final RemoteHostsRpcClient client;
  final RemoteHostModel? host;

  @override
  State<_RemoteHostDialog> createState() => _RemoteHostDialogState();
}

class _RemoteHostDialogState extends State<_RemoteHostDialog> {
  late final TextEditingController _label;
  late final TextEditingController _host;
  late final TextEditingController _port;
  late final TextEditingController _user;
  late final TextEditingController _cache;
  late final TextEditingController _data;
  late final TextEditingController _shell;
  String? _credentialId;
  List<CredentialEntryModel> _credentials = const <CredentialEntryModel>[];
  String? _error;

  @override
  void initState() {
    super.initState();
    final h = widget.host;
    _label = TextEditingController(text: h?.label ?? '');
    _host = TextEditingController(text: h?.host ?? '');
    _port = TextEditingController(text: h?.port?.toString() ?? '');
    _user = TextEditingController(text: h?.user ?? '');
    _cache = TextEditingController(text: h?.remoteCacheDir ?? '');
    _data = TextEditingController(text: h?.remoteDataDir ?? '');
    _shell = TextEditingController(text: h?.shellCommand?.join(' ') ?? '');
    _credentialId = h?.credentialId;
    widget.client.listSshCredentials().then((value) {
      if (mounted) setState(() => _credentials = value);
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _label,
      _host,
      _port,
      _user,
      _cache,
      _data,
      _shell,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final shellText = _shell.text.trim();
    final shell = shellText.isEmpty
        ? null
        : shellText.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    try {
      await widget.client.saveHost(
        RemoteHostModel(
          id: widget.host?.id ?? '',
          label: _label.text.trim(),
          host: _host.text.trim(),
          port: int.tryParse(_port.text.trim()),
          user: _user.text.trim(),
          credentialId: _credentialId,
          remoteCacheDir: _cache.text.trim(),
          remoteDataDir: _data.text.trim(),
          shellCommand: shell,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) setState(() => _error = _describe(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        widget.host == null ? l10n.remoteHostAdd : l10n.remoteHostEdit,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              key: const Key('remote_host_label_field'),
              controller: _label,
              decoration: InputDecoration(labelText: l10n.remoteHostLabel),
            ),
            TextField(
              key: const Key('remote_host_host_field'),
              controller: _host,
              decoration: InputDecoration(labelText: l10n.remoteHostAddress),
            ),
            TextField(
              controller: _port,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.remoteHostPort),
            ),
            TextField(
              controller: _user,
              decoration: InputDecoration(labelText: l10n.remoteHostUser),
            ),
            DropdownButtonFormField<String?>(
              key: const Key('remote_host_credential_field'),
              initialValue: _credentials.any((c) => c.id == _credentialId)
                  ? _credentialId
                  : null,
              decoration: InputDecoration(
                labelText: l10n.remoteHostCredential,
              ),
              items: <DropdownMenuItem<String?>>[
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text(l10n.remoteHostCredentialDefault),
                ),
                for (final c in _credentials)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.label)),
              ],
              onChanged: (value) => setState(() => _credentialId = value),
            ),
            TextField(
              controller: _shell,
              decoration: InputDecoration(
                labelText: l10n.remoteShellCommand,
                helperText: l10n.remoteShellCommandHint,
                helperMaxLines: 3,
              ),
            ),
            TextField(
              controller: _cache,
              decoration: InputDecoration(
                labelText: l10n.remoteHostCacheDir,
                helperText: l10n.remoteHostCacheDirHint,
                helperMaxLines: 3,
              ),
            ),
            TextField(
              controller: _data,
              decoration: InputDecoration(labelText: l10n.remoteHostDataDir),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.remoteCancel),
        ),
        FilledButton(
          key: const Key('remote_host_save'),
          onPressed: _save,
          child: Text(l10n.remoteSave),
        ),
      ],
    );
  }
}

/// Runs getter operations on one remote host and shows the JSON result.
class RemoteHostDetailPage extends StatefulWidget {
  const RemoteHostDetailPage({
    super.key,
    required this.client,
    required this.host,
  });

  final RemoteHostsRpcClient client;
  final RemoteHostModel host;

  @override
  State<RemoteHostDetailPage> createState() => _RemoteHostDetailPageState();
}

class _RemoteHostDetailPageState extends State<RemoteHostDetailPage> {
  RemoteOperation _operation = RemoteOperation.check;
  final TextEditingController _package = TextEditingController();
  final TextEditingController _custom = TextEditingController();
  bool _ephemeral = false;
  bool _running = false;
  String? _result;
  String? _summary;

  @override
  void dispose() {
    _package.dispose();
    _custom.dispose();
    super.dispose();
  }

  String _operationLabel(AppLocalizations l10n, RemoteOperation op) =>
      switch (op) {
        RemoteOperation.check => l10n.remoteOpCheck,
        RemoteOperation.deps => l10n.remoteOpDeps,
        RemoteOperation.depclean => l10n.remoteOpDepclean,
        RemoteOperation.download => l10n.remoteOpDownload,
        RemoteOperation.install => l10n.remoteOpInstall,
      };

  Future<void> _run() async {
    final custom = _custom.text.trim();
    final args = custom.isNotEmpty
        ? custom.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList()
        : _operation.args(_package.text);
    setState(() {
      _running = true;
      _result = null;
      _summary = null;
    });
    try {
      final result = await widget.client.run(
        widget.host.id,
        args,
        ephemeral: _ephemeral,
      );
      if (!mounted) return;
      setState(() {
        _summary =
            '${result.os}/${result.arch} · ${result.stagedPath}'
            '${result.exitCode == null ? '' : ' · ${result.exitCode}'}';
        _result = const JsonEncoder.withIndent('  ').convert(result.output);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _result = _describe(error));
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.host.label.isEmpty ? widget.host.host : widget.host.label,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          DropdownButtonFormField<RemoteOperation>(
            key: const Key('remote_operation_field'),
            initialValue: _operation,
            decoration: InputDecoration(labelText: l10n.remoteOperation),
            items: <DropdownMenuItem<RemoteOperation>>[
              for (final op in RemoteOperation.values)
                DropdownMenuItem<RemoteOperation>(
                  value: op,
                  child: Text(_operationLabel(l10n, op)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _operation = value);
            },
          ),
          if (_operation.needsPackage)
            TextField(
              key: const Key('remote_package_field'),
              controller: _package,
              decoration: InputDecoration(labelText: l10n.remotePackageId),
            ),
          TextField(
            key: const Key('remote_custom_args_field'),
            controller: _custom,
            decoration: InputDecoration(
              labelText: l10n.remoteCustomArgs,
              helperText: l10n.remoteCustomArgsHint,
            ),
          ),
          SwitchListTile(
            value: _ephemeral,
            title: Text(l10n.remoteEphemeral),
            onChanged: (value) => setState(() => _ephemeral = value),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              key: const Key('remote_run_button'),
              onPressed: _running ? null : _run,
              icon: _running
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: Text(l10n.remoteRun),
            ),
          ),
          if (_summary != null) ...<Widget>[
            const SizedBox(height: 16),
            Text(_summary!),
          ],
          if (_result != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(l10n.remoteResult, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            SelectableText(
              _result!,
              key: const Key('remote_result_text'),
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ],
      ),
    );
  }
}
