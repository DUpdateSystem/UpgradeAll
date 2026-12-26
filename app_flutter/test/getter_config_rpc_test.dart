import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';

class _RecordingRpcClient implements GetterRpcClient {
  _RecordingRpcClient(this.handler);

  final Future<Object?> Function(String method, Map<String, Object?> params)
  handler;
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    return handler(method, params);
  }
}

void main() {
  test(
    'parseMakeOptsJobs preserves out-of-range -j values without clamping',
    () {
      expect(parseMakeOptsJobs('-j32'), 32);
      expect(parseMakeOptsJobs('-j1'), 1);
      expect(parseMakeOptsJobs('-l4 -j24'), 24);
      expect(parseMakeOptsJobs('-l2'), isNull);
      expect(parseMakeOptsJobs(''), isNull);
    },
  );

  test(
    'config.schema parses variables, U7 flag, locked features, and exposed hooks',
    () async {
      final rpc = _RecordingRpcClient((method, _) async {
        expect(method, 'config.schema');
        return <String, Object?>{
          'version': 1,
          'variables': <Object?>[
            <String, Object?>{
              'name': 'FEATURES',
              'type': 'incremental_list',
              'item': <String, Object?>{
                'type': 'enum',
                'values': <String>['userpriv', 'parallel-fetch'],
              },
              'locked_on': <String>['userpriv'],
              'widget': 'chips',
              'description_i18n': 'config.features.description',
            },
            <String, Object?>{
              'name': 'MAKEOPTS',
              'type': 'string',
              'widget': 'slider',
              'range': <String, Object?>{'min': 1, 'max': 16, 'maps': '-j{n}'},
              'preserve_out_of_range': true,
              'default': '-j1',
              'description_i18n': 'config.makeopts.description',
            },
          ],
          'readonly_variables': <Object?>[
            <String, Object?>{
              'name': 'USE_ORDER',
              'type': 'string',
              'value': 'env:pkg:conf:defaults:pkginternal:repo:env.d',
            },
          ],
          'files': <Object?>[
            <String, Object?>{
              'id': 'world',
              'path': 'var/lib/portage/world',
              'entry': 'atom',
              'known_tags': <String>['favorite'],
            },
          ],
          'hooks': <Object?>[
            <String, Object?>{
              'phase_func': 'pkg_setup',
              'status': 'exposed',
              'may_abort': true,
            },
            <String, Object?>{
              'phase_func': 'src_compile',
              'status': 'candidate',
            },
          ],
          'annotations': <String, Object?>{
            'tags': <String, Object?>{
              'pattern': r'^[A-Za-z0-9-]+$',
              'known_values': <String>['favorite'],
            },
          },
        };
      });

      final client = GetterConfigRpcClient(rpc);
      final schema = await client.configSchema();
      expect(schema.version, 1);
      expect(schema.variableByName('MAKEOPTS')?.preserveOutOfRange, isTrue);
      expect(schema.variableByName('MAKEOPTS')?.rangeMax, 16);
      expect(schema.variableByName('FEATURES')?.lockedOn, <String>['userpriv']);
      expect(schema.exposedHooks.map((h) => h.phaseFunc), <String>[
        'pkg_setup',
      ]);
      expect(schema.readonlyVariables.single.name, 'USE_ORDER');
      expect(schema.knownTags, <String>['favorite']);
    },
  );

  test(
    'config.get and config.set preserve exact wire params and MAKEOPTS -j32',
    () async {
      final rpc = _RecordingRpcClient((method, params) async {
        if (method == 'config.get') {
          return <String, Object?>{
            'values': <String, Object?>{
              'ACCEPT_KEYWORDS': <String, Object?>{
                'raw': 'stable ~beta',
                'tokens': <String>['stable', '~beta'],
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
              'GENTOO_MIRRORS': <String>['https://mirror.example.org/'],
              'MAKEOPTS': <String, Object?>{
                'raw': '-j32',
                'parallel_jobs': 32,
                'effective_jobs': 32,
              },
              'EMERGE_DEFAULT_OPTS': '',
              'http_proxy': 'http://127.0.0.1:7890',
              'https_proxy': null,
            },
            'userpriv_enforced': true,
            'manifest_verification_immutable': true,
            'has_functions': false,
          };
        }
        return <String, Object?>{
          'path': 'etc/portage/make.conf.lua',
          'kind': 'make.conf',
          'mode': 'simple',
          'name': params['name'],
          'atom': params['atom'],
          'bytes': 'MAKEOPTS = "-j8"\n',
          'base_hash': 'hash-2',
          'diagnostics': <Object?>[],
        };
      });

      final client = GetterConfigRpcClient(rpc);
      final cfg = await client.configGet();
      expect(cfg.values.makeopts.raw, '-j32');
      expect(cfg.values.makeopts.parallelJobs, 32);
      expect(cfg.values.acceptKeywords.tokens, <String>['stable', '~beta']);
      expect(cfg.values.httpProxy, 'http://127.0.0.1:7890');

      final setRes = await client.configSet(
        name: 'MAKEOPTS',
        value: '-j8',
        baseHash: 'hash-1',
      );
      expect(setRes.baseHash, 'hash-2');
      expect(rpc.calls.last.$1, 'config.set');
      expect(rpc.calls.last.$2, <String, Object?>{
        'name': 'MAKEOPTS',
        'value': '-j8',
        'base_hash': 'hash-1',
      });
    },
  );

  test(
    'entries, sets, world_sets, tags, and notes send exact params and keep pin_version distinct',
    () async {
      final rpc = _RecordingRpcClient((method, params) async {
        switch (method) {
          case 'config.list_entries':
            return <String, Object?>{
              'file': 'world',
              'path': 'var/lib/portage/world',
              'kind': 'world',
              'mode': 'simple',
              'exists': true,
              'readonly': false,
              'base_hash': 'h1',
              'entries': <Object?>[
                <String, Object?>{
                  'kind': 'atom',
                  'line': 3,
                  'atom': 'app/example',
                  'raw': 'app/example',
                  'version': '1.2.3',
                  'pin_version': '1.2.0',
                  'tags': <String>['favorite', 'daily'],
                  'favorite': true,
                  'note': 'keep stable',
                  'notes': <String>['keep stable'],
                },
              ],
            };
          case 'atom.add':
          case 'sets.add':
            return <String, Object?>{
              'file': params['file'] ?? 'sets/${params['set']}',
              'path': 'var/lib/portage/world',
              'mode': 'simple',
              'base_hash': 'h2',
              'atom': params['atom'],
              'line': 4,
              if (params.containsKey('set')) 'set': params['set'],
            };
          case 'atom.remove':
          case 'sets.remove':
            return <String, Object?>{
              'file': params['file'] ?? 'sets/${params['set']}',
              'path': 'var/lib/portage/world',
              'mode': 'simple',
              'base_hash': 'h3',
              'removed_atom': params['atom'],
              'removed_line': params['line'],
              if (params.containsKey('set')) 'set': params['set'],
            };
          case 'world_sets.add':
          case 'world_sets.remove':
            return <String, Object?>{
              'file': 'world_sets',
              'path': 'var/lib/portage/world_sets',
              'set': params['set'],
              'mode': 'simple',
              'base_hash': 'h4',
              'changed': true,
            };
          case 'tags.set':
            return <String, Object?>{
              'file': params['file'],
              'path': 'var/lib/portage/world',
              'line': params['line'],
              'tags': params['tags'],
              'mode': 'simple',
              'base_hash': 'h5',
            };
          case 'notes.set':
            return <String, Object?>{
              'file': params['file'],
              'path': 'var/lib/portage/world',
              'line': params['line'],
              'text': params['text'],
              'notes': (params['text'] as String).isEmpty
                  ? <String>[]
                  : <String>[params['text'] as String],
              'mode': 'simple',
              'base_hash': 'h6',
            };
        }
        throw StateError('Unexpected method $method');
      });

      final client = GetterConfigRpcClient(rpc);
      final list = await client.configListEntries('world');
      expect(list.entries.single.version, '1.2.3');
      expect(list.entries.single.pinVersion, '1.2.0');
      expect(list.entries.single.favorite, isTrue);

      await client.atomAdd(file: 'world', atom: 'app/foo', baseHash: 'h1');
      await client.atomRemove(
        file: 'world',
        atom: 'app/foo',
        line: 4,
        baseHash: 'h2',
      );
      await client.setsAdd(set: 'tools', atom: 'app/bar', baseHash: 'h1');
      await client.setsRemove(
        set: 'tools',
        atom: 'app/bar',
        line: 4,
        baseHash: 'h2',
      );
      await client.worldSetsAdd(set: 'tools', baseHash: 'h1');
      await client.worldSetsRemove(set: 'tools', baseHash: 'h4');
      await client.tagsSet(
        file: 'world',
        line: 3,
        tags: <String>['favorite'],
        baseHash: 'h1',
      );
      await client.notesSet(file: 'world', line: 3, text: '', baseHash: 'h5');

      expect(rpc.calls.map((c) => c.$1).toList(), <String>[
        'config.list_entries',
        'atom.add',
        'atom.remove',
        'sets.add',
        'sets.remove',
        'world_sets.add',
        'world_sets.remove',
        'tags.set',
        'notes.set',
      ]);
    },
  );

  test(
    'hooks.list and hooks.set_enabled support file and function toggles',
    () async {
      final rpc = _RecordingRpcClient((method, params) async {
        if (method == 'hooks.list') {
          return <String, Object?>{
            'exposed_phases': <String>['pkg_setup', 'postsync'],
            'files': <Object?>[
              <String, Object?>{
                'file': 'etc/portage/postsync.d/10-notify.lua',
                'path': 'etc/portage/postsync.d/10-notify.lua',
                'kind': 'postsync',
                'mode': 'advanced',
                'enabled': true,
                'hidden': false,
                'base_hash': 'hk1',
                'valid': true,
                'diagnostics': <Object?>[],
                'functions': <Object?>[
                  <String, Object?>{
                    'name': 'postsync',
                    'phase': 'postsync',
                    'file': 'etc/portage/postsync.d/10-notify.lua',
                    'line': 2,
                    'enabled': true,
                    'file_enabled': true,
                    'function_enabled': true,
                    'may_abort': true,
                    'status': 'exposed',
                  },
                ],
              },
            ],
            'functions': <Object?>[],
          };
        }
        final enabled = params['enabled'] as bool;
        final fn = params['function'] as String?;
        return <String, Object?>{
          'file': fn == null && !enabled
              ? 'etc/portage/postsync.d/.10-notify.lua'
              : params['file'],
          'previous_file': params['file'],
          'function': fn,
          'enabled': enabled,
          'file_enabled': fn == null ? enabled : true,
          'function_enabled': fn == null ? null : enabled,
          'mode': 'advanced',
          'base_hash': 'hk2',
          'diagnostics': <Object?>[],
        };
      });

      final client = GetterConfigRpcClient(rpc);
      final listed = await client.hooksList();
      expect(listed.exposedPhases, <String>['pkg_setup', 'postsync']);
      expect(listed.files.single.mode, ConfigMode.advanced);

      final fileRes = await client.hooksSetEnabled(
        file: 'etc/portage/postsync.d/10-notify.lua',
        function: null,
        enabled: false,
        baseHash: 'hk1',
      );
      expect(fileRes.file, 'etc/portage/postsync.d/.10-notify.lua');
      expect(rpc.calls.last.$2['function'], isNull);

      final fnRes = await client.hooksSetEnabled(
        file: 'etc/portage/postsync.d/10-notify.lua',
        function: 'postsync',
        enabled: false,
        baseHash: 'hk2',
      );
      expect(fnRes.functionEnabled, isFalse);
    },
  );

  test('repo.sync parses partial failure reports', () async {
    final rpc = _RecordingRpcClient((method, params) async {
      expect(method, 'repo.sync');
      return <String, Object?>{
        'repo_results': <Object?>[
          <String, Object?>{
            'repo': 'main',
            'status': 'synced',
            'changed': true,
            'post_rev': 'abc1234',
          },
          <String, Object?>{
            'repo': 'local',
            'status': 'skipped',
            'reason': 'auto-sync is false',
          },
          <String, Object?>{
            'repo': 'broken',
            'status': 'failed',
            'code': 'git_failed',
            'error': 'connection refused',
          },
        ],
        'changed_repos': <String>['main'],
        'sync_hooks': <String, Object?>{'executed': true},
      };
    });

    final client = GetterConfigRpcClient(rpc);
    final report = await client.repoSync();
    expect(report.syncedCount, 1);
    expect(report.skippedCount, 1);
    expect(report.failedCount, 1);
    expect(report.hasFailures, isTrue);
    expect(report.hasPartialFailures, isTrue);
    expect(report.changedRepos, <String>['main']);
  });

  test(
    'GetterRpcExceptionConfigX classifies conflict, advanced, readonly, and -32601',
    () {
      const conflict = GetterRpcException(
        code: -32002,
        message: 'conflict',
        data: <String, Object?>{
          'code': 'config.conflict',
          'expected_base_hash': 'old',
          'actual_base_hash': 'new',
        },
      );
      expect(conflict.isConfigConflict, isTrue);
      expect(conflict.conflictExpectedBaseHash, 'old');
      expect(conflict.conflictActualBaseHash, 'new');

      const advanced = GetterRpcException(code: -32003, message: 'advanced');
      expect(advanced.isConfigAdvanced, isTrue);

      const readonly = GetterRpcException(code: -32004, message: 'readonly');
      expect(readonly.isConfigReadonly, isTrue);

      const notFound = GetterRpcException(code: -32601, message: 'not found');
      expect(notFound.isMethodNotFound, isTrue);

      const invalid = GetterRpcException(
        code: -32001,
        message: 'invalid',
        data: <String, Object?>{
          'code': 'config.invalid',
          'diagnostics': <Object?>[
            <String, Object?>{
              'line': 2,
              'column': 5,
              'end_line': 2,
              'end_column': 9,
              'severity': 'error',
              'message_i18n': 'config.syntax_error',
            },
          ],
        },
      );
      expect(
        invalid.configDiagnostics.single.messageI18n,
        'config.syntax_error',
      );
    },
  );

  test('editorDiagnostics parses response and sends path + bytes', () async {
    final rpc = _RecordingRpcClient(
      (method, params) async => <String, Object?>{
        'path': 'etc/portage/make.conf.lua',
        'kind': 'make.conf',
        'mode': 'simple',
        'valid': false,
        'diagnostics': <Object?>[
          <String, Object?>{
            'line': 1,
            'column': 12,
            'end_line': 1,
            'end_column': 15,
            'severity': 'error',
            'message_i18n': 'config.syntax_error',
            'args': <String, Object?>{'token': 'end'},
          },
        ],
      },
    );
    final client = GetterConfigRpcClient(rpc);
    final res = await client.editorDiagnostics(
      path: 'etc/portage/make.conf.lua',
      bytes: 'MAKEOPTS = end\n',
    );
    expect(rpc.calls.single.$1, 'editor.diagnostics');
    expect(rpc.calls.single.$2, <String, Object?>{
      'path': 'etc/portage/make.conf.lua',
      'bytes': 'MAKEOPTS = end\n',
    });
    expect(res.path, 'etc/portage/make.conf.lua');
    expect(res.kind, 'make.conf');
    expect(res.mode, ConfigMode.simple);
    expect(res.valid, isFalse);
    expect(res.diagnostics, hasLength(1));
    expect(res.diagnostics.single.line, 1);
    expect(res.diagnostics.single.column, 12);
    expect(res.diagnostics.single.severity, ConfigDiagnosticSeverity.error);
    expect(res.diagnostics.single.messageI18n, 'config.syntax_error');
    expect(res.diagnostics.single.args, <String, String>{'token': 'end'});
  });

  test('editorComplete parses items and omits bytes when null', () async {
    final rpc = _RecordingRpcClient(
      (method, params) async => <String, Object?>{
        'path': 'etc/portage/make.conf.lua',
        'kind': 'make.conf',
        'items': <Object?>[
          <String, Object?>{
            'label': 'FEATURES',
            'kind': 'variable',
            'detail_i18n': 'config.features.description',
            'insert': 'FEATURES = ',
          },
          <String, Object?>{
            'label': 'MAKEOPTS',
            'kind': 'variable',
            'detail_i18n': 'config.makeopts.description',
            'insert': 'MAKEOPTS = ',
          },
        ],
      },
    );
    final client = GetterConfigRpcClient(rpc);
    final res = await client.editorComplete(
      path: 'etc/portage/make.conf.lua',
      line: 2,
      column: 5,
    );
    expect(rpc.calls.single.$1, 'editor.complete');
    expect(rpc.calls.single.$2, <String, Object?>{
      'path': 'etc/portage/make.conf.lua',
      'line': 2,
      'column': 5,
    });
    expect(res.items, hasLength(2));
    expect(res.items.first.label, 'FEATURES');
    expect(res.items.first.kind, 'variable');
    expect(res.items.first.detailI18n, 'config.features.description');
    expect(res.items.first.insert, 'FEATURES = ');
  });

  test(
    'editorHover parses info object and returns null when unknown',
    () async {
      final rpcInfo = _RecordingRpcClient(
        (method, params) async => <String, Object?>{
          'title': 'FEATURES',
          'description_i18n': 'config.features.description',
          'kind': 'variable',
          'value_type': 'incremental_list',
          'default': 'userpriv',
          'invariants': <String>['C7'],
        },
      );
      final clientInfo = GetterConfigRpcClient(rpcInfo);
      final info = await clientInfo.editorHover(
        path: 'etc/portage/make.conf.lua',
        line: 1,
        column: 3,
        bytes: 'FEATURES = "userpriv"\n',
      );
      expect(rpcInfo.calls.single.$1, 'editor.hover');
      expect(rpcInfo.calls.single.$2, <String, Object?>{
        'path': 'etc/portage/make.conf.lua',
        'line': 1,
        'column': 3,
        'bytes': 'FEATURES = "userpriv"\n',
      });
      expect(info, isNotNull);
      expect(info!.title, 'FEATURES');
      expect(info.descriptionI18n, 'config.features.description');
      expect(info.kind, 'variable');
      expect(info.valueType, 'incremental_list');
      expect(info.defaultValue, 'userpriv');
      expect(info.invariants, <String>['C7']);

      final rpcNull = _RecordingRpcClient((method, params) async => null);
      final clientNull = GetterConfigRpcClient(rpcNull);
      final missing = await clientNull.editorHover(
        path: 'etc/portage/make.conf.lua',
        line: 99,
        column: 1,
      );
      expect(missing, isNull);
    },
  );
}
