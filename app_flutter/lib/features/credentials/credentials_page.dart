import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../app/services.dart';
import '../../data/getter_rpc.dart';
import '../../data/telegram_auth_rpc.dart';
import '../sources/telegram_channel_setup_card.dart';
import '../../shared/credential_scopes.dart';
import '../../shared/external_url_opener.dart';
import '../../shared/page_layout.dart';
import '../../shared/unsaved_changes_guard.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import 'credential_priority_page.dart';
import 'self_hosted_instances_page.dart';

/// Unified Credentials Manager (`登录凭证管理`) for PATs, username+password,
/// and SSH private keys across all official and self-hosted code forges.
class CredentialsPage extends StatefulWidget {
  const CredentialsPage({super.key, required this.client});

  final CredentialsRpcClient client;

  @override
  State<CredentialsPage> createState() => _CredentialsPageState();
}

class _CredentialsPageState extends State<CredentialsPage> {
  CredentialsListResult _list = const CredentialsListResult(
    credentials: <CredentialEntryModel>[],
    priorities: <String, List<String>>{},
  );
  List<ProviderInstanceModel> _instances = const <ProviderInstanceModel>[];
  final Map<String, CredentialTestResultModel> _testResults =
      <String, CredentialTestResultModel>{};
  final Set<String> _testingIds = <String>{};
  bool _testingAll = false;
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
      final results = await Future.wait<Object>(<Future<Object>>[
        widget.client.listCredentials(),
        widget.client.listInstances(),
      ]);
      if (!mounted) return;
      setState(() {
        _list = results[0] as CredentialsListResult;
        _instances = results[1] as List<ProviderInstanceModel>;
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

  Future<void> _testSingle(CredentialEntryModel entry) async {
    setState(() => _testingIds.add(entry.id));
    try {
      final res = await widget.client.testCredential(entry.id);
      if (!mounted) return;
      setState(() {
        _testResults[entry.id] = res;
      });
    } finally {
      if (mounted) setState(() => _testingIds.remove(entry.id));
    }
  }

  Future<void> _testAll() async {
    setState(() {
      _testingAll = true;
      for (final c in _list.credentials) {
        _testingIds.add(c.id);
      }
    });
    try {
      final results = await widget.client.testAllCredentials();
      if (!mounted) return;
      setState(() {
        for (final r in results) {
          _testResults[r.id] = r;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _testingAll = false;
          _testingIds.clear();
        });
      }
    }
  }

  Future<void> _viewPermissions(CredentialEntryModel entry) async {
    var result = _testResults[entry.id];
    if (result == null) {
      setState(() => _testingIds.add(entry.id));
      try {
        result = await widget.client.testCredential(entry.id);
        if (mounted) {
          setState(() => _testResults[entry.id] = result!);
        }
      } finally {
        if (mounted) setState(() => _testingIds.remove(entry.id));
      }
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _CredentialPermissionsDialog(
        entry: entry,
        result: result,
        instances: _instances,
      ),
    );
  }

  Future<void> _openEditor([CredentialEntryModel? existing]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CredentialEditorPage(
          client: widget.client,
          instances: _instances,
          existing: existing,
        ),
      ),
    );
    if (saved == true && mounted) {
      await _load();
    }
  }

  Future<void> _delete(CredentialEntryModel entry) async {
    await widget.client.deleteCredential(entry.id);
    if (mounted) await _load();
  }

  String _kindBadge(CredentialKind kind, bool isZh) => switch (kind) {
    CredentialKind.pat => 'PAT',
    CredentialKind.password => isZh ? '账号密码' : 'Password',
    CredentialKind.sshKey => isZh ? 'SSH 密钥' : 'SSH Key',
  };

