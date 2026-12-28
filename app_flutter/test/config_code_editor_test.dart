import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/features/config/config_code_editor.dart';
import 'package:upgradeall/features/config/config_raw_file_page.dart';
import 'package:upgradeall/features/config/config_syntax.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeEditorRpc implements GetterRpcClient {
  _FakeEditorRpc({
    required this.initialBytes,
    this.kind = 'make.conf',
    this.mode = 'simple',
    this.readonly = false,
    this.formattedOnSave,
    this.writeThrowsConflict = false,
    this.diagnosticsForBytes,
    this.completionItems = const <Map<String, Object?>>[],
    this.hoverInfo,
  });

  String initialBytes;
  String kind;
  String mode;
  bool readonly;
  String? formattedOnSave;
  bool writeThrowsConflict;
  List<Map<String, Object?>> Function(String bytes)? diagnosticsForBytes;
  List<Map<String, Object?>> completionItems;
  Map<String, Object?>? hoverInfo;

  String currentHash = 'hash-1';
  int writeCount = 0;
  int diagnosticsCount = 0;
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'file.read':
        return <String, Object?>{
          'path': params['path'],
          'kind': kind,
          'mode': mode,
          'bytes': initialBytes,
          'base_hash': currentHash,
          'exists': true,
          'readonly': readonly,
          'hidden': false,
        };
      case 'file.write':
        writeCount++;
        if (writeThrowsConflict) {
          throw const GetterRpcException(
            code: -32002,
            message: 'config.conflict',
            data: <String, Object?>{'code': 'config.conflict'},
          );
        }
        final submitted = params['bytes'] as String? ?? '';
        final out = formattedOnSave ?? submitted;
        initialBytes = out;
        currentHash = 'hash-${writeCount + 1}';
        return <String, Object?>{
          'path': params['path'],
          'kind': kind,
          'mode': mode,
          'bytes': out,
          'base_hash': currentHash,
          'diagnostics': diagnosticsForBytes?.call(out) ?? const <Object?>[],
        };
      case 'editor.diagnostics':
        diagnosticsCount++;
        final bytes = params['bytes'] as String? ?? '';
        final diags =
            diagnosticsForBytes?.call(bytes) ?? const <Map<String, Object?>>[];
        final hasError = diags.any((d) => d['severity'] == 'error');
        return <String, Object?>{
          'path': params['path'],
          'kind': kind,
          'mode': mode,
          'valid': !hasError,
          'diagnostics': diags,
        };
      case 'editor.complete':
        return <String, Object?>{
          'path': params['path'],
          'kind': kind,
          'items': completionItems,
        };
      case 'editor.hover':
        return hoverInfo;
      default:
        throw GetterRpcException(code: -32601, message: 'unknown $method');
    }
  }
}

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: brightness,
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: child,
    );

