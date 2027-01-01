import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../shared/page_layout.dart';
import '../../shared/unsaved_changes_guard.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

const List<String> _selfHostableProviders = <String>[
  'gitlab',
  'gitea',
  'forgejo',
  'savannah',
  'azure_devops',
];

String _providerDisplayName(String providerId, bool isZh) => switch (providerId) {
  'gitlab' => 'GitLab',
  'gitea' => 'Gitea',
  'forgejo' => 'Forgejo',
  'savannah' => isZh ? 'GNU Savannah / Savane' : 'GNU Savannah / Savane',
  'azure_devops' => 'Azure DevOps Server',
  _ => providerId,
};

/// Manages Official vs. multiple self-hosted instances for self-hostable forges.
class SelfHostedInstancesPage extends StatefulWidget {
  const SelfHostedInstancesPage({super.key, required this.client});

  final CredentialsRpcClient client;

  @override
  State<SelfHostedInstancesPage> createState() =>
      _SelfHostedInstancesPageState();
}

class _SelfHostedInstancesPageState extends State<SelfHostedInstancesPage> {
  List<ProviderInstanceModel> _instances = const <ProviderInstanceModel>[];
  bool _loading = true;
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
        builder: (_) => _AddSelfHostedInstancePage(client: widget.client),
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
                                subtitle: Text('${inst.baseUrl} · ${inst.id}'),
                                trailing: inst.builtin
                                    ? Chip(
                                        label: Text(isZh ? '官方' : 'Official'),
                                      )
                                    : IconButton(
                                        tooltip: isZh ? '删除' : 'Remove',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => _remove(inst),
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
  const _AddSelfHostedInstancePage({required this.client});

  final CredentialsRpcClient client;

  @override
  State<_AddSelfHostedInstancePage> createState() =>
      _AddSelfHostedInstancePageState();
}

class _AddSelfHostedInstancePageState
    extends State<_AddSelfHostedInstancePage> {
  String _providerId = 'gitlab';
  final TextEditingController _labelCtrl = TextEditingController();
  final TextEditingController _urlCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  bool get _isDirty =>
      _labelCtrl.text.trim().isNotEmpty || _urlCtrl.text.trim().isNotEmpty;

  @override
  void dispose() {
    _labelCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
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
                    if (v != null) setState(() => _providerId = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('instance_label_field'),
                  controller: _labelCtrl,
                  decoration: InputDecoration(
                    labelText: isZh ? '节点名称' : 'Instance label',
                    hintText: isZh ? '例如：公司 GitLab' : 'e.g. Company GitLab',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('instance_url_field'),
                  controller: _urlCtrl,
                  decoration: InputDecoration(
                    labelText: isZh ? '节点地址 (URL)' : 'Base URL',
                    hintText: 'https://git.company.com',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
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
