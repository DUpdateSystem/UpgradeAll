import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import 'config_raw_file_page.dart';
import 'config_widgets.dart';
import '../../shared/window_size.dart';

/// Structured editor for text-state entry files (`world`, `world_sets`,
/// `sets/<name>`, `package.mask`, `package.unmask`).
///
/// Honors:
/// - Simple vs Advanced rule: hides add/remove/chip controls when advanced and
///   opens [ConfigRawFilePage] instead.
/// - **T7**: displays `version` and `pin_version` distinctly, never conflated
///   with `package.mask`.
class ConfigEntriesPage extends StatefulWidget {
  const ConfigEntriesPage({
    super.key,
    required this.client,
    required this.file,
    this.title,
  });

  final GetterConfigRpcClient client;
  final String file;
  final String? title;

  @override
  State<ConfigEntriesPage> createState() => _ConfigEntriesPageState();
}

class _ConfigEntriesPageState extends State<ConfigEntriesPage> {
  ListEntriesResult? _data;
  bool _loading = true;
  bool _busy = false;
  bool _hasConflict = false;
  String? _error;

  bool get _isWorldSets =>
      widget.file == 'world_sets' || _data?.kind == 'world_sets';
  bool get _isSetFile =>
      widget.file.startsWith('sets/') || _data?.kind == 'set';
  bool get _supportsAnnotations =>
      _data?.kind == 'world' || _data?.kind == 'set';
  bool get _isMaskOrUnmask =>
      _data?.kind == 'package.mask' || _data?.kind == 'package.unmask';

  String get _setName => widget.file.startsWith('sets/')
      ? widget.file.substring('sets/'.length)
      : widget.file;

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
      final result = await widget.client.configListEntries(widget.file);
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

