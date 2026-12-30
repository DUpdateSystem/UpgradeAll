import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/horizontal_chip_bar.dart';
import '../../shared/ui_labels.dart';
import 'config_syntax.dart';

/// Computes how many characters immediately before the cursor should be
/// replaced when inserting [insert] given [linePrefix].
int computeCompletionPrefixLength(String linePrefix, String insert) {
  if (linePrefix.isEmpty || insert.isEmpty) return 0;
  final tokenMatch = RegExp(r'[@A-Za-z0-9_\-:\.~*\/]+$').firstMatch(linePrefix);
  if (tokenMatch == null) return 0;
  final token = tokenMatch.group(0)!;
  final lowerToken = token.toLowerCase();
  final lowerInsert = insert.toLowerCase();
  if (lowerInsert.startsWith(lowerToken)) {
    return token.length;
  }
  final maxOverlap = token.length < insert.length
      ? token.length
      : insert.length;
  for (var len = maxOverlap; len >= 1; len--) {
    final suffix = lowerToken.substring(lowerToken.length - len);
    if (lowerInsert.startsWith(suffix)) {
      return len;
    }
  }
  return 0;
}

/// Tailscale-ACL-inspired code editor backed by `re_editor` + `re_highlight`
/// and getter's `editor.*` RPCs.
///
/// Mirrors text bidirectionally with [controller] so [ConfigRawFilePage] keeps
/// owning loading, `base_hash` optimistic locking, conflict handling, and Save.
class ConfigCodeEditor extends StatefulWidget {
  const ConfigCodeEditor({
    super.key,
    required this.controller,
    required this.path,
    required this.kind,
    required this.readOnly,
    required this.diagnostics,
    this.onRequestDiagnostics,
    this.onRequestComplete,
    this.onRequestHover,
    this.onUserEdited,
  });

  final TextEditingController controller;
  final String path;
  final String kind;
  final bool readOnly;
  final List<ConfigDiagnostic> diagnostics;
  final VoidCallback? onRequestDiagnostics;
  final Future<List<EditorCompletionItem>> Function(
    int line,
    int column,
    String bytes,
  )?
  onRequestComplete;
  final Future<EditorHoverInfo?> Function(int line, int column, String bytes)?
  onRequestHover;
  final VoidCallback? onUserEdited;

  @override
  State<ConfigCodeEditor> createState() => _ConfigCodeEditorState();
}

class _ConfigCodeEditorState extends State<ConfigCodeEditor> {
  late final CodeLineEditingController _codeController;
  final FocusNode _focusNode = FocusNode();

  bool _syncingFromExternal = false;
  bool _syncingToExternal = false;
  bool _wordWrap = false;
  bool _diagnosticsExpanded = false;
  bool _loadingComplete = false;
  bool _loadingHover = false;
  List<EditorCompletionItem>? _completions;
  String _lastText = '';
  int _cursorLine = 1;
  int _cursorColumn = 1;

  ConfigEditorLanguage get _language =>
      resolveConfigEditorLanguage(path: widget.path, kind: widget.kind);

  @override
  void initState() {
    super.initState();
    _lastText = widget.controller.text;
    _codeController = CodeLineEditingController(
      codeLines: CodeLines.fromText(_lastText),
      options: const CodeLineOptions(
        indentSize: 2,
        lineBreak: TextLineBreak.lf,
      ),
      spanBuilder: _buildLineSpan,
    );
    _codeController.addListener(_onCodeChanged);
    widget.controller.addListener(_onExternalControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ConfigCodeEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onExternalControllerChanged);
      widget.controller.addListener(_onExternalControllerChanged);
      _syncFromExternalText(widget.controller.text);
    }
    if (oldWidget.diagnostics != widget.diagnostics) {
      _codeController.forceRepaint();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onExternalControllerChanged);
    _codeController.removeListener(_onCodeChanged);
    _codeController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onExternalControllerChanged() {
    if (_syncingToExternal) return;
    _syncFromExternalText(widget.controller.text);
  }