void main() {
  test('resolveConfigEditorLanguage selects appropriate mode per file', () {
    expect(
      resolveConfigEditorLanguage(
        path: 'etc/portage/make.conf.lua',
        kind: 'make.conf',
      ),
      ConfigEditorLanguage.lua,
    );
    expect(
      resolveConfigEditorLanguage(
        path: 'etc/portage/bashrc.lua',
        kind: 'bashrc',
      ),
      ConfigEditorLanguage.lua,
    );
    expect(
      resolveConfigEditorLanguage(
        path: 'etc/portage/repos.conf/local.conf',
        kind: 'repos.conf',
      ),
      ConfigEditorLanguage.ini,
    );
    expect(
      resolveConfigEditorLanguage(
        path: 'etc/portage/patches/app/pkg/fix.patch',
        kind: 'patch',
      ),
      ConfigEditorLanguage.diff,
    );
    expect(
      resolveConfigEditorLanguage(path: 'var/lib/portage/world', kind: 'world'),
      ConfigEditorLanguage.portage,
    );
    expect(
      resolveConfigEditorLanguage(
        path: 'etc/portage/package.mask/local',
        kind: 'package.mask',
      ),
      ConfigEditorLanguage.portage,
    );
    expect(
      resolveConfigEditorLanguage(path: 'notes/readme.txt', kind: 'unknown'),
      ConfigEditorLanguage.plain,
    );
  });

  test('computeCompletionPrefixLength handles prefixes and symbols', () {
    expect(computeCompletionPrefixLength('FEAT', 'FEATURES = '), 4);
    expect(computeCompletionPrefixLength('  ctx:l', 'ctx:log(msg)'), 5);
    expect(computeCompletionPrefixLength('FEATURES = "-t', '-test'), 2);
    expect(computeCompletionPrefixLength('@ba', '@base'), 3);
    expect(computeCompletionPrefixLength('MAKEOPTS = ', '-j8'), 0);
  });

  testWidgets(
    'ConfigRawFilePage mounts re_editor with Lua syntax and line numbers',
    (tester) async {
      final rpc = _FakeEditorRpc(
        initialBytes: 'MAKEOPTS = "-j4"\nFEATURES = "userpriv"\n',
      );
      await tester.pumpWidget(
        _wrap(
          ConfigRawFilePage(
            client: GetterConfigRpcClient(rpc),
            path: 'etc/portage/make.conf.lua',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.configCodeEditor), findsOneWidget);
      expect(find.byType(DefaultCodeLineNumber), findsOneWidget);
      expect(find.text('Script'), findsOneWidget);
      expect(find.text('No issues'), findsOneWidget);
      expect(find.byKey(AppKeys.configEditorFormatInfo), findsOneWidget);
      expect(find.byKey(AppKeys.configRawSaveButton), findsOneWidget);
    },
  );

  testWidgets('non-Lua files use Portage/INI modes without Lua highlighting', (
    tester,
  ) async {
    final worldRpc = _FakeEditorRpc(
      initialBytes: '# pin-version: 1.0\napp/example\n',
      kind: 'world',
      mode: 'simple',
    );
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(worldRpc),
          path: 'var/lib/portage/world',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configCodeEditor), findsOneWidget);
    expect(find.text('App list'), findsOneWidget);
    expect(find.byKey(AppKeys.configEditorFormatInfo), findsNothing);

    final reposRpc = _FakeEditorRpc(
      initialBytes: '[local]\nauto-sync = yes\n',
      kind: 'repos.conf',
      mode: 'simple',
    );
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(reposRpc),
          path: 'etc/portage/repos.conf/local.conf',
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings file'), findsOneWidget);
  });

  testWidgets('read-only files show lock badge and disable editing/Save', (
    tester,
  ) async {
    final rpc = _FakeEditorRpc(
      initialBytes: 'USE_ORDER = "env:pkg:conf"\n',
      kind: 'make.globals',
      mode: 'advanced',
      readonly: true,
    );
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(rpc),
          path: 'etc/portage/make.globals.lua',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Read-only'), findsOneWidget);
    expect(find.byKey(AppKeys.configRawSaveButton), findsNothing);
    expect(find.byKey(AppKeys.configEditorComplete), findsNothing);
    final editor = tester.widget<CodeEditor>(
      find.byKey(AppKeys.configCodeEditor),
    );
    expect(editor.readOnly, isTrue);
  });

  testWidgets(
    'debounced editor.diagnostics updates status bar and banner on edit',
    (tester) async {
      final rpc = _FakeEditorRpc(
        initialBytes: 'MAKEOPTS = "-j4"\n',
        diagnosticsForBytes: (bytes) => bytes.contains('broken')
            ? <Map<String, Object?>>[
                <String, Object?>{
                  'line': 1,
                  'column': 1,
                  'end_line': 1,
                  'end_column': 7,
                  'severity': 'error',
                  'message_i18n': 'config.syntax_error',
                },
              ]
            : const <Map<String, Object?>>[],
      );
      await tester.pumpWidget(
        _wrap(
          ConfigRawFilePage(
            client: GetterConfigRpcClient(rpc),
            path: 'etc/portage/make.conf.lua',
            diagnosticsDebounce: const Duration(milliseconds: 50),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.configEditorDiagnosticsBanner), findsNothing);

      final editor = tester.widget<CodeEditor>(
        find.byKey(AppKeys.configCodeEditor),
      );
      editor.controller!.text = 'broken syntax\n';
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();

      expect(rpc.diagnosticsCount, greaterThanOrEqualTo(2));
      expect(find.text('1 error'), findsOneWidget);
      expect(find.byKey(AppKeys.configEditorDiagnosticsBanner), findsOneWidget);
      expect(
        find.text('There is a writing mistake in this file.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('autocomplete popup triggers editor.complete and inserts item', (
    tester,
  ) async {
    final rpc = _FakeEditorRpc(
      initialBytes: 'FEAT',
      completionItems: <Map<String, Object?>>[
        <String, Object?>{
          'label': 'FEATURES',
          'kind': 'variable',
          'detail_i18n': 'config.features.description',
          'insert': 'FEATURES = ',
        },
      ],
    );
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(rpc),
          path: 'etc/portage/make.conf.lua',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final editor = tester.widget<CodeEditor>(
      find.byKey(AppKeys.configCodeEditor),
    );
    editor.controller!.selection = const CodeLineSelection.collapsed(
      index: 0,
      offset: 4,
    );
    await tester.pump();

    await tester.tap(find.byKey(AppKeys.configEditorComplete));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configEditorAutocompletePopup), findsOneWidget);
    expect(find.text('FEATURES'), findsOneWidget);

    await tester.tap(find.text('FEATURES'));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configEditorAutocompletePopup), findsNothing);
    expect(editor.controller!.text, 'FEATURES = ');
    expect(rpc.calls.any((c) => c.$1 == 'editor.complete'), isTrue);
  });

  testWidgets('hover docs sheet displays editor.hover metadata', (
    tester,
  ) async {
    final rpc = _FakeEditorRpc(
      initialBytes: 'FEATURES = "userpriv"\n',
      hoverInfo: <String, Object?>{
        'title': 'FEATURES',
        'description_i18n': 'config.features.description',
        'kind': 'variable',
        'value_type': 'incremental_list',
        'default': 'userpriv',
        'invariants': <String>['C7'],
      },
    );
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(rpc),
          path: 'etc/portage/make.conf.lua',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.configEditorHover));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configEditorHoverSheet), findsOneWidget);
    expect(find.text('FEATURES'), findsOneWidget);
    expect(
      find.text(
        'Extra options that change how installs and builds run.',
      ),
      findsOneWidget,
    );
    expect(find.text('Type: incremental_list'), findsOneWidget);
    expect(find.text('Default: userpriv'), findsOneWidget);
    expect(find.text('C7'), findsOneWidget);
  });

  testWidgets('hover shows snackbar when token has no docs', (tester) async {
    final rpc = _FakeEditorRpc(initialBytes: '-- comment\n', hoverInfo: null);
    await tester.pumpWidget(
      _wrap(
        ConfigRawFilePage(
          client: GetterConfigRpcClient(rpc),
          path: 'etc/portage/make.conf.lua',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppKeys.configEditorHover));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configEditorHoverSheet), findsNothing);
    expect(find.text('No description for this spot.'), findsOneWidget);
  });

  testWidgets(
    'Save updates buffer and base_hash with formatted bytes returned by getter',
    (tester) async {
      final rpc = _FakeEditorRpc(
        initialBytes: "MAKEOPTS='-j4'\n",
        formattedOnSave: 'MAKEOPTS = "-j8"\n',
      );
      await tester.pumpWidget(
        _wrap(
          ConfigRawFilePage(
            client: GetterConfigRpcClient(rpc),
            path: 'etc/portage/make.conf.lua',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tapping Format (U8) validates in memory without mutating buffer or saving.
      await tester.tap(find.byKey(AppKeys.configEditorFormatInfo));
      await tester.pumpAndSettle();
      expect(rpc.writeCount, 0);
      final editor = tester.widget<CodeEditor>(
        find.byKey(AppKeys.configCodeEditor),
      );
      expect(editor.controller!.text, "MAKEOPTS='-j4'\n");

      // Edit and Save: getter formats canonically and updates base_hash.
      editor.controller!.text = "MAKEOPTS='-j8'\n";
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.configRawSaveButton));
      await tester.pumpAndSettle();

      expect(rpc.writeCount, 1);
      expect(editor.controller!.text, 'MAKEOPTS = "-j8"\n');
      expect(
        find.text('Saved and formatted etc/portage/make.conf.lua'),
        findsOneWidget,
      );

      // Next save sends the updated base_hash (hash-2).
      editor.controller!.text = 'MAKEOPTS = "-j16"\n';
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.configRawSaveButton));
      await tester.pumpAndSettle();

      final lastWrite = rpc.calls.lastWhere((c) => c.$1 == 'file.write');
      expect(lastWrite.$2['base_hash'], 'hash-2');
    },
  );

  testWidgets(
    'Save conflict (-32002) shows conflict banner and keeps buffer intact',
    (tester) async {
      final rpc = _FakeEditorRpc(
        initialBytes: 'MAKEOPTS = "-j4"\n',
        writeThrowsConflict: true,
      );
      await tester.pumpWidget(
        _wrap(
          ConfigRawFilePage(
            client: GetterConfigRpcClient(rpc),
            path: 'etc/portage/make.conf.lua',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final editor = tester.widget<CodeEditor>(
        find.byKey(AppKeys.configCodeEditor),
      );
      editor.controller!.text = 'MAKEOPTS = "-j8"\n';
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.configRawSaveButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.configConflictBanner), findsOneWidget);
      expect(editor.controller!.text, 'MAKEOPTS = "-j8"\n');
      await tester.tap(find.byKey(AppKeys.configReloadButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.configConflictBanner), findsNothing);
      expect(editor.controller!.text, 'MAKEOPTS = "-j4"\n');
    },
  );
}
