import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';
import 'package:re_highlight/languages/diff.dart';
import 'package:re_highlight/languages/ini.dart';
import 'package:re_highlight/languages/lua.dart';
import 'package:re_highlight/re_highlight.dart';
import 'package:re_highlight/styles/github-dark.dart';
import 'package:re_highlight/styles/github.dart';

import '../../data/getter_config_rpc.dart';

/// Syntax mode used by [ConfigCodeEditor].
enum ConfigEditorLanguage { lua, ini, diff, portage, plain }

const Set<String> _luaKinds = <String>{
  'make.conf',
  'make.globals',
  'make.defaults',
  'env',
  'bashrc',
  'env_hook',
  'postsync',
  'repo.postsync',
};

const Set<String> _portageKinds = <String>{
  'world',
  'world_sets',
  'set',
  'package.mask',
  'package.unmask',
  'package.accept_keywords',
  'package.use',
  'package.env',
  'package.license',
  'mirrors',
  'permissions',
};

/// Picks the appropriate syntax highlighter for a config file from its getter
/// `kind` and relative `path`, never forcing Lua highlighting onto non-Lua files.
ConfigEditorLanguage resolveConfigEditorLanguage({
  required String path,
  required String kind,
}) {
  final lowerPath = path.toLowerCase();
  if (_luaKinds.contains(kind) || lowerPath.endsWith('.lua')) {
    return ConfigEditorLanguage.lua;
  }
  if (kind == 'repos.conf' || lowerPath.endsWith('.conf')) {
    return ConfigEditorLanguage.ini;
  }
  if (kind == 'patch' ||
      lowerPath.endsWith('.patch') ||
      lowerPath.endsWith('.diff')) {
    return ConfigEditorLanguage.diff;
  }
  if (_portageKinds.contains(kind)) {
    return ConfigEditorLanguage.portage;
  }
  return ConfigEditorLanguage.plain;
}

/// Subtle Portage text-state highlight mode for `world`, `world_sets`,
/// `package.*`, `mirrors`, and `permissions`.
final Mode portageTextMode = Mode(
  name: 'Portage',
  disableAutodetect: true,
  contains: <Mode>[
    Mode(
      scope: 'meta',
      begin: r'#s*(?:pin-version|tags|note):',
      end: r'$',
      contains: <Mode>[Mode(scope: 'string', begin: r'S+', end: r'$')],
    ),
    Mode(scope: 'comment', begin: r'#', end: r'$'),
    Mode(scope: 'variable', match: r'@[A-Za-z0-9_.-]+'),
    Mode(scope: 'operator', match: r'(?:>=|<=|[=~<>])'),
    Mode(scope: 'keyword', match: r'(?:~prerelease|~beta|-**|-*|**)'),
  ],
);

/// Builds a Material 3-adapted [CodeHighlightTheme] for [language], or `null`
/// when plain text mode is selected.
CodeHighlightTheme? buildConfigHighlightTheme({
  required ConfigEditorLanguage language,
  required ColorScheme scheme,
  required Brightness brightness,
}) {
  final mode = switch (language) {
    ConfigEditorLanguage.lua => langLua,
    ConfigEditorLanguage.ini => langIni,
    ConfigEditorLanguage.diff => langDiff,
    ConfigEditorLanguage.portage => portageTextMode,
    ConfigEditorLanguage.plain => null,
  };
  if (mode == null) return null;

  final baseTheme = brightness == Brightness.dark
      ? githubDarkTheme
      : githubTheme;
  final adapted = <String, TextStyle>{
    ...baseTheme,
    'root': TextStyle(
      color: scheme.onSurface,
      backgroundColor: Colors.transparent,
    ),
    'comment': TextStyle(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.78),
      fontStyle: FontStyle.italic,
    ),
  };

  final key = language.name;
  return CodeHighlightTheme(
    languages: <String, CodeHighlightThemeMode>{
      key: CodeHighlightThemeMode(mode: mode),
    },
    theme: adapted,
  );
}

/// Applies subtle wavy underlines to diagnostic ranges within a single 1-based
/// line's [TextSpan].
TextSpan applyLineDiagnosticSpans({
  required TextSpan root,
  required TextStyle baseStyle,
  required int oneBasedLine,
  required List<ConfigDiagnostic> diagnostics,
  required ColorScheme scheme,
}) {
  if (diagnostics.isEmpty) return root;
  final lineDiags = <ConfigDiagnostic>[
    for (final d in diagnostics)
      if (oneBasedLine >= d.line &&
          oneBasedLine <= (d.endLine >= d.line ? d.endLine : d.line))
        d,
  ];
  if (lineDiags.isEmpty) return root;

  final fullText = root.toPlainText();
  if (fullText.isEmpty) return root;

  final severities = List<ConfigDiagnosticSeverity?>.filled(
    fullText.length,
    null,
  );
  for (final d in lineDiags) {
    final endLine = d.endLine >= d.line ? d.endLine : d.line;
    var start = oneBasedLine == d.line ? (d.column - 1) : 0;
    var end = oneBasedLine == endLine ? (d.endColumn - 1) : fullText.length;
    if (start < 0) start = 0;
    if (start >= fullText.length) start = fullText.length - 1;
    if (end <= start) end = (start + 1).clamp(1, fullText.length);
    if (end > fullText.length) end = fullText.length;
    for (var i = start; i < end; i++) {
      final existing = severities[i];
      if (existing == null || d.severity == ConfigDiagnosticSeverity.error) {
        severities[i] = d.severity;
      }
    }
  }

  final spans = <InlineSpan>[];
  var offset = 0;

  void visit(InlineSpan span, TextStyle inherited) {
    if (span is! TextSpan) {
      spans.add(span);
      return;
    }
    final effective = inherited.merge(span.style);
    final text = span.text;
    if (text != null && text.isNotEmpty) {
      var runStart = 0;
      var runSeverity = severities[offset];
      for (var i = 1; i <= text.length; i++) {
        final nextSeverity = i < text.length ? severities[offset + i] : null;
        if (i == text.length || nextSeverity != runSeverity) {
          final slice = text.substring(runStart, i);
          if (runSeverity == null) {
            spans.add(TextSpan(text: slice, style: effective));
          } else {
            final decoColor = runSeverity == ConfigDiagnosticSeverity.error
                ? scheme.error
                : scheme.tertiary;
            spans.add(
              TextSpan(
                text: slice,
                style: effective.copyWith(
                  decoration: TextDecoration.underline,
                  decorationStyle: TextDecorationStyle.wavy,
                  decorationColor: decoColor,
                  decorationThickness: 1.8,
                ),
              ),
            );
          }
          runStart = i;
          runSeverity = nextSeverity;
        }
      }
      offset += text.length;
    }
    final children = span.children;
    if (children != null) {
      for (final child in children) {
        visit(child, effective);
      }
    }
  }

  visit(root, baseStyle);
  return TextSpan(style: baseStyle, children: spans);
}