  void _syncFromExternalText(String nextText) {
    if (nextText == _lastText) return;
    _syncingFromExternal = true;
    try {
      _lastText = nextText;
      _codeController.text = nextText;
      _completions = null;
      _updateCursorMetrics();
    } finally {
      _syncingFromExternal = false;
    }
    if (mounted) setState(() {});
  }

  void _onCodeChanged() {
    final prevLine = _cursorLine;
    final prevCol = _cursorColumn;
    _updateCursorMetrics();

    if (_syncingFromExternal) return;

    final currentText = _codeController.text;
    final textChanged = currentText != _lastText;
    if (textChanged) {
      _lastText = currentText;
      _syncingToExternal = true;
      try {
        widget.controller.value = TextEditingValue(
          text: currentText,
          selection: TextSelection.collapsed(offset: currentText.length),
        );
      } finally {
        _syncingToExternal = false;
      }
      widget.onUserEdited?.call();
      if (_completions != null) {
        setState(() => _completions = null);
      } else {
        setState(() {});
      }
    } else if (prevLine != _cursorLine || prevCol != _cursorColumn) {
      setState(() {});
    }
  }

  void _updateCursorMetrics() {
    final sel = _codeController.selection;
    _cursorLine = (sel.extentIndex + 1).clamp(1, _codeController.lineCount);
    final lineText = _codeController.codeLines[sel.extentIndex].text;
    _cursorColumn = (sel.extentOffset + 1).clamp(1, lineText.length + 1);
  }

  TextSpan _buildLineSpan({
    required BuildContext context,
    required int index,
    required CodeLine codeLine,
    required TextSpan textSpan,
    required TextStyle style,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return applyLineDiagnosticSpans(
      root: textSpan,
      baseStyle: style,
      oneBasedLine: index + 1,
      diagnostics: widget.diagnostics,
      scheme: scheme,
    );
  }

  void _jumpToDiagnostic(ConfigDiagnostic diagnostic) {
    final maxLineIdx = (_codeController.lineCount - 1).clamp(0, 1 << 30);
    final lineIdx = (diagnostic.line - 1).clamp(0, maxLineIdx);
    final lineLen = _codeController.codeLines[lineIdx].length;
    final colIdx = (diagnostic.column - 1).clamp(0, lineLen);
    _codeController.selection = CodeLineSelection.collapsed(
      index: lineIdx,
      offset: colIdx,
    );
    _codeController.makePositionCenterIfInvisible(
      CodeLinePosition(index: lineIdx, offset: colIdx),
    );
    _focusNode.requestFocus();
  }

  Future<void> _triggerComplete() async {
    final callback = widget.onRequestComplete;
    if (callback == null || widget.readOnly || _loadingComplete) return;
    setState(() => _loadingComplete = true);
    try {
      final items = await callback(
        _cursorLine,
        _cursorColumn,
        _codeController.text,
      );
      if (!mounted) return;
      if (items.isEmpty) {
        setState(() {
          _loadingComplete = false;
          _completions = null;
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context).configEditorNoCompletions,
              ),
            ),
          );
        return;
      }
      setState(() {
        _loadingComplete = false;
        _completions = items;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() => _loadingComplete = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(
          content: Text(userFacingDetail(AppLocalizations.of(context), '$err')),
        ));
    }
  }

  void _insertCompletion(EditorCompletionItem item) {
    if (widget.readOnly) return;
    final sel = _codeController.selection;
    final lineIdx = sel.extentIndex;
    final lineText = _codeController.codeLines[lineIdx].text;
    final cursorOffset = sel.extentOffset.clamp(0, lineText.length);
    final prefix = lineText.substring(0, cursorOffset);
    final replaceLen = computeCompletionPrefixLength(prefix, item.insert);
    final replaceSelection = CodeLineSelection(
      baseIndex: lineIdx,
      baseOffset: (cursorOffset - replaceLen).clamp(0, lineText.length),
      extentIndex: lineIdx,
      extentOffset: cursorOffset,
    );
    _codeController.runRevocableOp(() {
      _codeController.replaceSelection(item.insert, replaceSelection);
    });
    setState(() => _completions = null);
    _focusNode.requestFocus();
  }

