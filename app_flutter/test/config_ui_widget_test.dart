import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app.dart';
import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/app/services.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/dev/demo_getter_adapter.dart';
import 'package:upgradeall/features/config/config_entries_page.dart';
import 'package:upgradeall/features/config/config_overview_page.dart';
import 'package:upgradeall/features/config/config_raw_file_page.dart';
import 'package:upgradeall/features/config/hooks_page.dart';
import 'package:upgradeall/features/config/repo_sync_sheet.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeConfigRpc implements GetterRpcClient {
  _FakeConfigRpc({
    this.makeConfMode = 'simple',
    this.makeOptsRaw = '-j4',
    this.makeOptsJobs = 4,
    this.writeThrowsConflict = false,
  });

  String makeConfMode;
  String makeOptsRaw;
  int makeOptsJobs;
  bool writeThrowsConflict;
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  String rawBytes = 'MAKEOPTS = "-j4"\n';
  String rawHash = 'hash-1';
  bool hookFileEnabled = true;
  bool hookFnEnabled = true;
  List<String> entryTags = <String>['favorite'];
  String entryNote = 'keep me';

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'config.schema':
        return <String, Object?>{
          'version': 1,
          'variables': <Object?>[
            <String, Object?>{
              'name': 'ACCEPT_KEYWORDS',
              'type': 'incremental_list',
              'item': <String, Object?>{
                'type': 'enum',
                'values': <String>['stable', '~beta'],
              },
              'widget': 'chips',
            },
            <String, Object?>{
              'name': 'FEATURES',
              'type': 'incremental_list',
              'item': <String, Object?>{
                'type': 'enum',
                'values': <String>['userpriv', 'parallel-fetch'],
              },
              'locked_on': <String>['userpriv'],
              'widget': 'chips',
            },
            <String, Object?>{
              'name': 'MAKEOPTS',
              'type': 'string',
              'widget': 'slider',
              'range': <String, Object?>{'min': 1, 'max': 16, 'maps': '-j{n}'},
              'preserve_out_of_range': true,
            },
          ],
          'readonly_variables': <Object?>[],
          'files': <Object?>[],
          'hooks': <Object?>[],
        };
      case 'config.classify':
        return <String, Object?>{
          'files': <Object?>[
            <String, Object?>{
              'path': 'etc/portage/make.conf.lua',
              'kind': 'make.conf',
              'mode': makeConfMode,
              'exists': true,
              'readonly': false,
              'hidden': false,
              'reasons': makeConfMode == 'advanced'
                  ? <Object?>[
                      <String, Object?>{
                        'line': 3,
                        'column': 1,
                        'message_i18n': 'config.non_template_stmt',
                      },
                    ]
                  : <Object?>[],
            },
          ],
        };
      case 'config.get':
        return <String, Object?>{
          'values': <String, Object?>{
            'ACCEPT_KEYWORDS': <String, Object?>{
              'raw': 'stable',
              'tokens': <String>['stable'],
            },
            'ACCEPT_LICENSE': <String, Object?>{
              'raw': '*',
              'tokens': <String>['*'],
            },
            'FEATURES': <String, Object?>{
              'raw': 'userpriv',
              'tokens': <String>['userpriv'],
            },
            'USE': <String, Object?>{'raw': '', 'tokens': <String>[]},
            'USE_ORDER': 'env:pkg:conf',
            'DISTDIR_RAW': 'var/cache/distfiles',
            'PORTAGE_TMPDIR_RAW': 'var/tmp/portage',
            'PORTAGE_LOGDIR_RAW': 'var/log/portage',
            'GENTOO_MIRRORS': <String>[],
            'MAKEOPTS': <String, Object?>{
              'raw': makeOptsRaw,
              'parallel_jobs': makeOptsJobs,
              'effective_jobs': makeOptsJobs,
            },
            'EMERGE_DEFAULT_OPTS': '',
            'http_proxy': null,
            'https_proxy': null,
          },
        };
      case 'file.read':
        return <String, Object?>{
          'path': params['path'],
          'kind': 'make.conf',
          'mode': makeConfMode,
          'bytes': rawBytes,
          'base_hash': rawHash,
          'exists': true,
          'readonly': false,
          'hidden': false,
        };
      case 'file.write':
        if (writeThrowsConflict) {
          throw const GetterRpcException(
            code: -32002,
            message: 'config.conflict',
            data: <String, Object?>{'code': 'config.conflict'},
          );
        }
        rawBytes = params['bytes'] as String;
        rawHash = 'hash-2';
        return <String, Object?>{
          'path': params['path'],
          'kind': 'make.conf',
          'mode': makeConfMode,
          'bytes': rawBytes,
          'base_hash': rawHash,
          'diagnostics': <Object?>[],
        };
      case 'config.set':
        return <String, Object?>{
          'path': 'etc/portage/make.conf.lua',
          'kind': 'make.conf',
          'mode': 'simple',
          'name': params['name'],
          'bytes': rawBytes,
          'base_hash': 'hash-2',
          'diagnostics': <Object?>[],
        };
      case 'hooks.list':
        return <String, Object?>{
          'exposed_phases': <String>['postsync'],
          'files': <Object?>[
            <String, Object?>{
              'file': hookFileEnabled
                  ? 'etc/portage/postsync.d/10-demo.lua'
                  : 'etc/portage/postsync.d/.10-demo.lua',
              'path': hookFileEnabled
                  ? 'etc/portage/postsync.d/10-demo.lua'
                  : 'etc/portage/postsync.d/.10-demo.lua',
              'kind': 'postsync',
              'mode': 'advanced',
              'enabled': hookFileEnabled,
              'hidden': !hookFileEnabled,
              'base_hash': 'hk-1',
              'valid': true,
              'diagnostics': <Object?>[],
              'functions': <Object?>[
                <String, Object?>{
                  'name': 'postsync',
                  'phase': 'postsync',
                  'file': 'etc/portage/postsync.d/10-demo.lua',
                  'line': 1,
                  'enabled': hookFileEnabled && hookFnEnabled,
                  'file_enabled': hookFileEnabled,
                  'function_enabled': hookFnEnabled,
                  'may_abort': true,
                  'status': 'exposed',
                },
              ],
            },
          ],
          'functions': <Object?>[],
        };
      case 'hooks.set_enabled':
        final enabled = params['enabled'] as bool;
        if (params['function'] == null) {
          hookFileEnabled = enabled;
        } else {
          hookFnEnabled = enabled;
        }
        return <String, Object?>{
          'file': params['file'],
          'previous_file': params['file'],
          'function': params['function'],
          'enabled': enabled,
          'file_enabled': hookFileEnabled,
          'function_enabled': params['function'] == null ? null : hookFnEnabled,
          'mode': 'advanced',
          'base_hash': 'hk-2',
          'diagnostics': <Object?>[],
        };
      case 'config.list_entries':
        final file = params['file'] as String;
        return <String, Object?>{
          'file': file,
          'path': file == 'world'
              ? 'var/lib/portage/world'
              : 'etc/portage/$file',
          'kind': file,
          'mode': 'simple',
          'exists': true,
          'readonly': false,
          'base_hash': 'w-1',
          'entries': <Object?>[
            <String, Object?>{
              'kind': 'atom',
              'line': 1,
              'atom': 'app/example',
              'raw': 'app/example',
              'version': '2.0.0',
              'pin_version': '1.9.0',
              'tags': entryTags,
              'favorite': entryTags.contains('favorite'),
              'note': entryNote,
              'notes': entryNote.isEmpty ? <String>[] : <String>[entryNote],
            },
          ],
        };
      case 'tags.set':
        entryTags = (params['tags'] as List).cast<String>();
        return <String, Object?>{
          'file': params['file'],
          'path': 'var/lib/portage/world',
          'line': params['line'],
          'tags': entryTags,
          'mode': 'simple',
          'base_hash': 'w-2',
        };
      case 'notes.set':
        entryNote = params['text'] as String;
        return <String, Object?>{
          'file': params['file'],
          'path': 'var/lib/portage/world',
          'line': params['line'],
          'text': entryNote,
          'notes': entryNote.isEmpty ? <String>[] : <String>[entryNote],
          'mode': 'simple',
          'base_hash': 'w-3',
        };
      case 'repo.sync':
        return <String, Object?>{
          'repo_results': <Object?>[
            <String, Object?>{
              'repo': 'main',
              'status': 'synced',
              'changed': true,
              'post_rev': 'deadbeef',
            },
            <String, Object?>{
              'repo': 'broken',
              'status': 'failed',
              'code': 'git_failed',
              'error': 'timeout',
            },
          ],
          'changed_repos': <String>['main'],
          'sync_hooks': <String, Object?>{'executed': false},
        };
    }
    throw StateError('Unhandled RPC: $method');
  }
}

