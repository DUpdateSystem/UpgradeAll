import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_rpc.dart';
import '../../data/runtime_logs_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

/// Maximum entries kept on screen; older ones are dropped from the view only.
const int _maxVisibleEntries = 2000;

/// Page size used for each `runtime.logs` request.
const int _pageLimit = 500;

/// Settings → Logs: getter runtime log ring buffer (`runtime.logs`).
class LogsPage extends StatefulWidget {
  const LogsPage({super.key, this.client, this.getter});

  /// Explicit client, mainly for tests. When null, the client is resolved from
  /// [getter] or from [AppServices].
  final RuntimeLogsRpcClient? client;

  /// Getter adapter to resolve the client from. When null, [AppServices] is used.
  final Object? getter;

  @override
  State<LogsPage> createState() => _LogsPageState();
}

class _LogsPageState extends State<LogsPage> {
  RuntimeLogsRpcClient? _client;
  bool _resolved = false;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  final List<RuntimeLogEntry> _entries = <RuntimeLogEntry>[];
  int? _cursor;
  int _totalBuffered = 0;
  int _capacity = 0;
  int _dropped = 0;

  RuntimeLogLevel? _minLevel;
  String _search = '';
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expanded = <int>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_resolved) return;
    _resolved = true;
    _client =
        widget.client ??
        runtimeLogsRpcClientFor(
          widget.getter ?? AppServices.of(context).getter,
        );
    if (_client == null) {
      _loading = false;
    } else {
      unawaited(_reload());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _describeError(Object error) {
    if (error is GetterRpcException) {
      return error.message;
    }
    return '$error';
  }

  void _applyStats(RuntimeLogsPage page) {
    _totalBuffered = page.totalBuffered;
    _capacity = page.capacity;
  }

  void _trim() {
    if (_entries.length > _maxVisibleEntries) {
      _entries.removeRange(0, _entries.length - _maxVisibleEntries);
    }
  }

  /// Full (re)load: newest matching entries, no `since_id`.
  Future<void> _reload() async {
    final client = _client;
    if (client == null) return;
    setState(() {
      _busy = true;
      if (_entries.isEmpty) _loading = true;
    });
    try {
      final page = await client.fetchLogs(
        minLevel: _minLevel,
        limit: _pageLimit,
      );
      if (!mounted) return;
      setState(() {
        _entries
          ..clear()
          ..addAll(page.entries);
        _cursor = page.nextSinceId;
        _dropped = 0;
        _applyStats(page);
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _describeError(error));
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _loading = false;
        });
      }
    }
  }

  /// Incremental tail: entries with id > cursor.
  Future<void> _tail() async {
    final client = _client;
    if (client == null) return;
    final cursor = _cursor;
    if (cursor == null) return _reload();
    setState(() => _busy = true);
    try {
      var since = cursor;
      var dropped = 0;
      // Follow `remaining` so a burst larger than one page is not left behind.
      for (var round = 0; round < 20; round++) {
        final page = await client.fetchLogs(
          sinceId: since,
          minLevel: _minLevel,
          limit: _pageLimit,
        );
        if (!mounted) return;
        final known = _entries.isEmpty ? 0 : _entries.last.id;
        _entries.addAll(page.entries.where((entry) => entry.id > known));
        dropped += page.droppedCount;
        since = page.nextSinceId > since ? page.nextSinceId : since;
        _applyStats(page);
        if (page.remaining <= 0 || page.entries.isEmpty) break;
      }
      if (!mounted) return;
      setState(() {
        _cursor = since;
        _dropped = dropped;
        _trim();
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _describeError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    final client = _client;
    if (client == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: AppKeys.logsClearDialog,
        title: Text(l10n.logsClearConfirmTitle),
        content: Text(l10n.logsClearConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.logsCancel),
          ),
          FilledButton(
            key: AppKeys.logsClearConfirm,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.logsClear),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final cleared = await client.clearLogs();
      if (!mounted) return;
      setState(() {
        _entries.clear();
        _expanded.clear();
        _dropped = 0;
      });
      await _reload();
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.logsCleared(cleared))));
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = _describeError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  List<RuntimeLogEntry> get _visibleEntries {
    final needle = _search.trim().toLowerCase();
    if (needle.isEmpty) return List<RuntimeLogEntry>.unmodifiable(_entries);
    return _entries
        .where((entry) {
          if (entry.target.toLowerCase().contains(needle)) return true;
          if (entry.message.toLowerCase().contains(needle)) return true;
          final fields = entry.fields;
          if (fields != null) {
            for (final field in fields.entries) {
              if (field.key.toLowerCase().contains(needle)) return true;
              if ('${field.value}'.toLowerCase().contains(needle)) return true;
            }
          }
          return false;
        })
        .toList(growable: false);
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    final visible = _visibleEntries;
    await Clipboard.setData(
      ClipboardData(
        text: visible.map((entry) => entry.toPlainText()).join('\n'),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.logsCopied(visible.length))));
  }

  void _setLevel(RuntimeLogLevel? level) {
    if (_minLevel == level) return;
    setState(() {
      _minLevel = level;
      _cursor = null;
    });
    unawaited(_reload());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = _client != null;
    return Scaffold(
      key: AppKeys.logsRoute,
      appBar: PageAppBar(
        title: Text(l10n.logs),
        actions: available
            ? <Widget>[
                IconButton(
                  key: AppKeys.logsRefresh,
                  tooltip: l10n.logsRefresh,
                  icon: const Icon(Icons.refresh),
                  onPressed: _busy ? null : _reload,
                ),
                IconButton(
                  key: AppKeys.logsTail,
                  tooltip: l10n.logsTail,
                  icon: const Icon(Icons.playlist_add),
                  onPressed: _busy ? null : _tail,
                ),
                IconButton(
                  key: AppKeys.logsCopy,
                  tooltip: l10n.logsCopy,
                  icon: const Icon(Icons.copy_all_outlined),
                  onPressed: _entries.isEmpty ? null : _copy,
                ),
                IconButton(
                  key: AppKeys.logsClear,
                  tooltip: l10n.logsClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: _busy ? null : _clear,
                ),
              ]
            : null,
      ),
      body: SafeSystemInsets(
        child: !available
            ? StateView(
                icon: Icons.receipt_long_outlined,
                textKey: AppKeys.logsEmpty,
                title: l10n.logsEmpty,
                body: l10n.logsUnavailable,
              )
            : ReadableWidth(child: _buildBody(context, l10n)),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              _levelChip(AppKeys.logsLevelAll, l10n.logsLevelAll, null),
              _levelChip(
                AppKeys.logsLevelInfo,
                l10n.logsLevelInfo,
                RuntimeLogLevel.info,
              ),
              _levelChip(
                AppKeys.logsLevelWarn,
                l10n.logsLevelWarn,
                RuntimeLogLevel.warn,
              ),
              _levelChip(
                AppKeys.logsLevelError,
                l10n.logsLevelError,
                RuntimeLogLevel.error,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: TextField(
            key: AppKeys.logsSearch,
            controller: _searchController,
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.logsSearchHint,
              suffixIcon: _search.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).deleteButtonTooltip,
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _search = '');
                      },
                    ),
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              <String>[
                l10n.logsStats(_totalBuffered, _capacity),
                if (_dropped > 0) l10n.logsDropped(_dropped),
              ].join(' · '),
              key: AppKeys.logsStats,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        const Divider(height: 1),
        Expanded(child: _buildList(context, l10n)),
      ],
    );
  }

  Widget _levelChip(Key key, String label, RuntimeLogLevel? level) {
    return FilterChip(
      key: key,
      label: Text(label),
      selected: _minLevel == level,
      onSelected: (_) => _setLevel(level),
    );
  }

  Widget _buildList(BuildContext context, AppLocalizations l10n) {
    if (_loading) return const StateView.loading();
    if (_error != null && _entries.isEmpty) {
      return StateView(
        icon: Icons.error_outline,
        textKey: AppKeys.logsError,
        title: l10n.logsLoadFailed,
        body: userFacingDetail(l10n, _error!),
        action: FilledButton.tonal(
          onPressed: _reload,
          child: Text(l10n.logsRetry),
        ),
      );
    }
    final visible = _visibleEntries;
    if (visible.isEmpty) {
      final filtered = _entries.isNotEmpty || _search.trim().isNotEmpty;
      return StateView(
        icon: Icons.receipt_long_outlined,
        textKey: AppKeys.logsEmpty,
        title: filtered ? l10n.logsNoMatch : l10n.logsEmpty,
        body: filtered ? null : l10n.logsEmptyBody,
      );
    }
    return Column(
      children: <Widget>[
        if (_error != null)
          MaterialBanner(
            key: AppKeys.logsError,
            content: Text(
              '${l10n.logsLoadFailed}: ${userFacingDetail(l10n, _error!)}',
            ),
            actions: <Widget>[
              TextButton(onPressed: _tail, child: Text(l10n.logsRetry)),
            ],
          ),
        Expanded(
          child: ListView.builder(
            key: AppKeys.logsList,
            itemCount: visible.length,
            itemBuilder: (context, index) => _LogTile(
              entry: visible[index],
              expanded: _expanded.contains(visible[index].id),
              onToggle: () => setState(() {
                final id = visible[index].id;
                if (!_expanded.remove(id)) _expanded.add(id);
              }),
            ),
          ),
        ),
      ],
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({
    required this.entry,
    required this.expanded,
    required this.onToggle,
  });

  final RuntimeLogEntry entry;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final mono = theme.textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      height: 1.3,
    );
    final (badgeBackground, badgeForeground) = switch (entry.level) {
      RuntimeLogLevel.error => (scheme.errorContainer, scheme.onErrorContainer),
      RuntimeLogLevel.warn => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      RuntimeLogLevel.info => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    final time = _shortTime(entry.timestamp);
    return InkWell(
      key: AppKeys.logsEntry(entry.id),
      onTap: entry.hasFields ? onToggle : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  time,
                  style: mono?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _logLevelLabel(l10n, entry.level.wireName),
                    style: mono?.copyWith(
                      color: badgeForeground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    entry.target,
                    style: mono?.copyWith(color: scheme.primary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (entry.hasFields)
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(entry.message, style: mono),
            if (entry.hasFields && expanded)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    const JsonEncoder.withIndent('  ').convert(entry.fields),
                    key: AppKeys.logsEntryFields(entry.id),
                    style: mono,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shows `HH:MM:SS.mmm` from an RFC 3339 timestamp, falling back to the raw text.
String _shortTime(String timestamp) {
  final parsed = DateTime.tryParse(timestamp);
  if (parsed == null) return timestamp;
  final local = parsed.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}:${two(local.second)}.'
      '${local.millisecond.toString().padLeft(3, '0')}';
}

String _logLevelLabel(AppLocalizations l10n, String level) =>
    switch (level.toLowerCase()) {
      'trace' => l10n.logLevelTrace,
      'debug' => l10n.logLevelDebug,
      'info' => l10n.logLevelInfo,
      'warn' || 'warning' => l10n.logLevelWarn,
      'error' => l10n.logLevelError,
      _ => level.toUpperCase(),
    };