  Future<void> _triggerHover() async {
    final callback = widget.onRequestHover;
    if (callback == null || _loadingHover) return;
    setState(() => _loadingHover = true);
    try {
      final info = await callback(
        _cursorLine,
        _cursorColumn,
        _codeController.text,
      );
      if (!mounted) return;
      setState(() => _loadingHover = false);
      if (info == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).configEditorNoHover),
            ),
          );
        return;
      }
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => _HoverDocsSheet(info: info),
      );
    } catch (err) {
      if (!mounted) return;
      setState(() => _loadingHover = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(
          content: Text(userFacingDetail(AppLocalizations.of(context), '$err')),
        ));
    }
  }

  void _showFormatInfo() {
    widget.onRequestDiagnostics?.call();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).configEditorFormatOnSaveNote,
          ),
        ),
      );
  }

  String _syntaxLabel(AppLocalizations l10n) => switch (_language) {
    ConfigEditorLanguage.lua => l10n.configEditorSyntaxLua,
    ConfigEditorLanguage.ini => l10n.configEditorSyntaxIni,
    ConfigEditorLanguage.diff => l10n.configEditorSyntaxDiff,
    ConfigEditorLanguage.portage => l10n.configEditorSyntaxPortage,
    ConfigEditorLanguage.plain => l10n.configEditorSyntaxPlain,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final diagnostics = widget.diagnostics;
    final errorCount = diagnostics
        .where((d) => d.severity == ConfigDiagnosticSeverity.error)
        .length;
    final warningCount = diagnostics.length - errorCount;

    final diagByLine = <int, ConfigDiagnosticSeverity>{};
    for (final d in diagnostics) {
      final prev = diagByLine[d.line];
      if (prev == null || d.severity == ConfigDiagnosticSeverity.error) {
        diagByLine[d.line] = d.severity;
      }
    }

    final highlightTheme = buildConfigHighlightTheme(
      language: _language,
      scheme: scheme,
      brightness: theme.brightness,
    );

    final editorSurface = theme.brightness == Brightness.dark
        ? scheme.surfaceContainerLowest
        : scheme.surface;

    final completionItems = _completions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _EditorToolbar(
          readOnly: widget.readOnly,
          canUndo: !widget.readOnly && _codeController.canUndo,
          canRedo: !widget.readOnly && _codeController.canRedo,
          wordWrap: _wordWrap,
          isLua: _language == ConfigEditorLanguage.lua,
          loadingComplete: _loadingComplete,
          loadingHover: _loadingHover,
          onUndo: () => _codeController.undo(),
          onRedo: () => _codeController.redo(),
          onToggleWrap: () => setState(() => _wordWrap = !_wordWrap),
          onComplete: widget.onRequestComplete == null
              ? null
              : _triggerComplete,
          onHover: widget.onRequestHover == null ? null : _triggerHover,
          onCheck: widget.onRequestDiagnostics,
          onFormatInfo: _showFormatInfo,
        ),
        const SizedBox(height: 6),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: editorSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: errorCount > 0
                    ? scheme.error.withValues(alpha: 0.6)
                    : scheme.outlineVariant,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: <Widget>[
                  CodeEditor(
                    key: AppKeys.configCodeEditor,
                    controller: _codeController,
                    focusNode: _focusNode,
                    readOnly: widget.readOnly,
                    showCursorWhenReadOnly: true,
                    wordWrap: _wordWrap,
                    autocompleteSymbols: _language == ConfigEditorLanguage.lua,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    style: CodeEditorStyle(
                      fontSize: 13.5,
                      fontHeight: 1.5,
                      fontFamily: 'monospace',
                      textColor: scheme.onSurface,
                      backgroundColor: editorSurface,
                      cursorColor: scheme.primary,
                      selectionColor: scheme.primaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      cursorLineColor: scheme.surfaceContainerHighest
                          .withValues(alpha: 0.45),
                      codeTheme: highlightTheme,
                    ),
                    indicatorBuilder:
                        (
                          context,
                          editingController,
                          chunkController,
                          notifier,
                        ) => _DiagnosticGutter(
                          controller: editingController,
                          notifier: notifier,
                          diagByLine: diagByLine,
                          scheme: scheme,
                        ),
                    leadingDivider: VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  if (completionItems != null)
                    Positioned(
                      top: 8,
                      left: 12,
                      right: 12,
                      child: _AutocompletePopup(
                        items: completionItems,
                        onSelect: _insertCompletion,
                        onClose: () => setState(() => _completions = null),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        _EditorStatusBar(
          cursorLine: _cursorLine,
          cursorColumn: _cursorColumn,
          syntaxLabel: _syntaxLabel(l10n),
          errorCount: errorCount,
          warningCount: warningCount,
          diagnosticsExpanded: _diagnosticsExpanded,
          onToggleDiagnostics: diagnostics.isEmpty
              ? null
              : () => setState(
                  () => _diagnosticsExpanded = !_diagnosticsExpanded,
                ),
        ),
        if (diagnostics.isNotEmpty &&
            (_diagnosticsExpanded || errorCount > 0)) ...<Widget>[
          const SizedBox(height: 6),
          _DiagnosticsPanel(
            diagnostics: diagnostics,
            onTapDiagnostic: _jumpToDiagnostic,
          ),
        ],
      ],
    );
  }
}

class _EditorToolbar extends StatelessWidget {
  const _EditorToolbar({
    required this.readOnly,
    required this.canUndo,
    required this.canRedo,
    required this.wordWrap,
    required this.isLua,
    required this.loadingComplete,
    required this.loadingHover,
    required this.onUndo,
    required this.onRedo,
    required this.onToggleWrap,
    required this.onComplete,
    required this.onHover,
    required this.onCheck,
    required this.onFormatInfo,
  });

  final bool readOnly;
  final bool canUndo;
  final bool canRedo;
  final bool wordWrap;
  final bool isLua;
  final bool loadingComplete;
  final bool loadingHover;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onToggleWrap;
  final VoidCallback? onComplete;
  final VoidCallback? onHover;
  final VoidCallback? onCheck;
  final VoidCallback onFormatInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(10),
      child: HorizontalScrollStrip(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Row(
          children: <Widget>[
            IconButton(
              key: AppKeys.configEditorUndo,
              tooltip: l10n.configEditorUndo,
              onPressed: canUndo ? onUndo : null,
              icon: const Icon(Icons.undo, size: 20),
              visualDensity: VisualDensity.compact,
            ),
            IconButton(
              key: AppKeys.configEditorRedo,
              tooltip: l10n.configEditorRedo,
              onPressed: canRedo ? onRedo : null,
              icon: const Icon(Icons.redo, size: 20),
              visualDensity: VisualDensity.compact,
            ),
            const SizedBox(width: 4),
            FilterChip(
              key: AppKeys.configEditorWrapToggle,
              selected: wordWrap,
              onSelected: (_) => onToggleWrap(),
              label: Text(l10n.configEditorWrap),
              avatar: const Icon(Icons.wrap_text, size: 16),
              visualDensity: VisualDensity.compact,
            ),
            if (!readOnly && onComplete != null) ...<Widget>[
              const SizedBox(width: 6),
              ActionChip(
                key: AppKeys.configEditorComplete,
                onPressed: loadingComplete ? null : onComplete,
                label: Text(l10n.configEditorComplete),
                avatar: loadingComplete
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_outlined, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
            if (onHover != null) ...<Widget>[
              const SizedBox(width: 6),
              ActionChip(
                key: AppKeys.configEditorHover,
                onPressed: loadingHover ? null : onHover,
                label: Text(l10n.configEditorDocs),
                avatar: loadingHover
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.menu_book_outlined, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
            if (onCheck != null) ...<Widget>[
              const SizedBox(width: 6),
              ActionChip(
                key: AppKeys.configEditorCheck,
                onPressed: onCheck,
                label: Text(l10n.configEditorCheck),
                avatar: const Icon(Icons.fact_check_outlined, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
            if (isLua && !readOnly) ...<Widget>[
              const SizedBox(width: 6),
              ActionChip(
                key: AppKeys.configEditorFormatInfo,
                onPressed: onFormatInfo,
                label: Text(l10n.configEditorFormatOnSave),
                avatar: const Icon(Icons.format_align_left, size: 16),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiagnosticGutter extends StatelessWidget {
  const _DiagnosticGutter({
    required this.controller,
    required this.notifier,
    required this.diagByLine,
    required this.scheme,
  });

  final CodeLineEditingController controller;
  final CodeIndicatorValueNotifier notifier;
  final Map<int, ConfigDiagnosticSeverity> diagByLine;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: scheme.surfaceContainerLow.withValues(alpha: 0.7),
      child: Padding(
        padding: const EdgeInsets.only(left: 6, right: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DefaultCodeLineNumber(
              controller: controller,
              notifier: notifier,
              minNumberCount: 3,
              textStyle: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
              focusedTextStyle: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            if (diagByLine.isNotEmpty) ...<Widget>[
              const SizedBox(width: 3),
              SizedBox(
                width: 8,
                child: ValueListenableBuilder<CodeIndicatorValue?>(
                  valueListenable: notifier,
                  builder: (context, value, _) {
                    if (value == null) return const SizedBox.shrink();
                    return CustomPaint(
                      painter: _DiagnosticDotPainter(
                        indicator: value,
                        diagByLine: diagByLine,
                        errorColor: scheme.error,
                        warningColor: scheme.tertiary,
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DiagnosticDotPainter extends CustomPainter {
  const _DiagnosticDotPainter({
    required this.indicator,
    required this.diagByLine,
    required this.errorColor,
    required this.warningColor,
  });

  final CodeIndicatorValue indicator;
  final Map<int, ConfigDiagnosticSeverity> diagByLine;
  final Color errorColor;
  final Color warningColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in indicator.paragraphs) {
      final sev = diagByLine[p.index + 1];
      if (sev == null) continue;
      paint.color = sev == ConfigDiagnosticSeverity.error
          ? errorColor
          : warningColor;
      final cy = p.offset.dy + p.preferredLineHeight / 2;
      canvas.drawCircle(Offset(size.width / 2, cy), 3.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiagnosticDotPainter oldDelegate) =>
      oldDelegate.indicator != indicator ||
      oldDelegate.diagByLine != diagByLine ||
      oldDelegate.errorColor != errorColor ||
      oldDelegate.warningColor != warningColor;
}

class _AutocompletePopup extends StatelessWidget {
  const _AutocompletePopup({
    required this.items,
    required this.onSelect,
    required this.onClose,
  });

  final List<EditorCompletionItem> items;
  final ValueChanged<EditorCompletionItem> onSelect;
  final VoidCallback onClose;

  IconData _kindIcon(String kind) => switch (kind) {
    'variable' => Icons.tune,
    'hook' => Icons.webhook_outlined,
    'api' => Icons.functions,
    'enum' => Icons.list_alt_outlined,
    'atom' => Icons.inventory_2_outlined,
    _ => Icons.code,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: AppKeys.configEditorAutocompletePopup,
      elevation: 6,
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 220),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 4, top: 4),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context).configEditorComplete,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context).configClose,
                    icon: const Icon(Icons.close, size: 18),
                    visualDensity: VisualDensity.compact,
                    onPressed: onClose,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      _kindIcon(item.kind),
                      size: 18,
                      color: scheme.primary,
                    ),
                    title: Text(
                      item.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                    subtitle: Text(
                      item.detailI18n,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: Text(
                      item.kind,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    onTap: () => onSelect(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoverDocsSheet extends StatelessWidget {
  const _HoverDocsSheet({required this.info});

  final EditorHoverInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      key: AppKeys.configEditorHoverSheet,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    info.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Chip(
                  label: Text(humanizeIdentifier(info.kind)),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              configMessageLabel(l10n, info.descriptionI18n),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (info.valueType != null ||
                info.defaultValue != null) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  if (info.valueType != null)
                    Chip(
                      avatar: const Icon(Icons.data_object, size: 16),
                      label: Text(
                        '${l10n.configEditorHoverType}: ${info.valueType}',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  if (info.defaultValue != null)
                    Chip(
                      avatar: const Icon(Icons.restart_alt, size: 16),
                      label: Text(
                        '${l10n.configEditorHoverDefault}: ${info.defaultValue}',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (info.invariants.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                l10n.configEditorHoverInvariants,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  for (final inv in info.invariants)
                    Chip(
                      label: Text(
                        inv,
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditorStatusBar extends StatelessWidget {
  const _EditorStatusBar({
    required this.cursorLine,
    required this.cursorColumn,
    required this.syntaxLabel,
    required this.errorCount,
    required this.warningCount,
    required this.diagnosticsExpanded,
    required this.onToggleDiagnostics,
  });

  final int cursorLine;
  final int cursorColumn;
  final String syntaxLabel;
  final int errorCount;
  final int warningCount;
  final bool diagnosticsExpanded;
  final VoidCallback? onToggleDiagnostics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final statusColor = errorCount > 0
        ? scheme.error
        : warningCount > 0
        ? scheme.tertiary
        : scheme.primary;
    final statusIcon = errorCount > 0
        ? Icons.error_outline
        : warningCount > 0
        ? Icons.warning_amber_outlined
        : Icons.check_circle_outline;
    final parts = <String>[
      if (errorCount > 0) l10n.configEditorErrorCount(errorCount),
      if (warningCount > 0) l10n.configEditorWarningCount(warningCount),
    ];
    final statusText = parts.isEmpty
        ? l10n.configEditorNoDiagnostics
        : parts.join(' · ');

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            InkWell(
              onTap: onToggleDiagnostics,
              borderRadius: BorderRadius.circular(8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(statusIcon, size: 16, color: statusColor),
                  const SizedBox(width: 4),
                  Text(
                    statusText,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                  if (onToggleDiagnostics != null) ...<Widget>[
                    const SizedBox(width: 2),
                    Icon(
                      diagnosticsExpanded
                          ? Icons.expand_more
                          : Icons.expand_less,
                      size: 16,
                      color: statusColor,
                    ),
                  ],
                ],
              ),
            ),
            Text(
              l10n.configEditorCursorPos(cursorLine, cursorColumn),
              key: AppKeys.configEditorCursorPosition,
              style: theme.textTheme.labelSmall?.copyWith(
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            ),
            Text(
              syntaxLabel,
              key: AppKeys.configEditorSyntaxBadge,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagnosticsPanel extends StatelessWidget {
  const _DiagnosticsPanel({
    required this.diagnostics,
    required this.onTapDiagnostic,
  });

  final List<ConfigDiagnostic> diagnostics;
  final ValueChanged<ConfigDiagnostic> onTapDiagnostic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      key: AppKeys.configEditorDiagnosticsBanner,
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 132),
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount: diagnostics.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final d = diagnostics[index];
            final isError = d.severity == ConfigDiagnosticSeverity.error;
            final color = isError ? scheme.error : scheme.tertiary;
            return InkWell(
              onTap: () => onTapDiagnostic(d),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      isError
                          ? Icons.error_outline
                          : Icons.warning_amber_outlined,
                      size: 16,
                      color: color,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.diagPosition(d.line, d.column),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        configMessageLabel(l10n, d.messageI18n),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
