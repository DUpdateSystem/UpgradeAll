library;

import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../config/config_raw_file_page.dart';

/// Per-package tracking options (legacy [AppSettingActivity]) backed only by
/// getter RPCs that exist today:
/// - `world.show` (pin, tags, note, masked, source file)
/// - `config.list_entries` (line numbers, file mode simple/advanced)
/// - `file.read` / `file.write` to set or clear `# pin-version:`
///   (getter has `world::set_pin_version` internally but exposes no RPC for it)
/// - `tags.set` / `notes.set`
/// - `atom.add` / `atom.remove` on `package.mask`
/// - `file.read` / `file.write` on `package.accept_keywords`
///   (`atom.add` does not support that file kind)

const String _worldNotFoundCode = 'world.not_found';

/// Location of a tracked entry inside `world` or a `sets/*` file.
class TrackingEntryLocation {
  const TrackingEntryLocation({
    required this.file,
    required this.path,
    required this.line,
    required this.atom,
    required this.mode,
  });

  /// Logical or relative file identifier accepted by `tags.set`.
  final String file;
  final String path;
  final int line;
  final String atom;
  final ConfigMode mode;
}

class PackageTrackingState {
  const PackageTrackingState({
    required this.tracked,
    this.pinVersion,
    this.tags = const <String>[],
    this.note,
    this.masked = false,
    this.location,
    this.maskEntries = const <ConfigEntryItem>[],
    this.maskMode = ConfigMode.simple,
    this.maskPath = 'etc/portage/package.mask',
    this.keywordActions = const <String>[],
    this.keywordsMode = ConfigMode.simple,
    this.keywordsPath = 'etc/portage/package.accept_keywords',
  });

  final bool tracked;
  final String? pinVersion;
  final List<String> tags;
  final String? note;
  final bool masked;
  final TrackingEntryLocation? location;
  final List<ConfigEntryItem> maskEntries;
  final ConfigMode maskMode;
  final String maskPath;
  final List<String> keywordActions;
  final ConfigMode keywordsMode;
  final String keywordsPath;

  bool get acceptsBeta => keywordActions.contains('~beta');
  bool get acceptsPrerelease => keywordActions.contains('~prerelease');
  bool get entryAdvanced =>
      location != null && location!.mode != ConfigMode.simple;
}

/// Package id portion of a Portage-style atom (`=id-1.0::repo` → `id`).
String atomPackageId(String atom, {String? packageId}) {
  var a = atom.trim();
  final repo = a.indexOf('::');
  if (repo >= 0) a = a.substring(0, repo);
  for (final op in const <String>['>=', '<=', '=', '>', '<', '~']) {
    if (a.startsWith(op)) {
      a = a.substring(op.length);
      break;
    }
  }
  if (packageId != null && (a == packageId || a.startsWith('$packageId-'))) {
    return packageId;
  }
  return a;
}

bool _atomMatchesPackage(ConfigEntryItem entry, String packageId) {
  if (entry.packageId != null) return entry.packageId == packageId;
  final atom = entry.atom;
  if (atom == null) return false;
  return atomPackageId(atom, packageId: packageId) == packageId;
}

bool _isStructuredAnnotation(String line) {
  final t = line.trimLeft();
  return t.startsWith('# tags:') ||
      t.startsWith('# note:') ||
      t.startsWith('# pin-version:');
}

