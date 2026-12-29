import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import 'config_entries_page.dart';
import 'config_raw_file_page.dart';
import 'config_widgets.dart';
import 'hooks_page.dart';
import 'repo_sync_sheet.dart';
import '../../shared/window_size.dart';

const String _makeConfPath = 'etc/portage/make.conf.lua';

const Set<String> _entryKinds = <String>{
  'world',
  'world_sets',
  'set',
  'package.mask',
  'package.unmask',
  'package.accept_keywords',
  'package.use',
  'package.license',
  'package.env',
};

/// Schema-driven configuration overview backed by getter JSON-RPC.
///
/// Honors:
/// - **Simple vs Advanced**: calls `config.classify`. When `make.conf.lua`
///   matches its preset template (`simple`), shows thumb-friendly controls.
///   When `advanced`, hides simple controls and shows an Advanced Mode card
///   linking to [ConfigRawFilePage].
/// - **U7**: `MAKEOPTS` slider (max from schema, 16) preserves out-of-range
///   values such as `-j32` without truncating or rewriting unless the user
///   explicitly changes the slider.
/// - **U1**: hook entries open [HooksPage] / [ConfigRawFilePage], never simple
///   forms.
class ConfigOverviewPage extends StatefulWidget {
  const ConfigOverviewPage({super.key, this.client});

  /// Optional explicit client (tests). Defaults to [AppServices.getter] when
  /// it implements [GetterRpcClient].
  final GetterConfigRpcClient? client;

  @override
  State<ConfigOverviewPage> createState() => _ConfigOverviewPageState();
}

class _ConfigOverviewPageState extends State<ConfigOverviewPage> {
  GetterConfigRpcClient? _client;
  ConfigSchema? _schema;
  ConfigClassifyResult? _classified;
  ClassifiedFileEntry? _makeConfClass;
  ConfigShowResult? _effective;
  FileReadResult? _makeConfFile;
  bool _loading = true;
  bool _saving = false;
  bool _hasConflict = false;
  String? _error;
  double? _sliderDraft;