  String _sourceDisplay(String sid, bool isZh) {
    if (sid == 'all') return isZh ? '所有兼容来源' : 'All compatible sources';
    for (final inst in _instances) {
      if (inst.id == sid) return inst.label;
    }
    return sid;
  }

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: PageAppBar(
        title: Text(isZh ? '登录凭证' : 'Credentials'),
        actions: <Widget>[
          TextButton.icon(
            key: const Key('credentials_test_all_button'),
            onPressed: _testingAll || _list.credentials.isEmpty
                ? null
                : _testAll,
            icon: _testingAll
                ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.verified_user_outlined, size: 18),
            label: Text(isZh ? '一键测试全部' : 'Test all'),
          ),
          IconButton(
            key: const Key('credentials_priority_button'),
            tooltip: isZh ? '凭证优先级' : 'Credential priority',
            icon: const Icon(Icons.low_priority),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => CredentialPriorityPage(
                    client: widget.client,
                    instances: _instances,
                    initialList: _list,
                  ),
                ),
              );
              if (mounted) await _load();
            },
          ),
          IconButton(
            key: const Key('credentials_instances_button'),
            tooltip: isZh ? '自托管节点' : 'Self-hosted instances',
            icon: const Icon(Icons.dns_outlined),
            onPressed: () async {
              await Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      SelfHostedInstancesPage(client: widget.client),
                ),
              );
              if (mounted) await _load();
            },
          ),
          IconButton(
            key: const Key('credentials_telegram_mtproto_button'),
            tooltip: isZh ? 'Telegram MTProto 登录（推荐）' : 'Telegram MTProto login (Recommended)',
            icon: const Icon(Icons.send_outlined),
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(
                      title: Text(
                        isZh
                            ? 'Telegram MTProto 登录（推荐）'
                            : 'Telegram MTProto (Recommended)',
                      ),
                    ),
                    body: SingleChildScrollView(
                      child: TelegramChannelSetupCard(
                        authClient: TelegramAuthRpcClient(
                          AppServices.of(context).getter as GetterRpcClient,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('credentials_add_fab'),
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: Text(isZh ? '添加凭证' : 'Add credential'),
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(child: Text(_error!))
              : _list.credentials.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isZh
                          ? '尚未保存任何登录凭证（PAT / 账号密码 / SSH 密钥）。点击右下角添加。'
                          : 'No credentials saved yet. Tap + to add a PAT, password, or SSH key.',
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  itemCount: _list.credentials.length,
                  itemBuilder: (context, index) {
                    final entry = _list.credentials[index];
                    final testRes = _testResults[entry.id];
                    final testing = _testingIds.contains(entry.id);
                    return Card(
                      key: Key('credential_card_${entry.id}'),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Chip(
                                  label: Text(_kindBadge(entry.kind, isZh)),
                                  visualDensity: VisualDensity.compact,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    entry.label,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                ),
                                if (testing)
                                  const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                else if (testRes != null)
                                  Chip(
                                    key: Key('credential_status_${entry.id}'),
                                    avatar: Icon(
                                      testRes.valid
                                          ? Icons.check_circle
                                          : Icons.error,
                                      size: 16,
                                      color: testRes.valid
                                          ? Colors.green
                                          : scheme.error,
                                    ),
                                    label: Text(
                                      testRes.valid
                                          ? (isZh ? '有效' : 'Valid')
                                          : (isZh ? '无效' : 'Invalid'),
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: <Widget>[
                                for (final sid in entry.sourceIds)
                                  Chip(
                                    label: Text(_sourceDisplay(sid, isZh)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                if (entry.repoRegex != null &&
                                    entry.repoRegex!.isNotEmpty)
                                  Chip(
                                    key: Key('credential_regex_${entry.id}'),
                                    avatar: const Icon(Icons.filter_alt, size: 14),
                                    label: Text('regex: ${entry.repoRegex}'),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: <Widget>[
                                OutlinedButton.icon(
                                  key: Key('credential_test_${entry.id}'),
                                  onPressed: testing
                                      ? null
                                      : () => _testSingle(entry),
                                  icon: const Icon(Icons.play_arrow, size: 16),
                                  label: Text(isZh ? '测试' : 'Test'),
                                ),
                                OutlinedButton.icon(
                                  key: Key('credential_perms_${entry.id}'),
                                  onPressed: testing
                                      ? null
                                      : () => _viewPermissions(entry),
                                  icon: const Icon(Icons.shield_outlined, size: 16),
                                  label: Text(isZh ? '查看权限' : 'View permissions'),
                                ),
                                IconButton(
                                  tooltip: isZh ? '编辑' : 'Edit',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _openEditor(entry),
                                ),
                                IconButton(
                                  tooltip: isZh ? '删除' : 'Delete',
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(entry),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _CredentialPermissionsDialog extends StatefulWidget {
  const _CredentialPermissionsDialog({
    required this.entry,
    required this.result,
    required this.instances,
  });

  final CredentialEntryModel entry;
  final CredentialTestResultModel? result;
  final List<ProviderInstanceModel> instances;

  @override
  State<_CredentialPermissionsDialog> createState() =>
      _CredentialPermissionsDialogState();
}

class _CredentialPermissionsDialogState
    extends State<_CredentialPermissionsDialog> {
  bool _showRawScopeIds = false;

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final res = widget.result;

    return AlertDialog(
      title: Row(
        children: <Widget>[
          Expanded(
            child: Text(isZh ? '凭证权限详情' : 'Credential permissions'),
          ),
          if (widget.entry.kind == CredentialKind.pat)
            IconButton(
              key: const Key('toggle_raw_scopes_info_button'),
              tooltip: isZh ? '显示原始权限 ID' : 'Show raw scope IDs',
              icon: Icon(
                _showRawScopeIds ? Icons.info : Icons.info_outline,
              ),
              onPressed: () =>
                  setState(() => _showRawScopeIds = !_showRawScopeIds),
            ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.entry.label,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            if (res?.account != null)
              Text('${isZh ? "账号" : "Account"}: ${res!.account}'),
            if (res?.expiresAt != null)
              Text('${isZh ? "过期时间" : "Expires"}: ${res!.expiresAt}'),
            if (widget.entry.kind == CredentialKind.sshKey) ...<Widget>[
              if (res?.keyType != null)
                Text('${isZh ? "密钥类型" : "Key type"}: ${res!.keyType}'),
              if (res?.fingerprint != null)
                Text('${isZh ? "指纹" : "Fingerprint"}: ${res!.fingerprint}'),
            ],
            if (widget.entry.kind == CredentialKind.password &&
                widget.entry.usernameHint != null)
              Text(
                '${isZh ? "用户名" : "Username"}: ${widget.entry.usernameHint}',
              ),
            if (widget.entry.kind == CredentialKind.pat) ...<Widget>[
              const SizedBox(height: 10),
              if (res?.starredReposAccess == true)
                Text(isZh ? '• 支持读取星标仓库' : '• Can read starred repositories'),
              if (res != null && res.scopes.isNotEmpty) ...<Widget>[
                for (final scope in res.scopes)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('• ${localizedScopeLabel(context, scope)}'),
                        if (_showRawScopeIds)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: Text(
                              scope,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(fontFamily: 'monospace'),
                            ),
                          ),
                      ],
                    ),
                  ),
              ] else
                Text(
                  isZh
                      ? '未返回显式权限列表（细粒度 PAT 通常仅展示探测结果）'
                      : 'No explicit scope list returned (fine-grained PATs show probe results).',
                ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(isZh ? '关闭' : 'Close'),
        ),
      ],
    );
  }
}

/// Add/Edit form for a unified credential (PAT / Password / SSH Key) with
/// bound `source_ids`, optional `repo_regex`, tailored PAT creation guidance,
/// and 3-choice unsaved-changes guard.
class CredentialEditorPage extends StatefulWidget {
  const CredentialEditorPage({
    super.key,
    required this.client,
    required this.instances,
    this.existing,
  });

  final CredentialsRpcClient client;
  final List<ProviderInstanceModel> instances;
  final CredentialEntryModel? existing;

  @override
  State<CredentialEditorPage> createState() => _CredentialEditorPageState();
}

class _CredentialEditorPageState extends State<CredentialEditorPage> {
  late CredentialKind _kind;
  late TextEditingController _labelCtrl;
  late TextEditingController _regexCtrl;
  late TextEditingController _usernameCtrl;
  final TextEditingController _secretCtrl = TextEditingController();
  final TextEditingController _passphraseCtrl = TextEditingController();
  late Set<String> _selectedSources;
  bool _dirty = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _kind = e?.kind ?? CredentialKind.pat;
    _labelCtrl = TextEditingController(text: e?.label ?? '');
    _regexCtrl = TextEditingController(text: e?.repoRegex ?? '');
    _usernameCtrl = TextEditingController(text: e?.usernameHint ?? '');
    _selectedSources = <String>{
      ...(e?.sourceIds ?? const <String>['github']),
    };
  }

  @override
  void dispose() {
    _labelCtrl.dispose();
    _regexCtrl.dispose();
    _usernameCtrl.dispose();
    _secretCtrl.dispose();
    _passphraseCtrl.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
    final label = _labelCtrl.text.trim();
    if (label.isEmpty) {
      setState(() => _error = 'Label is required');
      return false;
    }
    if (_selectedSources.isEmpty) {
      setState(() => _error = 'Select at least one source');
      return false;
    }
    final secrets = <String, String>{};
    final secretVal = _secretCtrl.text.trim();
    if (secretVal.isNotEmpty) {
      switch (_kind) {
        case CredentialKind.pat:
          secrets['token'] = secretVal;
        case CredentialKind.password:
          secrets['password'] = secretVal;
        case CredentialKind.sshKey:
          secrets['private_key'] = secretVal;
      }
    }
    if (_kind == CredentialKind.sshKey &&
        _passphraseCtrl.text.trim().isNotEmpty) {
      secrets['passphrase'] = _passphraseCtrl.text.trim();
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.client.upsertCredential(
        id: widget.existing?.id,
        kind: _kind,
        label: label,
        sourceIds: _selectedSources.toList(growable: false),
        repoRegex: _regexCtrl.text.trim().isEmpty
            ? null
            : _regexCtrl.text.trim(),
        usernameHint: _usernameCtrl.text.trim().isEmpty
            ? null
            : _usernameCtrl.text.trim(),
        secrets: secrets,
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
    if (!_dirty) {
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

  ForgePatGuidance? _activePatGuidance() {
    if (_kind != CredentialKind.pat) return null;
    final first = _selectedSources.firstWhere(
      (s) => s != 'all',
      orElse: () => '',
    );
    if (first.isEmpty) return null;
    ProviderInstanceModel? inst;
    for (final candidate in widget.instances) {
      if (candidate.id == first) {
        inst = candidate;
        break;
      }
    }
    return patGuidanceForProvider(
      inst?.providerId ?? first,
      baseUrl: inst?.baseUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final guidance = _activePatGuidance();

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: PageAppBar(
          title: Text(
            widget.existing == null
                ? (isZh ? '添加登录凭证' : 'Add credential')
                : (isZh ? '编辑登录凭证' : 'Edit credential'),
          ),
        ),
        body: SafeSystemInsets(
          child: ReadableWidth(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                SegmentedButton<CredentialKind>(
                  segments: <ButtonSegment<CredentialKind>>[
                    const ButtonSegment<CredentialKind>(
                      value: CredentialKind.pat,
                      label: Text('PAT'),
                    ),
                    ButtonSegment<CredentialKind>(
                      value: CredentialKind.password,
                      label: Text(isZh ? '账号密码' : 'Password'),
                    ),
                    ButtonSegment<CredentialKind>(
                      value: CredentialKind.sshKey,
                      label: Text(isZh ? 'SSH 密钥' : 'SSH Key'),
                    ),
                  ],
                  selected: <CredentialKind>{_kind},
                  onSelectionChanged: (sel) => setState(() {
                    _kind = sel.first;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('credential_label_field'),
                  controller: _labelCtrl,
                  decoration: InputDecoration(
                    labelText: isZh ? '凭证名称' : 'Label',
                    hintText: isZh ? '例如：公司 GitLab 账号' : 'e.g. Work GitLab',
                  ),
                  onChanged: (_) => setState(() => _dirty = true),
                ),
                const SizedBox(height: 12),
                if (_kind == CredentialKind.password ||
                    _kind == CredentialKind.sshKey) ...<Widget>[
                  TextField(
                    key: const Key('credential_username_field'),
                    controller: _usernameCtrl,
                    decoration: InputDecoration(
                      labelText: isZh ? '用户名（可选）' : 'Username (optional)',
                      hintText: _kind == CredentialKind.sshKey ? 'git' : null,
                    ),
                    onChanged: (_) => setState(() => _dirty = true),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  key: const Key('credential_secret_field'),
                  controller: _secretCtrl,
                  obscureText: _kind != CredentialKind.sshKey,
                  maxLines: _kind == CredentialKind.sshKey ? 5 : 1,
                  decoration: InputDecoration(
                    labelText: switch (_kind) {
                      CredentialKind.pat => 'Personal Access Token',
                      CredentialKind.password => isZh ? '密码' : 'Password',
                      CredentialKind.sshKey =>
                        isZh ? 'SSH 私钥 (PEM / OpenSSH)' : 'SSH Private Key',
                    },
                    hintText: widget.existing != null
                        ? (isZh ? '留空则保持原凭证不变' : 'Leave blank to keep existing')
                        : null,
                  ),
                  onChanged: (_) => setState(() => _dirty = true),
                ),
                if (_kind == CredentialKind.sshKey) ...<Widget>[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passphraseCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: isZh ? '私钥口令（可选）' : 'Passphrase (optional)',
                    ),
                    onChanged: (_) => setState(() => _dirty = true),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  isZh ? '适用来源' : 'Bound sources',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilterChip(
                      label: Text(isZh ? '所有兼容来源' : 'All compatible sources'),
                      selected: _selectedSources.contains('all'),
                      onSelected: (sel) => setState(() {
                        if (sel) {
                          _selectedSources
                            ..clear()
                            ..add('all');
                        } else {
                          _selectedSources.remove('all');
                        }
                        _dirty = true;
                      }),
                    ),
                    for (final inst in widget.instances)
                      FilterChip(
                        label: Text(inst.label),
                        selected: _selectedSources.contains(inst.id),
                        onSelected: (sel) => setState(() {
                          _selectedSources.remove('all');
                          if (sel) {
                            _selectedSources.add(inst.id);
                          } else {
                            _selectedSources.remove(inst.id);
                          }
                          _dirty = true;
                        }),
                      ),
                  ],
                ),
                if (guidance != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(guidance.localizedHint(context)),
                          const SizedBox(height: 6),
                          TextButton.icon(
                            onPressed: () =>
                                openExternalHttpsUrl(guidance.url),
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: Text(
                              isZh ? '前往创建只读令牌' : 'Open token creation page',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  key: const Key('credential_regex_field'),
                  controller: _regexCtrl,
                  decoration: InputDecoration(
                    labelText: isZh
                        ? '仓库匹配正则（可选）'
                        : 'Repository regex (optional)',
                    hintText: '^my-org/.*',
                    helperText: isZh
                        ? '仅对匹配 owner/repo 或仓库 URL 的项目生效，留空则对该来源所有仓库生效。'
                        : 'Restricts this credential to matching owner/repo or repo URLs.',
                  ),
                  onChanged: (_) => setState(() => _dirty = true),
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
                  key: const Key('save_credential_button'),
                  onPressed: _saving ? null : _save,
                  child: Text(isZh ? '保存凭证' : 'Save credential'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