/// Returns [text] with the `# pin-version:` annotation of the entry whose
/// atom is on 1-based [line] set to [pinVersion] (or removed when null).
///
/// Annotations sit directly above their atom; the pin line is written last,
/// matching getter's own ordering (`# tags:`, `# note:`, `# pin-version:`).
String setPinVersionInText(String text, int line, String? pinVersion) {
  final trailingNewline = text.endsWith('\n');
  final lines = text.split('\n');
  if (trailingNewline) lines.removeLast();
  final index = line - 1;
  if (index < 0 || index >= lines.length) {
    throw ArgumentError.value(line, 'line', 'entry line out of range');
  }
  var start = index;
  while (start > 0 && _isStructuredAnnotation(lines[start - 1])) {
    start--;
  }
  var atomIndex = index;
  for (var i = index - 1; i >= start; i--) {
    if (lines[i].trimLeft().startsWith('# pin-version:')) {
      lines.removeAt(i);
      atomIndex--;
    }
  }
  if (pinVersion != null) {
    lines.insert(atomIndex, '# pin-version: $pinVersion');
  }
  return lines.join('\n') + (trailingNewline ? '\n' : '');
}

/// Returns `package.accept_keywords` text with [keyword] (`~beta` or
/// `~prerelease`) added to or removed from the bare-atom line of [packageId].
/// Other keywords on that line and every other line are preserved.
String setKeywordInText(
  String text,
  String packageId,
  String keyword,
  bool enabled,
) {
  final trailingNewline = text.isEmpty || text.endsWith('\n');
  final lines = text.isEmpty ? <String>[] : text.split('\n');
  if (text.isNotEmpty && trailingNewline) lines.removeLast();
  var found = false;
  for (var i = 0; i < lines.length; i++) {
    final raw = lines[i];
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final tokens = trimmed.split(RegExp(r'\s+'));
    if (tokens.first != packageId) continue;
    found = true;
    final actions = tokens.sublist(1);
    if (enabled && !actions.contains(keyword)) actions.add(keyword);
    if (!enabled) actions.remove(keyword);
    if (actions.isEmpty) {
      lines.removeAt(i);
    } else {
      lines[i] = <String>[packageId, ...actions].join(' ');
    }
    break;
  }
  if (!found && enabled) lines.add('$packageId $keyword');
  if (lines.isEmpty) return '';
  return lines.join('\n') + (trailingNewline ? '\n' : '');
}

bool isValidPinVersion(String value) =>
    value.isNotEmpty &&
    !value.contains(RegExp(r'\s')) &&
    !value.runes.any((r) => r < 0x20);

class PackageTrackingStore {
  const PackageTrackingStore(this.client);

  final GetterConfigRpcClient client;

  Future<PackageTrackingState> load(String packageId) async {
    Map<String, Object?> show;
    try {
      show = await client.rpc.jsonRpcMap('world.show', <String, Object?>{
        'atom': packageId,
      });
    } on GetterRpcException catch (error) {
      final data = error.data;
      final code = data is Map ? data['code'] : null;
      if (error.code == -32004 || code == _worldNotFoundCode) {
        return const PackageTrackingState(tracked: false);
      }
      rethrow;
    }

    TrackingEntryLocation? location;
    final sourceFile = show['source_file'];
    final atom = show['atom'] as String? ?? packageId;
    if (sourceFile is String && sourceFile.isNotEmpty) {
      final entries = await client.configListEntries(sourceFile);
      ConfigEntryItem? match;
      for (final e in entries.entries) {
        if (e.isSetInclude) continue;
        if (e.packageId == packageId && (match == null || e.atom == atom)) {
          match = e;
          if (e.atom == atom) break;
        }
      }
      if (match != null) {
        location = TrackingEntryLocation(
          file: sourceFile,
          path: entries.path,
          line: match.line,
          atom: match.atom ?? atom,
          mode: entries.mode,
        );
      }
    }

    final mask = await client.configListEntries('package.mask');
    final keywords = await client.configListEntries('package.accept_keywords');
    final actions = <String>[];
    for (final e in keywords.entries) {
      if (_atomMatchesPackage(e, packageId) && e.atom?.trim() == packageId) {
        actions.addAll(e.actions);
      }
    }

    return PackageTrackingState(
      tracked: true,
      pinVersion: show['pin_version'] as String?,
      tags: <String>[
        if (show['tags'] is List)
          for (final t in show['tags'] as List)
            if (t is String) t,
      ],
      note: show['note'] as String?,
      masked: show['masked'] == true,
      location: location,
      maskEntries: mask.entries
          .where((e) => _atomMatchesPackage(e, packageId))
          .toList(growable: false),
      maskMode: mask.mode,
      maskPath: mask.path.isEmpty ? 'etc/portage/package.mask' : mask.path,
      keywordActions: actions,
      keywordsMode: keywords.mode,
      keywordsPath: keywords.path.isEmpty
          ? 'etc/portage/package.accept_keywords'
          : keywords.path,
    );
  }