  Future<void> _runMutation(Future<void> Function(String hash) action) async {
    final data = _data;
    if (data == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _hasConflict = false;
    });
    try {
      await action(data.baseHash);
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
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addEntry() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_isWorldSets ? l10n.configAddSet : l10n.configAddAtom),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: _isWorldSets ? l10n.configSetName : l10n.configAtomLabel,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.configCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return;
    await _runMutation((hash) async {
      if (_isWorldSets) {
        await widget.client.worldSetsAdd(set: value, baseHash: hash);
      } else if (_isSetFile) {
        await widget.client.setsAdd(set: _setName, atom: value, baseHash: hash);
      } else {
        await widget.client.atomAdd(
          file: widget.file,
          atom: value,
          baseHash: hash,
        );
      }
    });
  }

  Future<void> _removeEntry(ConfigEntryItem entry) async {
    await _runMutation((hash) async {
      if (_isWorldSets && entry.setName != null) {
        await widget.client.worldSetsRemove(
          set: entry.setName!,
          baseHash: hash,
        );
      } else if (_isSetFile && entry.atom != null) {
        await widget.client.setsRemove(
          set: _setName,
          atom: entry.atom!,
          line: entry.line,
          baseHash: hash,
        );
      } else if (entry.atom != null) {
        await widget.client.atomRemove(
          file: widget.file,
          atom: entry.atom!,
          line: entry.line,
          baseHash: hash,
        );
      }
    });
  }

  Future<void> _addTag(ConfigEntryItem entry) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.configAddTag),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: l10n.configTagFavorite),
            ),
            const SizedBox(height: 8),
            ActionChip(
              avatar: const Icon(Icons.star_outline, size: 16),
              label: Text(l10n.configTagFavorite),
              onPressed: () => Navigator.pop(context, 'favorite'),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.configCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty) return;
    final nextTags = <String>[
      ...entry.tags,
      if (!entry.tags.contains(value)) value,
    ];
    await _runMutation(
      (hash) => widget.client.tagsSet(
        file: widget.file,
        line: entry.line,
        tags: nextTags,
        baseHash: hash,
      ),
    );
  }

  Future<void> _removeTag(ConfigEntryItem entry, String tag) async {
    final nextTags = entry.tags.where((t) => t != tag).toList(growable: false);
    await _runMutation(
      (hash) => widget.client.tagsSet(
        file: widget.file,
        line: entry.line,
        tags: nextTags,
        baseHash: hash,
      ),
    );
  }

  Future<void> _editNote(ConfigEntryItem entry) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: entry.note ?? '');
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.configEditNote),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          decoration: InputDecoration(hintText: l10n.configNoteHint),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.configCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.configSave),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null) return;
    await _runMutation(
      (hash) => widget.client.notesSet(
        file: widget.file,
        line: entry.line,
        text: value,
        baseHash: hash,
      ),
    );
  }

  void _openRawEditor(String path) {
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
    final canStructuredEdit =
        data != null &&
        data.isSimple &&
        !data.readonly &&
        (_isWorldSets || _isSetFile || data.kind == 'world' || _isMaskOrUnmask);

    return Scaffold(
      key: AppKeys.configEntriesRoute,
      appBar: PageAppBar(
        title: Text(
          widget.title ??
              configFileTitle(l10n, path: widget.file, kind: _data?.kind ?? ''),
        ),
        actions: <Widget>[
          if (data != null)
            IconButton(
              tooltip: l10n.configOpenRawFile,
              onPressed: () => _openRawEditor(data.path),
              icon: const Icon(Icons.code_outlined),
            ),
          IconButton(
            tooltip: l10n.configReload,
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: canStructuredEdit
          ? FloatingActionButton.extended(
              key: AppKeys.configAddEntryButton,
              onPressed: _busy ? null : _addEntry,
              icon: const Icon(Icons.add),
              label: Text(
                _isWorldSets ? l10n.configAddSet : l10n.configAddAtom,
              ),
            )
          : null,
      body: SafeSystemInsets(
        child: _loading
            ? const StateView.loading()
            : data == null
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
                child: ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 96),
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (final line in <String?>[
                            configFileDescription(
                              l10n,
                              path: data.path,
                              kind: data.kind,
                            ),
                            if (_isMaskOrUnmask) l10n.configMaskNotice,
                            if (_isWorldSets) l10n.configWorldSetsHint,
                          ].nonNulls)
                            Text(
                              line,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          if (data.readonly)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: StatusBadge(
                                label: l10n.configReadonly,
                                icon: Icons.lock_outline,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_hasConflict)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ConfigConflictBanner(onReload: _load),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: ConfigErrorNotice(error: _error!),
                      ),
                    if (!data.isSimple)
                      ConfigAdvancedModeCard(
                        path: data.path,
                        reasons: data.reasons,
                        onOpenEditor: () => _openRawEditor(data.path),
                      )
                    else if (data.entries.isEmpty)
                      StateView(
                        icon: Icons.list_alt_outlined,
                        title: l10n.configEntriesEmpty,
                      )
                    else
                      GroupedCard(
                        dividerIndent: 16,
                        children: <Widget>[
                          for (final entry in data.entries)
                            Padding(
                              key: AppKeys.configEntryCard(entry.line),
                              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          entry.isSetInclude
                                              ? '@${entry.setName ?? entry.raw}'
                                              : (entry.atom ?? entry.raw),
                                          style: theme.textTheme.bodyLarge
                                              ?.copyWith(
                                                fontFamily: 'monospace',
                                              ),
                                        ),
                                      ),
                                      if (_isWorldSets && entry.setName != null)
                                        IconButton(
                                          tooltip: l10n.configOpenFile,
                                          icon: const Icon(Icons.chevron_right),
                                          onPressed: () {
                                            Navigator.of(context)
                                                .push<void>(
                                                  MaterialPageRoute<void>(
                                                    builder: (_) => ConfigEntriesPage(
                                                      client: widget.client,
                                                      file:
                                                          'sets/${entry.setName}',
                                                      title:
                                                          '@${entry.setName}',
                                                    ),
                                                  ),
                                                )
                                                .then((_) => _load());
                                          },
                                        ),
                                      if (canStructuredEdit &&
                                          (_isWorldSets || !entry.isSetInclude))
                                        IconButton(
                                          tooltip: l10n.configDelete,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: _busy
                                              ? null
                                              : () => _removeEntry(entry),
                                        ),
                                    ],
                                  ),
                                  // T7: display actual version and pin_version distinctly
                                  if (entry.version != null ||
                                      entry.pinVersion != null) ...<Widget>[
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: <Widget>[
                                        if (entry.version != null)
                                          StatusBadge(
                                            key:
                                                AppKeys.configEntryVersionBadge(
                                                  entry.line,
                                                ),
                                            label: l10n.configEntryVersion(
                                              entry.version!,
                                            ),
                                            tone: StatusTone.neutral,
                                          ),
                                        if (entry.pinVersion != null)
                                          StatusBadge(
                                            key: AppKeys.configEntryPinBadge(
                                              entry.line,
                                            ),
                                            label: l10n.configEntryPinned(
                                              entry.pinVersion!,
                                            ),
                                            tone: StatusTone.tertiary,
                                            icon: Icons.push_pin_outlined,
                                          ),
                                      ],
                                    ),
                                  ],
                                  if (_supportsAnnotations &&
                                      !entry.isSetInclude) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: <Widget>[
                                        for (final tag in entry.tags)
                                          InputChip(
                                            avatar: tag == 'favorite'
                                                ? const Icon(
                                                    Icons.star,
                                                    size: 16,
                                                  )
                                                : null,
                                            label: Text(
                                              tag == 'favorite'
                                                  ? l10n.configTagFavorite
                                                  : tag,
                                            ),
                                            onDeleted: _busy
                                                ? null
                                                : () => _removeTag(entry, tag),
                                          ),
                                        ActionChip(
                                          avatar: const Icon(
                                            Icons.add,
                                            size: 16,
                                          ),
                                          label: Text(l10n.configAddTag),
                                          onPressed: _busy
                                              ? null
                                              : () => _addTag(entry),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            (entry.note ?? '').isEmpty
                                                ? l10n.configNotes
                                                : entry.note!,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                                  color:
                                                      (entry.note ?? '').isEmpty
                                                      ? scheme.onSurfaceVariant
                                                      : scheme.onSurface,
                                                ),
                                          ),
                                        ),
                                        TextButton.icon(
                                          onPressed: _busy
                                              ? null
                                              : () => _editNote(entry),
                                          icon: const Icon(
                                            Icons.sticky_note_2_outlined,
                                            size: 18,
                                          ),
                                          label: Text(l10n.configEditNote),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
      ),
    );
  }
}
