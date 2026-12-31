import 'package:material_ui/material_ui.dart';

import '../../data/credentials_rpc.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../../shared/page_layout.dart';

/// Dedicated per-source credential priority page.
///
/// Each source with bound credentials renders as an expandable section.
/// Expanding a source reveals a [ReorderableListView] where dragging an item to
/// the top sets it as Priority #1 and saves immediately via
/// `credentials.set_priority`.
class CredentialPriorityPage extends StatefulWidget {
  const CredentialPriorityPage({
    super.key,
    required this.client,
    required this.instances,
    required this.initialList,
  });

  final CredentialsRpcClient client;
  final List<ProviderInstanceModel> instances;
  final CredentialsListResult initialList;

  @override
  State<CredentialPriorityPage> createState() => _CredentialPriorityPageState();
}

class _CredentialPriorityPageState extends State<CredentialPriorityPage> {
  late List<CredentialEntryModel> _credentials;
  late Map<String, List<String>> _priorities;
  final Set<String> _savingSources = <String>{};

  @override
  void initState() {
    super.initState();
    _credentials = List<CredentialEntryModel>.of(widget.initialList.credentials);
    _priorities = <String, List<String>>{
      for (final e in widget.initialList.priorities.entries)
        e.key: List<String>.of(e.value),
    };
  }

  Map<String, List<CredentialEntryModel>> _groupedBySource() {
    final sourceIds = <String>{};
    for (final c in _credentials) {
      for (final sid in c.sourceIds) {
        if (sid != 'all') {
          sourceIds.add(sid);
        }
      }
    }
    if (sourceIds.isEmpty) {
      for (final inst in widget.instances) {
        if (_credentials.any((c) => c.sourceIds.contains('all'))) {
          sourceIds.add(inst.id);
        }
      }
    }
    final sortedSources = sourceIds.toList()..sort();
    final map = <String, List<CredentialEntryModel>>{};
    for (final sid in sortedSources) {
      final matching = _credentials
          .where((c) => c.sourceIds.contains(sid) || c.sourceIds.contains('all'))
          .toList();
      final order = _priorities[sid] ?? const <String>[];
      matching.sort((a, b) {
        final ai = order.indexOf(a.id);
        final bi = order.indexOf(b.id);
        final ra = ai >= 0 ? ai : 1 << 20;
        final rb = bi >= 0 ? bi : 1 << 20;
        if (ra != rb) return ra.compareTo(rb);
        return a.label.compareTo(b.label);
      });
      if (matching.isNotEmpty) {
        map[sid] = matching;
      }
    }
    return map;
  }

  String _sourceLabel(String sourceId) {
    for (final inst in widget.instances) {
      if (inst.id == sourceId) {
        return '${inst.label} (${inst.id})';
      }
    }
    return sourceId;
  }

  Future<void> _onReorder(
    String sourceId,
    List<CredentialEntryModel> current,
    int oldIndex,
    int newIndex,
  ) async {
    final reordered = List<CredentialEntryModel>.of(current);
    var targetIndex = newIndex;
    if (targetIndex > oldIndex) targetIndex -= 1;
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(targetIndex, moved);
    final ids = reordered.map((c) => c.id).toList(growable: false);

    setState(() {
      _priorities[sourceId] = ids;
      _savingSources.add(sourceId);
    });
    try {
      await widget.client.setPriority(sourceId: sourceId, credentialIds: ids);
    } finally {
      if (mounted) {
        setState(() {
          _savingSources.remove(sourceId);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isZh =
        Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
    final grouped = _groupedBySource();
    return Scaffold(
      appBar: PageAppBar(
        title: Text(isZh ? '凭证优先级' : 'Credential priority'),
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: grouped.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      isZh
                          ? '暂无已绑定来源的登录凭证'
                          : 'No credentials bound to any source yet.',
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        isZh
                            ? '展开来源后可拖动排序，排在第一位（#1）的凭证优先级最高。'
                            : 'Expand a source and drag to reorder. #1 has the highest priority.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    for (final entry in grouped.entries)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          key: Key('priority_source_${entry.key}'),
                          title: Text(_sourceLabel(entry.key)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              if (_savingSources.contains(entry.key))
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              const SizedBox(width: 8),
                              Badge.count(count: entry.value.length),
                            ],
                          ),
                          children: <Widget>[
                            ReorderableListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              buildDefaultDragHandles: false,
                              itemCount: entry.value.length,
                              onReorderItem: (oldIdx, newIdx) => _onReorder(
                                entry.key,
                                entry.value,
                                oldIdx,
                                newIdx,
                              ),
                              itemBuilder: (context, index) {
                                final cred = entry.value[index];
                                return ListTile(
                                  key: ValueKey<String>(
                                    '${entry.key}::${cred.id}',
                                  ),
                                  leading: CircleAvatar(
                                    radius: 14,
                                    child: Text(
                                      '#${index + 1}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                  title: Text(cred.label),
                                  subtitle: cred.repoRegex != null
                                      ? Text('regex: ${cred.repoRegex}')
                                      : null,
                                  trailing: ReorderableDragStartListener(
                                    index: index,
                                    child: const Icon(Icons.drag_handle),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