  Future<void> setPinVersion(
    PackageTrackingState state,
    String? pinVersion,
  ) async {
    final location = state.location;
    if (location == null) {
      throw StateError('Tracked entry location is unknown');
    }
    final file = await client.fileRead(location.path);
    final next = setPinVersionInText(file.bytes, location.line, pinVersion);
    if (next == file.bytes) return;
    await client.fileWrite(
      path: location.path,
      bytes: next,
      baseHash: file.baseHash,
    );
  }

  Future<void> setTags(PackageTrackingState state, List<String> tags) async {
    final location = state.location!;
    final entries = await client.configListEntries(location.file);
    await client.tagsSet(
      file: location.file,
      line: location.line,
      tags: tags,
      baseHash: entries.baseHash,
    );
  }

  Future<void> setNote(PackageTrackingState state, String note) async {
    final location = state.location!;
    final entries = await client.configListEntries(location.file);
    await client.notesSet(
      file: location.file,
      line: location.line,
      text: note,
      baseHash: entries.baseHash,
    );
  }

  Future<void> setMasked(String packageId, bool masked) async {
    final mask = await client.configListEntries('package.mask');
    if (masked) {
      final already = mask.entries.any(
        (e) => _atomMatchesPackage(e, packageId) && e.version == null,
      );
      if (already) return;
      await client.atomAdd(
        file: 'package.mask',
        atom: packageId,
        baseHash: mask.baseHash,
      );
      return;
    }
    final targets =
        mask.entries.where((e) => _atomMatchesPackage(e, packageId)).toList()
          ..sort((a, b) => b.line.compareTo(a.line));
    var hash = mask.baseHash;
    for (final entry in targets) {
      final removed = await client.atomRemove(
        file: 'package.mask',
        atom: entry.atom ?? packageId,
        line: entry.line,
        baseHash: hash,
      );
      hash = removed.baseHash;
    }
  }

  Future<void> setKeyword(
    String packageId,
    String keyword,
    bool enabled,
  ) async {
    final listing = await client.configListEntries('package.accept_keywords');
    final path = listing.path.isEmpty
        ? 'etc/portage/package.accept_keywords'
        : listing.path;
    final file = await client.fileRead(path);
    final next = setKeywordInText(file.bytes, packageId, keyword, enabled);
    if (next == file.bytes) return;
    await client.fileWrite(path: path, bytes: next, baseHash: file.baseHash);
  }
}

/// MD3 "Tracking options" section for the package detail page.
class TrackingOptionsSection extends StatefulWidget {
  const TrackingOptionsSection({
    super.key,
    required this.packageId,
    required this.client,
    this.installedVersion,
    this.onChanged,
  });

  final String packageId;
  final GetterConfigRpcClient? client;
  final String? installedVersion;

  /// Called after a successful mutation so the parent can refresh.
  final VoidCallback? onChanged;

  @override
  State<TrackingOptionsSection> createState() => _TrackingOptionsSectionState();
}