  final TextEditingController _httpProxyController = TextEditingController();
  final TextEditingController _httpsProxyController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_client == null) {
      _client =
          widget.client ?? configRpcClientFor(AppServices.of(context).getter);
      if (_client != null) {
        _load();
      } else {
        _loading = false;
      }
    }
  }

  @override
  void dispose() {
    _httpProxyController.dispose();
    _httpsProxyController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final client = _client;
    if (client == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _hasConflict = false;
    });
    try {
      final results = await Future.wait<Object>(<Future<Object>>[
        client.configSchema(),
        client.configClassify(),
        client.configClassify(paths: const <String>[_makeConfPath]),
        client.configGet(),
        client.fileRead(_makeConfPath),
      ]);
      if (!mounted) return;
      final schema = results[0] as ConfigSchema;
      final classified = results[1] as ConfigClassifyResult;
      final makeConfOnly = results[2] as ConfigClassifyResult;
      final effective = results[3] as ConfigShowResult;
      final makeConfFile = results[4] as FileReadResult;

      _httpProxyController.text = effective.values.httpProxy ?? '';
      _httpsProxyController.text = effective.values.httpsProxy ?? '';
      setState(() {
        _schema = schema;
        _classified = classified;
        _makeConfClass =
            makeConfOnly.findByPath(_makeConfPath) ??
            classified.findByPath(_makeConfPath);
        _effective = effective;
        _makeConfFile = makeConfFile;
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

  Future<void> _setConfig(String name, Object? value) async {
    final client = _client;
    final hash = _makeConfFile?.baseHash;
    if (client == null || hash == null || _saving) return;
    setState(() {
      _saving = true;
      _hasConflict = false;
      _error = null;
    });
    try {
      await client.configSet(name: name, value: value, baseHash: hash);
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
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openRawFile(String path) {
    final client = _client;
    if (client == null) return;
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) => ConfigRawFilePage(client: client, path: path),
          ),
        )
        .then((_) => _load());
  }

  void _openEntries(String file, {String? title}) {
    final client = _client;
    if (client == null) return;
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                ConfigEntriesPage(client: client, file: file, title: title),
          ),
        )
        .then((_) => _load());
  }

  void _openHooks() {
    final client = _client;
    if (client == null) return;
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute<void>(builder: (_) => HooksPage(client: client)),
        )
        .then((_) => _load());
  }

  Future<void> _addMirror() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.configAddMirror),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            hintText: 'https://mirror.example.org/',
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
    if (url == null || url.isEmpty) return;
    final current = _effective?.values.gentooMirrors ?? const <String>[];
    if (current.contains(url)) return;
    await _setConfig('GENTOO_MIRRORS', <String>[...current, url]);
  }

  bool _isHookKind(String kind) =>
      kind == 'bashrc' ||
      kind == 'env_hook' ||
      kind == 'postsync' ||
      kind == 'repo.postsync';

  String _logicalFileName(ClassifiedFileEntry entry) {
    if (entry.path == 'var/lib/portage/world') return 'world';
    if (entry.path == 'var/lib/portage/world_sets') return 'world_sets';
    if (entry.path.startsWith('etc/portage/')) {
      return entry.path.substring('etc/portage/'.length);
    }
    return entry.path;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final client = _client;

    return Scaffold(
      key: AppKeys.configRoute,
      appBar: PageAppBar(
        title: Text(l10n.configurationTitle),
        actions: <Widget>[
          if (client != null) ...<Widget>[
            IconButton(
              tooltip: l10n.configRepoSync,
              onPressed: () => showRepoSyncSheet(context, client: client),
              icon: const Icon(Icons.sync),
            ),
            IconButton(
              tooltip: l10n.configReload,
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ],
      ),
      body: SafeSystemInsets(
        child: client == null
            ? const ConfigRpcUnavailableView()
            : _loading
            ? const StateView.loading()
            : _schema == null || _effective == null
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
                  padding: const EdgeInsets.only(bottom: 32),
                  children: <Widget>[
                    if (_hasConflict)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: ConfigConflictBanner(onReload: _load),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: ConfigErrorNotice(error: _error!),
                      ),
                    SectionHeader(l10n.configMakeConfSection),
                    if (_makeConfClass?.isSimple ?? false)
                      _buildSimpleMakeConf(context)
                    else
                      ConfigAdvancedModeCard(
                        path: _makeConfPath,
                        reasons:
                            _makeConfClass?.reasons ??
                            _makeConfFile?.reasons ??
                            const <ClassificationReason>[],
                        onOpenEditor: () => _openRawFile(_makeConfPath),
                      ),
                    SectionHeader(l10n.configFilesSection),
                    GroupedCard(
                      children: <Widget>[
                        ListTile(
                          key: AppKeys.openHooks,
                          leading: const Icon(Icons.webhook_outlined),
                          title: Text(l10n.configHooksTitle),
                          subtitle: Text(l10n.configHooksBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: _openHooks,
                        ),
                        ListTile(
                          leading: const Icon(Icons.public_outlined),
                          title: Text(l10n.configWorld),
                          subtitle: Text(l10n.configFileWorldBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () =>
                              _openEntries('world', title: l10n.configWorld),
                        ),
                        ListTile(
                          leading: const Icon(Icons.workspaces_outlined),
                          title: Text(l10n.configWorldSets),
                          subtitle: Text(l10n.configFileWorldSetsBody),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openEntries(
                            'world_sets',
                            title: l10n.configWorldSets,
                          ),
                        ),
                        for (final file
                            in _classified?.files ??
                                const <ClassifiedFileEntry>[])
                          if (file.path != _makeConfPath &&
                              file.path != 'var/lib/portage/world' &&
                              file.path != 'var/lib/portage/world_sets')
                            ListTile(
                              key: AppKeys.configFileTile(file.path),
                              leading: Icon(
                                file.readonly
                                    ? Icons.lock_outline
                                    : file.isSimple
                                    ? Icons.tune_outlined
                                    : Icons.code_outlined,
                              ),
                              title: Text(
                                configFileTitle(
                                  l10n,
                                  path: file.path,
                                  kind: file.kind,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  if (configFileDescription(
                                        l10n,
                                        path: file.path,
                                        kind: file.kind,
                                      )
                                      case final description?)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 4),
                                      child: Text(description),
                                    ),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 4,
                                    children: <Widget>[
                                      if (!file.isSimple)
                                        ConfigModeBadge(mode: file.mode),
                                      if (file.readonly)
                                        StatusBadge(
                                          label: l10n.configReadonly,
                                          tone: StatusTone.neutral,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                if (_isHookKind(file.kind)) {
                                  _openHooks();
                                } else if (file.isSimple &&
                                    _entryKinds.contains(file.kind)) {
                                  _openEntries(_logicalFileName(file));
                                } else {
                                  _openRawFile(file.path);
                                }
                              },
                            ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSimpleMakeConf(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final schema = _schema!;
    final values = _effective!.values;

    final keywordsVar = schema.variableByName('ACCEPT_KEYWORDS');
    final featuresVar = schema.variableByName('FEATURES');
    final makeOptsVar = schema.variableByName('MAKEOPTS');

    final keywordChoices = <String>{
      ...?keywordsVar?.itemValues,
      ...values.acceptKeywords.tokens,
    }.toList(growable: false);

    final lockedFeatures = featuresVar?.lockedOn.toSet() ?? const <String>{};
    final featureChoices = <String>{
      ...?featuresVar?.itemValues,
      ...values.features.tokens,
    }.toList(growable: false);

    final sliderMin = makeOptsVar?.rangeMin ?? 1;
    final sliderMax = makeOptsVar?.rangeMax ?? 16;
    final rawMakeOpts = values.makeopts.raw;
    final parsedJobs =
        values.makeopts.parallelJobs ?? parseMakeOptsJobs(rawMakeOpts);
    final isOutOfRange = parsedJobs != null && parsedJobs > sliderMax;
    final displayJobs = (parsedJobs ?? sliderMin).clamp(sliderMin, sliderMax);
    // A plain `-jN` reads as a number; anything else is shown as written.
    final plainJobs =
        rawMakeOpts.isEmpty ||
        (!isOutOfRange && RegExp(r'^-j\d+$').hasMatch(rawMakeOpts));
    final jobsLabel = plainJobs ? '$displayJobs' : rawMakeOpts;
    final sliderValue = (_sliderDraft ?? displayJobs.toDouble()).clamp(
      sliderMin.toDouble(),
      sliderMax.toDouble(),
    );

    return GroupedCard(
      key: AppKeys.configSimpleControls,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.configFileMakeConfBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.configAcceptKeywords,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final kw in keywordChoices)
                    FilterChip(
                      label: Text(configKeywordLabel(l10n, kw)),
                      selected: values.acceptKeywords.tokens.contains(kw),
                      onSelected: _saving
                          ? null
                          : (selected) {
                              final next = <String>[
                                for (final t in values.acceptKeywords.tokens)
                                  if (t != kw) t,
                                if (selected) kw,
                              ];
                              _setConfig('ACCEPT_KEYWORDS', next);
                            },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.configFeatures, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final feat in featureChoices)
                    FilterChip(
                      label: Text(configFeatureLabel(l10n, feat)),
                      selected:
                          lockedFeatures.contains(feat) ||
                          values.features.tokens.contains(feat),
                      tooltip: lockedFeatures.contains(feat)
                          ? l10n.configFeatureLocked
                          : null,
                      onSelected: (_saving || lockedFeatures.contains(feat))
                          ? null
                          : (selected) {
                              final next = <String>[
                                for (final t in values.features.tokens)
                                  if (t != feat) t,
                                if (selected) feat,
                              ];
                              _setConfig('FEATURES', next);
                            },
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.configMakeOpts, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                l10n.configMakeOptsCurrent(jobsLabel),
                key: AppKeys.configMakeOptsValue,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (isOutOfRange) ...<Widget>[
                const SizedBox(height: 6),
                StatusBadge(
                  key: AppKeys.configMakeOptsPreservedNotice,
                  label: l10n.configMakeOptsOutOfRange(rawMakeOpts, sliderMax),
                  tone: StatusTone.tertiary,
                  icon: Icons.info_outline,
                ),
              ],
              Slider(
                key: AppKeys.configMakeOptsSlider,
                min: sliderMin.toDouble(),
                max: sliderMax.toDouble(),
                divisions: sliderMax - sliderMin,
                value: sliderValue,
                padding: const EdgeInsets.symmetric(vertical: 16),
                label: _sliderDraft != null
                    ? '${sliderValue.round()}'
                    : jobsLabel,
                onChanged: _saving
                    ? null
                    : (v) => setState(() => _sliderDraft = v),
                onChangeEnd: _saving
                    ? null
                    : (v) {
                        final nextJobs = v.round();
                        setState(() => _sliderDraft = null);
                        if (parsedJobs == nextJobs) return;
                        _setConfig('MAKEOPTS', '-j$nextJobs');
                      },
              ),
              const SizedBox(height: 12),
              Text(l10n.configMirrors, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final mirror in values.gentooMirrors)
                    InputChip(
                      label: Text(mirror),
                      onDeleted: _saving
                          ? null
                          : () {
                              final next = values.gentooMirrors
                                  .where((m) => m != mirror)
                                  .toList(growable: false);
                              _setConfig('GENTOO_MIRRORS', next);
                            },
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 16),
                    label: Text(l10n.configAddMirror),
                    onPressed: _saving ? null : _addMirror,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(l10n.configProxySection, style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              TextField(
                key: AppKeys.configHttpProxyField,
                controller: _httpProxyController,
                decoration: InputDecoration(labelText: l10n.configHttpProxy),
              ),
              const SizedBox(height: 8),
              TextField(
                key: AppKeys.configHttpsProxyField,
                controller: _httpsProxyController,
                decoration: InputDecoration(labelText: l10n.configHttpsProxy),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  TextButton.icon(
                    onPressed: () => _openRawFile(_makeConfPath),
                    icon: const Icon(Icons.code_outlined),
                    label: Text(l10n.configOpenRawFile),
                  ),
                  FilledButton.tonal(
                    key: AppKeys.configSaveProxy,
                    onPressed: _saving
                        ? null
                        : () async {
                            final http = _httpProxyController.text.trim();
                            final https = _httpsProxyController.text.trim();
                            await _setConfig(
                              'http_proxy',
                              http.isEmpty ? null : http,
                            );
                            if (!mounted || _hasConflict || _error != null) {
                              return;
                            }
                            await _setConfig(
                              'https_proxy',
                              https.isEmpty ? null : https,
                            );
                          },
                    child: Text(l10n.configSaveProxy),
                  ),
                ],
              ),
              if (_saving) ...<Widget>[
                const SizedBox(height: 8),
                LinearProgressIndicator(color: scheme.primary),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
