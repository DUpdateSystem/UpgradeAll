import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../data/perforce_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/unsaved_changes_guard.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../perforce/perforce_add_package_page.dart';
import 'credentials_page.dart';

const List<String> _selfHostableProviders = <String>[
  'gitlab',
  'gitea',
  'forgejo',
  'savannah',
  'azure_devops',
  'perforce',
];

String _providerDisplayName(String providerId, bool isZh) => switch (providerId) {
  'gitlab' => 'GitLab',
  'gitea' => 'Gitea',
  'forgejo' => 'Forgejo',
  'savannah' => isZh ? 'GNU Savannah / Savane' : 'GNU Savannah / Savane',
  'azure_devops' => 'Azure DevOps Server',
  'perforce' => 'Perforce (P4 / Swarm)',
  _ => providerId,
};

String _instanceSubtitle(ProviderInstanceModel inst) {
  if (inst.providerId == 'perforce') {
    final parts = <String>[
      if (inst.p4port != null && inst.p4port!.isNotEmpty) inst.p4port!,
      if (inst.swarmUrl != null && inst.swarmUrl!.isNotEmpty) inst.swarmUrl!,
      inst.id,
    ];
    return parts.join(' · ');
  }
  return '${inst.baseUrl} · ${inst.id}';
}

/// Manages Official vs. multiple self-hosted instances for self-hostable forges
/// and Perforce servers.
class SelfHostedInstancesPage extends StatefulWidget {
  const SelfHostedInstancesPage({
    super.key,
    required this.client,
    this.perforceClient,
  });

  final CredentialsRpcClient client;
  final PerforceRpcClient? perforceClient;

  @override
  State<SelfHostedInstancesPage> createState() =>
      _SelfHostedInstancesPageState();
}

class _SelfHostedInstancesPageState extends State<SelfHostedInstancesPage> {
  List<ProviderInstanceModel> _instances = const <ProviderInstanceModel>[];
  bool _loading = true;
  String? _error;