class _TrackingOptionsSectionState extends State<TrackingOptionsSection>
    with AutomaticKeepAliveClientMixin {
  PackageTrackingState? _state;
  bool _loading = true;
  bool _busy = false;
  String? _loadError;
  String? _mutationError;
  final TextEditingController _pin = TextEditingController();
  final TextEditingController _tags = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void didUpdateWidget(TrackingOptionsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.packageId != widget.packageId ||
        oldWidget.client != widget.client) {
      _reload();
    }
  }

  @override
  void dispose() {
    _pin.dispose();
    _tags.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final client = widget.client;
    if (client == null) {
      setState(() {
        _loading = false;
        _state = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final state = await PackageTrackingStore(client).load(widget.packageId);
      if (!mounted) return;
      setState(() {
        _state = state;
        _loading = false;
        _pin.text = state.pinVersion ?? '';
        _tags.text = state.tags.join(', ');
        _note.text = state.note ?? '';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError = error.toString();
      });
    }
  }

  Future<void> _mutate(Future<void> Function(PackageTrackingStore) op) async {
    final client = widget.client;
    if (client == null || _busy) return;
    setState(() {
      _busy = true;
      _mutationError = null;
    });
    try {
      await op(PackageTrackingStore(client));
      await _reload();
      widget.onChanged?.call();
    } catch (error) {
      if (!mounted) return;
      setState(() => _mutationError = error.toString());
      await _reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openEditor(String path) {
    final client = widget.client;
    if (client == null) return;
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ConfigRawFilePage(client: client, path: path),
      ),
    );
  }

  Widget _advancedNotice(String path) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.code),
      title: Text(l10n.trackingAdvancedFile(path)),
      subtitle: Text(l10n.trackingAdvancedBody),
      trailing: TextButton(
        key: AppKeys.trackingOpenEditor,
        onPressed: () => _openEditor(path),
        child: Text(l10n.trackingOpenInEditor),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Keep alive while scrolled off a lazy list.
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final children = <Widget>[SectionHeader(l10n.trackingOptionsTitle)];
    final state = _state;
    if (widget.client == null) {
      children.add(
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(l10n.trackingUnavailable),
        ),
      );
    } else if (_loading && state == null) {
      children.add(
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    } else if (_loadError != null && state == null) {
      children.add(
        ListTile(
          key: AppKeys.trackingError,
          leading: Icon(Icons.error_outline, color: scheme.error),
          title: Text(l10n.trackingLoadFailed),
          subtitle: Text(userFacingDetail(l10n, _loadError!)),
          trailing: TextButton(onPressed: _reload, child: Text(l10n.retry)),
        ),
      );
    } else if (state != null && !state.tracked) {
      children.add(
        ListTile(
          leading: const Icon(Icons.playlist_add),
          title: Text(l10n.trackingNotTracked),
        ),
      );
    } else if (state != null) {
      children.addAll(_buildControls(context, state));
    }
    if (_mutationError != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            key: AppKeys.trackingError,
            l10n.trackingSaveFailed(userFacingDetail(l10n, _mutationError!)),
            style: TextStyle(color: scheme.error),
          ),
        ),
      );
    }
    return Column(
      key: AppKeys.trackingOptions,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }

  List<Widget> _buildControls(BuildContext context, PackageTrackingState s) {
    final l10n = AppLocalizations.of(context);
    final out = <Widget>[];
    final location = s.location;
    final entryEditable = location != null && !s.entryAdvanced;
    final enabled = !_busy;

    // Pin local baseline.
    if (location == null) {
      out.add(
        ListTile(
          leading: const Icon(Icons.push_pin_outlined),
          title: Text(l10n.trackingPinTitle),
          subtitle: Text(l10n.trackingEntryMissing),
        ),
      );
    } else if (s.entryAdvanced) {
      out.add(_advancedNotice(location.path));
    } else {
      out.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.trackingPinTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.trackingPinBody,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              TextField(
                key: AppKeys.trackingPinField,
                controller: _pin,
                enabled: enabled,
                decoration: InputDecoration(
                  labelText: l10n.trackingPinLabel,
                  hintText: widget.installedVersion,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: <Widget>[
                  FilledButton.tonal(
                    key: AppKeys.trackingPinSave,
                    onPressed: enabled
                        ? () {
                            final value = _pin.text.trim();
                            if (!isValidPinVersion(value)) {
                              setState(
                                () => _mutationError = l10n.trackingPinInvalid,
                              );
                              return;
                            }
                            _mutate((store) => store.setPinVersion(s, value));
                          }
                        : null,
                    child: Text(l10n.trackingPinSet),
                  ),
                  if (s.pinVersion != null)
                    TextButton(
                      key: AppKeys.trackingPinClear,
                      onPressed: enabled
                          ? () =>
                                _mutate((store) => store.setPinVersion(s, null))
                          : null,
                      child: Text(l10n.trackingPinClear),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Keywords.
    if (s.keywordsMode != ConfigMode.simple) {
      out.add(_advancedNotice(s.keywordsPath));
    } else {
      out.add(
        SwitchListTile(
          key: AppKeys.trackingBeta,
          secondary: const Icon(Icons.science_outlined),
          title: Text(l10n.trackingBetaTitle),
          subtitle: Text(l10n.trackingBetaBody),
          value: s.acceptsBeta,
          onChanged: enabled
              ? (v) => _mutate(
                  (store) => store.setKeyword(widget.packageId, '~beta', v),
                )
              : null,
        ),
      );
      out.add(
        SwitchListTile(
          key: AppKeys.trackingPrerelease,
          secondary: const Icon(Icons.new_releases_outlined),
          title: Text(l10n.trackingPrereleaseTitle),
          subtitle: Text(l10n.trackingPrereleaseBody),
          value: s.acceptsPrerelease,
          onChanged: enabled
              ? (v) => _mutate(
                  (store) =>
                      store.setKeyword(widget.packageId, '~prerelease', v),
                )
              : null,
        ),
      );
    }

    // Mask.
    if (s.maskMode != ConfigMode.simple) {
      out.add(_advancedNotice(s.maskPath));
    } else {
      out.add(
        SwitchListTile(
          key: AppKeys.trackingMask,
          secondary: const Icon(Icons.visibility_off_outlined),
          title: Text(l10n.trackingMaskTitle),
          subtitle: Text(
            s.masked && s.maskEntries.isEmpty
                ? l10n.trackingMaskInherited
                : l10n.trackingMaskBody,
          ),
          value: s.masked,
          onChanged: enabled && !(s.masked && s.maskEntries.isEmpty)
              ? (v) => _mutate((store) => store.setMasked(widget.packageId, v))
              : null,
        ),
      );
    }

    // Tags & notes.
    if (entryEditable) {
      out.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                key: AppKeys.trackingTags,
                controller: _tags,
                enabled: enabled,
                decoration: InputDecoration(
                  labelText: l10n.trackingTagsLabel,
                  helperText: l10n.trackingTagsHelp,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: AppKeys.trackingNote,
                controller: _note,
                enabled: enabled,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: l10n.trackingNoteLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.tonal(
                  key: AppKeys.trackingSaveAnnotations,
                  onPressed: enabled
                      ? () {
                          final tags = _tags.text
                              .split(RegExp(r'[,\s]+'))
                              .map((t) => t.trim())
                              .where((t) => t.isNotEmpty)
                              .toList();
                          final note = _note.text.trim();
                          _mutate((store) async {
                            if (tags.join(',') != s.tags.join(',')) {
                              await store.setTags(s, tags);
                            }
                            if (note != (s.note ?? '')) {
                              await store.setNote(s, note);
                            }
                          });
                        }
                      : null,
                  child: Text(l10n.trackingSaveTagsNotes),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (location != null) {
      out.add(
        ListTile(
          leading: const Icon(Icons.edit_note),
          title: Text(l10n.trackingOpenInEditor),
          onTap: () => _openEditor(location.path),
        ),
      );
    }
    return out;
  }
}