Widget _wrap(Widget home) => MaterialApp(
  localizationsDelegates: <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  testWidgets(
    'simple make.conf shows controls and preserves MAKEOPTS -j32 (U7)',
    (tester) async {
      final rpc = _FakeConfigRpc(
        makeConfMode: 'simple',
        makeOptsRaw: '-j32',
        makeOptsJobs: 32,
      );
      await tester.pumpWidget(
        _wrap(ConfigOverviewPage(client: GetterConfigRpcClient(rpc))),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.configSimpleControls), findsOneWidget);
      expect(find.byKey(AppKeys.configAdvancedCard), findsNothing);
      expect(find.byKey(AppKeys.configMakeOptsValue), findsOneWidget);
      expect(find.textContaining('-j32'), findsWidgets);
      expect(find.byKey(AppKeys.configMakeOptsPreservedNotice), findsOneWidget);
      // U7: rendering an out-of-range value must never truncate or write it back.
      expect(rpc.calls.where((c) => c.$1 == 'config.set'), isEmpty);
    },
  );

  testWidgets('advanced make.conf hides simple controls and opens raw editor', (
    tester,
  ) async {
    final rpc = _FakeConfigRpc(makeConfMode: 'advanced');
    await tester.pumpWidget(
      _wrap(ConfigOverviewPage(client: GetterConfigRpcClient(rpc))),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configSimpleControls), findsNothing);
    expect(find.byKey(AppKeys.configAdvancedCard), findsOneWidget);

    await tester.tap(find.byKey(AppKeys.configAdvancedCard));
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.configRawFileRoute), findsOneWidget);
  });

  testWidgets('hooks page toggles file and function and opens editor (U1)', (
    tester,
  ) async {
    final rpc = _FakeConfigRpc();
    await tester.pumpWidget(
      _wrap(HooksPage(client: GetterConfigRpcClient(rpc))),
    );
    await tester.pumpAndSettle();

    const file = 'etc/portage/postsync.d/10-demo.lua';
    await tester.tap(find.byKey(AppKeys.hookFunctionSwitch(file, 'postsync')));
    await tester.pumpAndSettle();
    final fnCall = rpc.calls.firstWhere((c) => c.$1 == 'hooks.set_enabled');
    expect(fnCall.$2['function'], 'postsync');
    expect(fnCall.$2['enabled'], isFalse);

    await tester.tap(find.byKey(AppKeys.hookFileSwitch(file)));
    await tester.pumpAndSettle();
    final fileCall = rpc.calls.lastWhere((c) => c.$1 == 'hooks.set_enabled');
    expect(fileCall.$2['function'], isNull);
    expect(fileCall.$2['enabled'], isFalse);
  });

  testWidgets('world entries display version and pin_version distinctly (T7)', (
    tester,
  ) async {
    final rpc = _FakeConfigRpc();
    await tester.pumpWidget(
      _wrap(
        ConfigEntriesPage(client: GetterConfigRpcClient(rpc), file: 'world'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.configEntryVersionBadge(1)), findsOneWidget);
    expect(find.byKey(AppKeys.configEntryPinBadge(1)), findsOneWidget);
    expect(find.text('Version: 2.0.0'), findsOneWidget);
    expect(find.text('Pinned: 1.9.0'), findsOneWidget);
  });

  testWidgets(
    'raw file editor surfaces base_hash conflict banner and reloads',
    (tester) async {
      final rpc = _FakeConfigRpc(writeThrowsConflict: true);
      await tester.pumpWidget(
        _wrap(
          ConfigRawFilePage(
            client: GetterConfigRpcClient(rpc),
            path: 'etc/portage/make.conf.lua',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final codeEditor = tester.widget<CodeEditor>(
        find.byKey(AppKeys.configCodeEditor),
      );
      codeEditor.controller!.text = 'MAKEOPTS = "-j8"\n';
      await tester.pump();
      await tester.tap(find.byKey(AppKeys.configRawSaveButton));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.configConflictBanner), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.configReloadButton));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.configConflictBanner), findsNothing);
    },
  );

  testWidgets('repo sync sheet shows partial failure cleanly', (tester) async {
    final rpc = _FakeConfigRpc();
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showRepoSyncSheet(
                context,
                client: GetterConfigRpcClient(rpc),
              ),
              child: const Text('Sync'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sync'));
    await tester.pumpAndSettle();

    expect(find.byKey(AppKeys.repoSyncSheet), findsOneWidget);
    expect(find.byKey(AppKeys.repoSyncRow('main')), findsOneWidget);
    expect(find.byKey(AppKeys.repoSyncRow('broken')), findsOneWidget);
    expect(find.textContaining('Some repositories failed'), findsOneWidget);
  });

  testWidgets(
    'config page degrades gracefully when RPC client is unavailable',
    (tester) async {
      await tester.pumpWidget(
        UpgradeAllApp(
          getter: DemoGetterAdapter(),
          initialDestination: ShellDestination.updates,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.openSettings).first);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(AppKeys.openConfiguration),
        200,
      );
      await tester.tap(find.byKey(AppKeys.openConfiguration));
      await tester.pumpAndSettle();

      expect(find.byKey(AppKeys.configRoute), findsOneWidget);
      expect(find.text('Getter RPC unavailable'), findsOneWidget);
    },
  );
}