  PerforceRpcClient get _perforceClient =>
      widget.perforceClient ?? PerforceRpcClient(widget.client.rpc);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.client.listInstances();
      if (!mounted) return;
      setState(() {
        _instances = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _openAddInstance() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => _AddSelfHostedInstancePage(
          client: widget.client,
          perforceClient: _perforceClient,
        ),
      ),
    );
    if (added == true && mounted) {
      await _load();
    }
  }

  Future<void> _remove(ProviderInstanceModel instance) async {
    await widget.client.removeInstance(instance.id);
    if (mounted) await _load();
  }

  void _openAddFromPerforce(ProviderInstanceModel instance) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => PerforceAddPackagePage(
          credentialsClient: widget.client,
          perforceClient: _perforceClient,
          initialSourceId: instance.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final selfHostable = _instances
        .where((i) => _selfHostableProviders.contains(i.providerId))
        .toList();

    return Scaffold(
      appBar: PageAppBar(
        title: Text(isZh ? '自托管代码托管节点' : 'Self-hosted forge instances'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_self_hosted_instance_fab'),
        onPressed: _openAddInstance,
        icon: const Icon(Icons.add),
        label: Text(isZh ? '添加自托管节点' : 'Add self-hosted instance'),
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(child: Text(_error!))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: <Widget>[
                    for (final prov in _selfHostableProviders) ...<Widget>[
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          _providerDisplayName(prov, isZh),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      ...selfHostable
                          .where((i) => i.providerId == prov)
                          .map(
                            (inst) => Card(
                              child: ListTile(
                                title: Text(inst.label),
                                subtitle: Text(_instanceSubtitle(inst)),
                                trailing: inst.builtin
                                    ? Chip(
                                        label: Text(isZh ? '官方' : 'Official'),
                                      )
                                    : Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          if (inst.providerId == 'perforce')
                                            IconButton(
                                              tooltip: isZh
                                                  ? '从 Perforce 添加'
                                                  : 'Add from Perforce',
                                              icon: const Icon(
                                                Icons.add_box_outlined,
                                              ),
                                              onPressed: () =>
                                                  _openAddFromPerforce(inst),
                                            ),
                                          IconButton(
                                            tooltip: isZh ? '删除' : 'Remove',
                                            icon: const Icon(
                                              Icons.delete_outline,
                                            ),
                                            onPressed: () => _remove(inst),
                                          ),
                                        ],
                                      ),
                              ),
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

class _AddSelfHostedInstancePage extends StatefulWidget {
  const _AddSelfHostedInstancePage({
    required this.client,
    required this.perforceClient,
  });

  final CredentialsRpcClient client;
  final PerforceRpcClient perforceClient;

  @override
  State<_AddSelfHostedInstancePage> createState() =>
      _AddSelfHostedInstancePageState();
}

class _AddSelfHostedInstancePageState
    extends State<_AddSelfHostedInstancePage> {
  String _providerId = 'gitlab';
  final TextEditingController _labelCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();

  // Perforce-specific fields
  final TextEditingController _p4portCtrl = TextEditingController();
  final TextEditingController _p4UserCtrl = TextEditingController();
  final TextEditingController _p4ClientCtrl = TextEditingController();
  final TextEditingController _p4FingerprintCtrl = TextEditingController();
  final TextEditingController _swarmUrlCtrl = TextEditingController();
  final TextEditingController _p4PathCtrl = TextEditingController();
  bool _unicodeServer = false;

  bool _saving = false;
  bool _testing = false;
  String? _error;
  PerforceConnectionTestModel? _testResult;

  bool get _isPerforce => _providerId == 'perforce';

  bool get _isDirty =>
      _labelCtrl.text.trim().isNotEmpty ||
      _urlCtrl.text.trim().isNotEmpty ||
      _p4portCtrl.text.trim().isNotEmpty ||
      _swarmUrlCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _urlCtrl.dispose();
    _p4portCtrl.dispose();
    _p4UserCtrl.dispose();
    _p4ClientCtrl.dispose();
    _p4FingerprintCtrl.dispose();
    _swarmUrlCtrl.dispose();
    _p4PathCtrl.dispose();
    super.dispose();
  }

  Future<void> _testPerforceConnection() async {
    final p4port = _p4portCtrl.text.trim();
    final swarmUrl = _swarmUrlCtrl.text.trim();
    if (p4port.isEmpty && swarmUrl.isEmpty) {
      setState(
        () => _error = AppLocalizations.of(context).perforceNeedPortOrSwarm,
      );
      return;
    }
    setState(() {
      _testing = true;
      _error = null;
      _testResult = null;
    });
    try {
      final res = await widget.perforceClient.testConnection(
        p4port: p4port,
        swarmUrl: swarmUrl,
        username: _p4UserCtrl.text.trim(),
        unicodeServer: _unicodeServer,
        client: _p4ClientCtrl.text.trim(),
        sslFingerprint: _p4FingerprintCtrl.text.trim(),
        p4Path: _p4PathCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _testResult = res;
        _testing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _testing = false;
      });
    }
  }

  Future<bool> _save() async {
    if (_isPerforce) {
      final p4port = _p4portCtrl.text.trim();
      final swarmUrl = _swarmUrlCtrl.text.trim();
      if (p4port.isEmpty && swarmUrl.isEmpty) {
        setState(
          () => _error = AppLocalizations.of(context).perforceNeedPortOrSwarm,
        );
        return false;
      }
      setState(() {
        _saving = true;
        _error = null;
      });
      try {
        await widget.client.addPerforceInstance(
          label: _labelCtrl.text.trim(),
          p4port: p4port,
          swarmUrl: swarmUrl,
          username: _p4UserCtrl.text.trim(),
          unicodeServer: _unicodeServer,
          client: _p4ClientCtrl.text.trim(),
          sslFingerprint: _p4FingerprintCtrl.text.trim(),
          p4Path: _p4PathCtrl.text.trim(),
        );
        if (mounted) Navigator.of(context).pop(true);
        return true;
      } catch (e) {
        if (mounted) {
          setState(() {
            _error = '$e';
            _saving = false;
          });
        }
        return false;
      }
    }

    final url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      setState(() => _error = 'Base URL is required');
      return false;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.client.addInstance(
        providerId: _providerId,
        label: _labelCtrl.text.trim(),
        baseUrl: url,
      );
      if (mounted) Navigator.of(context).pop(true);
      return true;
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _saving = false;
        });
      }
      return false;
    }
  }

  Future<void> _handleBack() async {
    if (!_isDirty) {
      Navigator.of(context).pop(false);
      return;
    }
    final choice = await showUnsavedChangesDialog(context);
    if (!mounted) return;
    switch (choice) {
      case UnsavedChangesChoice.saveAndExit:
        await _save();
      case UnsavedChangesChoice.discardAndExit:
        Navigator.of(context).pop(false);
      case UnsavedChangesChoice.continueEditing:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: PageAppBar(
          title: Text(isZh ? '添加自托管节点' : 'Add self-hosted instance'),
        ),
        body: SafeSystemInsets(
          child: ReadableWidth(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                DropdownButtonFormField<String>(
                  key: const Key('instance_provider_dropdown'),
                  initialValue: _providerId,
                  decoration: InputDecoration(
                    labelText: isZh ? '托管平台类型' : 'Forge type',
                  ),
                  items: _selfHostableProviders
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p,
                          child: Text(_providerDisplayName(p, isZh)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() {
                        _providerId = v;
                        _error = null;
                        _testResult = null;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('instance_label_field'),
                  controller: _labelCtrl,
                  decoration: InputDecoration(
                    labelText: isZh ? '节点名称' : 'Instance label',
                    hintText: _isPerforce
                        ? (isZh ? '例如：公司 Perforce' : 'e.g. Company Perforce')
                        : (isZh ? '例如：公司 GitLab' : 'e.g. Company GitLab'),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                if (!_isPerforce)
                  TextField(
                    key: const Key('instance_url_field'),
                    controller: _urlCtrl,
                    decoration: InputDecoration(
                      labelText: isZh ? '节点地址 (URL)' : 'Base URL',
                      hintText: 'https://git.company.com',
                    ),
                    onChanged: (_) => setState(() {}),
                  )
                else ...<Widget>[
                  TextField(
                    key: const Key('perforce_p4port_field'),
                    controller: _p4portCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceP4PortLabel,
                      hintText: l10n.perforceP4PortHint,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('perforce_username_field'),
                    controller: _p4UserCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceUsernameLabel,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    key: const Key('perforce_unicode_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.perforceUnicodeServerLabel),
                    subtitle: Text(l10n.perforceUnicodeServerSubtitle),
                    value: _unicodeServer,
                    onChanged: (v) => setState(() => _unicodeServer = v),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('perforce_client_field'),
                    controller: _p4ClientCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceClientLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('perforce_ssl_fingerprint_field'),
                    controller: _p4FingerprintCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceSslFingerprintLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('perforce_swarm_url_field'),
                    controller: _swarmUrlCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceSwarmUrlLabel,
                      hintText: l10n.perforceSwarmUrlHint,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('perforce_p4_path_field'),
                    controller: _p4PathCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.perforceP4PathLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  NoticeCard(
                    tone: StatusTone.neutral,
                    icon: Icons.key_outlined,
                    title: l10n.perforceManageCredentials,
                    body: l10n.perforceAuthNote,
                    action: TextButton(
                      key: const Key('perforce_manage_credentials_button'),
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CredentialsPage(client: widget.client),
                          ),
                        );
                      },
                      child: Text(l10n.perforceManageCredentials),
                    ),
                  ),
                  if (_testResult != null) ...<Widget>[
                    const SizedBox(height: 12),
                    NoticeCard(
                      key: const Key('perforce_test_result_card'),
                      tone: _testResult!.ok
                          ? StatusTone.primary
                          : StatusTone.error,
                      icon: _testResult!.ok
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      title:
                          '${_testResult!.transportUsed} · ${_testResult!.serverVersion ?? _testResult!.serverAddress ?? ""}',
                      body: _testResult!.message,
                    ),
                  ],
                ],
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (_isPerforce)
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: <Widget>[
                      OutlinedButton.icon(
                        key: const Key('perforce_test_connection_button'),
                        onPressed: _testing || _saving
                            ? null
                            : _testPerforceConnection,
                        icon: const Icon(Icons.network_check_outlined),
                        label: Text(
                          _testing
                              ? l10n.perforceTestingConnection
                              : l10n.perforceTestConnection,
                        ),
                      ),
                      FilledButton(
                        key: const Key('save_instance_button'),
                        onPressed: _saving || _testing ? null : _save,
                        child: Text(isZh ? '保存节点' : 'Save instance'),
                      ),
                    ],
                  )
                else
                  FilledButton(
                    key: const Key('save_instance_button'),
                    onPressed: _saving ? null : _save,
                    child: Text(isZh ? '保存节点' : 'Save instance'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
