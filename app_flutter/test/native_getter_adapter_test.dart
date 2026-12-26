import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/native_getter_adapter.dart';

Map<String, Object?> _platformInstallHandoffJson() => <String, Object?>{
  'format': 'getter-platform-install-handoff',
  'version': 1,
  'package_id': 'android/app/com.example.app',
  'repository_id': 'local',
  'package_version': '1.2.3',
  'request': <String, Object?>{
    'kind': 'android_apk',
    'target': <String, Object?>{
      'kind': 'android',
      'package_name': 'com.example.app',
    },
    'artifact': <String, Object?>{
      'name': 'example.apk',
      'path': '/getter/downloads/example.apk',
      'sha256': 'a' * 64,
      'status': 'downloaded',
    },
  },
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/getter_bridge');
  const eventChannel = EventChannel('test/runtime_notifications');
  const eventMethodChannel = MethodChannel('test/runtime_notifications');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(eventMethodChannel, null);
  });

  test(
    'native prepare install sends package id and parses typed handoff',
    () async {
      MethodCall? captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            captured = call;
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'prepare install',
              'data': _platformInstallHandoffJson(),
              'warnings': <Object?>[],
            });
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);
      final handoff = await adapter.prepareInstall(
        'android/app/com.example.app',
      );

      expect(captured!.method, 'prepareInstall');
      expect(captured!.arguments, <String, Object?>{
        'package_id': 'android/app/com.example.app',
      });
      expect(handoff.kind, PlatformInstallKind.androidApk);
      expect(handoff.target.packageName, 'com.example.app');
      expect(handoff.artifact.path, '/getter/downloads/example.apk');
      expect(handoff.artifact.sha256, 'a' * 64);
    },
  );

  test('native prepare install rejects unknown handoff fields', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final payload = _platformInstallHandoffJson()..['execute'] = true;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'prepare install',
            'data': payload,
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    await expectLater(
      adapter.prepareInstall('android/app/com.example.app'),
      throwsA(isA<FormatException>()),
    );
  });

  test('native prepare install rejects an unknown handoff version', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final payload = _platformInstallHandoffJson()..['version'] = 2;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'prepare install',
            'data': payload,
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    await expectLater(
      adapter.prepareInstall('android/app/com.example.app'),
      throwsA(isA<FormatException>()),
    );
  });

  test(
    'native preview sends scan options and parses getter envelope',
    () async {
      MethodCall? captured;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            captured = call;
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'autogen installed preview',
              'data': _previewJson(),
              'warnings': <Object?>[],
            });
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);
      final preview = await adapter.previewInstalledAutogen(
        options: const InstalledAutogenScanOptions(
          includeSystemApps: true,
          includeSelf: true,
        ),
      );

      expect(captured!.method, 'previewInstalledAutogen');
      expect(captured!.arguments, <String, Object?>{
        'scan_options': <String, Object?>{
          'include_system_apps': true,
          'include_self': true,
        },
      });
      expect(preview.summary.candidateCount, 1);
      expect(preview.scanStats!.returned, 1);
      expect(
        preview.candidates.single.packageId,
        'android/app/com.example.autogen',
      );
    },
  );

  test('native apply forwards preview JSON and package acceptance', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'autogen installed apply',
            'data': <String, Object?>{
              'target_repo_id': 'autogen',
              'target_repo_path': '/getter/repo/autogen',
              'applied_count': 1,
              'applied': <Object?>[
                <String, Object?>{
                  'package_id': 'android/app/com.example.autogen',
                  'output_relative_path': 'android/app/com.example.autogen',
                },
              ],
            },
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final preview = InstalledAutogenPreview.fromJson(_previewJson());
    final result = await adapter.applyInstalledAutogen(
      preview,
      acceptedPackageIds: const <String>['android/app/com.example.autogen'],
    );

    expect(captured!.method, 'applyInstalledAutogen');
    final args = (captured!.arguments as Map<Object?, Object?>)
        .cast<String, Object?>();
    expect(jsonDecode(args['preview_json']! as String), preview.rawJson);
    expect(args['acceptance'], <String, Object?>{
      'mode': 'packages',
      'package_ids': <String>['android/app/com.example.autogen'],
    });
    expect(result.applied.single.packageId, 'android/app/com.example.autogen');
  });

  test('native installed F-Droid preview sends only scan options', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'autogen installed fdroid preview',
            'data': _fdroidPreviewJson(),
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final preview = await adapter.previewInstalledFdroidAutogen(
      options: const InstalledAutogenScanOptions(includeSystemApps: true),
    );

    expect(captured!.method, 'previewInstalledFdroidAutogen');
    final args = (captured!.arguments as Map<Object?, Object?>)
        .cast<String, Object?>();
    expect(args.keys, <String>['scan_options']);
    expect(args['scan_options'], <String, Object?>{
      'include_system_apps': true,
      'include_self': false,
    });
    expect(preview.operation, 'fdroid.autogen.preview');
    expect(
      preview.candidates.single.packageId,
      'android/f-droid/app/org.fdroid.fdroid',
    );
  });

  test('native installed F-Droid apply uses typed bridge method', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'autogen installed fdroid apply',
            'data': <String, Object?>{
              'target_repo_id': 'autogen',
              'target_repo_path': '/getter/repo/autogen',
              'applied_count': 1,
              'applied': <Object?>[
                <String, Object?>{
                  'package_id': 'android/f-droid/app/org.fdroid.fdroid',
                  'output_relative_path':
                      'android/f-droid/app/org.fdroid.fdroid',
                },
              ],
            },
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final preview = InstalledAutogenPreview.fromJson(_fdroidPreviewJson());
    final result = await adapter.applyInstalledFdroidAutogen(
      preview,
      acceptedPackageIds: const <String>[
        'android/f-droid/app/org.fdroid.fdroid',
      ],
    );

    expect(captured!.method, 'applyInstalledFdroidAutogen');
    final args = (captured!.arguments as Map<Object?, Object?>)
        .cast<String, Object?>();
    expect(jsonDecode(args['preview_json']! as String), preview.rawJson);
    expect(args['acceptance'], <String, Object?>{
      'mode': 'packages',
      'package_ids': <String>['android/f-droid/app/org.fdroid.fdroid'],
    });
    expect(
      result.applied.single.packageId,
      'android/f-droid/app/org.fdroid.fdroid',
    );
  });

  test(
    'native GitHub autogen uses typed product fields and apply method',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'previewGithubAutogen':
                return jsonEncode(<String, Object?>{
                  'ok': true,
                  'command': 'autogen github preview',
                  'data': _githubPreviewJson(),
                  'warnings': <Object?>[],
                });
              case 'applyGithubAutogen':
                return jsonEncode(<String, Object?>{
                  'ok': true,
                  'command': 'autogen github apply',
                  'data': <String, Object?>{
                    'target_repo_id': 'autogen',
                    'target_repo_path': '/getter/repo/autogen',
                    'applied_count': 1,
                    'applied': <Object?>[
                      <String, Object?>{
                        'package_id':
                            'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
                        'output_relative_path':
                            'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
                      },
                    ],
                  },
                  'warnings': <Object?>[],
                });
              default:
                fail('unexpected method ${call.method}');
            }
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);
      final preview = await adapter.previewGithubAutogen(
        const GithubAutogenPreviewInput(
          owner: 'DUpdateSystem',
          repo: 'UpgradeAll',
          androidPackage: 'net.xzos.upgradeall',
          displayName: 'UpgradeAll',
        ),
      );
      final result = await adapter.applyGithubAutogen(
        preview,
        acceptedPackageIds: const <String>[
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
        ],
      );

      expect(calls.first.method, 'previewGithubAutogen');
      expect(calls.first.arguments, <String, Object?>{
        'owner': 'DUpdateSystem',
        'repo': 'UpgradeAll',
        'android_package': 'net.xzos.upgradeall',
        'display_name': 'UpgradeAll',
      });
      final previewArgs = (calls.first.arguments as Map<Object?, Object?>)
          .cast<String, Object?>();
      expect(previewArgs.containsKey('releases_json'), isFalse);
      expect(previewArgs.containsKey('api_base_url'), isFalse);
      expect(previewArgs.containsKey('mode'), isFalse);
      expect(previewArgs.containsKey('asset'), isFalse);
      expect(preview.operation, 'github.autogen.preview');
      expect(calls.last.method, 'applyGithubAutogen');
      final applyArgs = (calls.last.arguments as Map<Object?, Object?>)
          .cast<String, Object?>();
      expect(jsonDecode(applyArgs['preview_json']! as String), preview.rawJson);
      expect(applyArgs['acceptance'], <String, Object?>{
        'mode': 'packages',
        'package_ids': <String>[
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
        ],
      });
      expect(
        result.applied.single.packageId,
        'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
      );
    },
  );

  test('native default F-Droid catalog refresh sends no payload', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'fdroid catalog refresh',
            'data': _fdroidRefreshJson(),
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final refresh = await adapter.refreshDefaultFdroidCatalogCache();

    expect(captured!.method, 'refreshDefaultFdroidCatalogCache');
    expect(captured!.arguments, const <String, Object?>{});
    expect(refresh.operation, 'fdroid.catalog.refresh');
    expect(refresh.source, 'refreshed');
    expect(refresh.appCount, 3);
    expect(refresh.sourceResponseSha512, <String>['sha512:fake']);
  });

  test('native F-Droid autogen forwards getter-owned payloads', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          switch (call.method) {
            case 'previewFdroidAutogen':
              return jsonEncode(<String, Object?>{
                'ok': true,
                'command': 'autogen fdroid preview',
                'data': _fdroidPreviewJson(),
                'warnings': <Object?>[],
              });
            case 'applyFdroidAutogen':
              return jsonEncode(<String, Object?>{
                'ok': true,
                'command': 'autogen fdroid apply',
                'data': <String, Object?>{
                  'target_repo_id': 'autogen',
                  'target_repo_path': '/getter/repo/autogen',
                  'applied_count': 1,
                  'applied': <Object?>[
                    <String, Object?>{
                      'package_id': 'android/f-droid/app/org.fdroid.fdroid',
                      'output_relative_path':
                          'android/f-droid/app/org.fdroid.fdroid',
                    },
                  ],
                },
                'warnings': <Object?>[],
              });
            default:
              fail('unexpected method ${call.method}');
          }
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final payload = <String, Object?>{
      'index_xml': '<fdroid />',
      'package_names': <String>['org.fdroid.fdroid'],
    };
    final preview = await adapter.previewFdroidAutogen(payload);
    final result = await adapter.applyFdroidAutogen(
      preview,
      acceptedPackageIds: const <String>[
        'android/f-droid/app/org.fdroid.fdroid',
      ],
    );

    expect(calls.first.method, 'previewFdroidAutogen');
    expect(calls.first.arguments, <String, Object?>{'payload': payload});
    expect(preview.operation, 'fdroid.autogen.preview');
    expect(
      preview.candidates.single.packageId,
      'android/f-droid/app/org.fdroid.fdroid',
    );
    expect(calls.last.method, 'applyFdroidAutogen');
    final args = (calls.last.arguments as Map<Object?, Object?>)
        .cast<String, Object?>();
    expect(jsonDecode(args['preview_json']! as String), preview.rawJson);
    expect(args['acceptance'], <String, Object?>{
      'mode': 'packages',
      'package_ids': <String>['android/f-droid/app/org.fdroid.fdroid'],
    });
    expect(
      result.applied.single.packageId,
      'android/f-droid/app/org.fdroid.fdroid',
    );
  });

  test('native legacy import and reports parse getter envelopes', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          switch (call.method) {
            case 'importLegacyRoomDatabase':
              return jsonEncode(<String, Object?>{
                'ok': true,
                'command': 'legacy import-room-db',
                'data': <String, Object?>{
                  'imported_records': 1,
                  'apps': <Object?>[
                    <String, Object?>{
                      'id': 'android/org.fdroid.fdroid',
                      'enabled': true,
                      'favorite': true,
                      'pin_version': '1.20.0',
                      'repository_id': null,
                      'package_resolution': 'missing_package_definition',
                    },
                  ],
                  'warnings': <Object?>[],
                  'source_counts': <String, Object?>{
                    'app_rows': 1,
                    'extra_app_rows': 1,
                    'hub_rows': 0,
                    'extra_hub_rows': 0,
                  },
                },
                'warnings': <Object?>[],
              });
            case 'legacyReportList':
              return jsonEncode(<String, Object?>{
                'ok': true,
                'command': 'legacy report-list',
                'data': <String, Object?>{
                  'reports': <Object?>[
                    <String, Object?>{
                      'ok': true,
                      'code': 'migration.imported',
                      'message': 'Legacy Room data imported',
                      'imported_records': 1,
                      'tracked_records': 1,
                    },
                  ],
                },
                'warnings': <Object?>[],
              });
            default:
              fail('unexpected method ${call.method}');
          }
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final importResult = await adapter.importLegacyRoomDatabase(
      '/tmp/legacy.db',
    );
    final reports = await adapter.readMigrationReports();

    expect(calls.map((call) => call.method), <String>[
      'importLegacyRoomDatabase',
      'legacyReportList',
    ]);
    expect(calls.first.arguments, <String, Object?>{
      'database_path': '/tmp/legacy.db',
    });
    expect(importResult.importedRecords, 1);
    expect(importResult.trackedPackages.single.id, 'android/org.fdroid.fdroid');
    expect(reports.single.code, 'migration.imported');
  });

  test(
    'native snapshot makes one startup request and parses getter facts',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'startup',
              'data': _startupSnapshotJson(),
              'warnings': <Object?>[],
            });
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);
      final snapshot = await adapter.loadSnapshot();

      expect(calls, hasLength(1));
      expect(calls.single.method, 'startup');
      expect(calls.single.arguments, <String, Object?>{
        'scan_options': <String, Object?>{
          'include_system_apps': false,
          'include_self': false,
        },
      });
      expect(snapshot.status, 'Getter already initialized');
      expect(snapshot.updateCount, 1);
      expect(snapshot.repositories.single.id, 'official');
      expect(snapshot.apps.single.name, 'F-Droid');
      expect(snapshot.apps.single.installedVersion, '1.20.0');
      expect(snapshot.apps.single.latestVersion, '1.21.0');
      expect(snapshot.apps.single.updateStatus, 'available');
      expect(
        snapshot.apps.single.diagnostics.single.code,
        'provider.cache_miss',
      );
      expect(
        snapshot.diagnostics.map((diagnostic) => diagnostic.code),
        <String>[
          'storage.main_migrations_applied',
          'platform.partial_inventory',
        ],
      );
    },
  );

  test(
    'native fresh-install setup uses product-safe requests and typed response',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method == 'previewFreshInstallSetup') {
              return jsonEncode(<String, Object?>{
                'ok': true,
                'command': 'setup preview',
                'data': <String, Object?>{
                  'preview_id': 'opaque-preview-1',
                  'candidates': <Object?>[
                    <String, Object?>{
                      'package_id': 'android/f-droid/app/org.fdroid.fdroid',
                      'category': 'fdroid',
                      'display_name': 'F-Droid',
                      'installed_version': '1.20.0',
                    },
                    <String, Object?>{
                      'package_id': 'android/app/com.example',
                      'category': 'installed_fallback',
                      'display_name': 'Example',
                    },
                  ],
                  'diagnostics': <Object?>[
                    <String, Object?>{
                      'code': 'provider.stale_cache',
                      'message': 'Using stale F-Droid catalog',
                    },
                  ],
                },
                'warnings': <Object?>[],
              });
            }
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'setup apply',
              'data': <String, Object?>{
                'readiness': 'ready',
                'applied_package_ids': <String>[
                  'android/f-droid/app/org.fdroid.fdroid',
                ],
                'diagnostics': <Object?>[],
              },
              'warnings': <Object?>[],
            });
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);
      final preview = await adapter.previewFreshInstallSetup();
      final result = await adapter.applyFreshInstallSetup(
        preview,
        acceptedPackageIds: <String>['android/f-droid/app/org.fdroid.fdroid'],
      );

      expect(calls.first.method, 'previewFreshInstallSetup');
      expect(calls.first.arguments, <String, Object?>{
        'scan_options': <String, Object?>{
          'include_system_apps': false,
          'include_self': false,
        },
      });
      expect(
        preview.candidates.map((candidate) => candidate.category),
        <String>['fdroid', 'installed_fallback'],
      );
      expect(preview.diagnostics.single.message, 'Using stale F-Droid catalog');
      expect(calls.last.method, 'applyFreshInstallSetup');
      expect(calls.last.arguments, <String, Object?>{
        'preview_id': 'opaque-preview-1',
        'accepted_package_ids': <String>[
          'android/f-droid/app/org.fdroid.fdroid',
        ],
      });
      expect(result.appliedPackageIds, <String>[
        'android/f-droid/app/org.fdroid.fdroid',
      ]);
    },
  );

  test('startup snapshot rejects unknown update status', () {
    final payload = _startupSnapshotJson();
    final app =
        (payload['apps']! as List<Object?>).single as Map<String, Object?>;
    app['update_status'] = 'unknown';

    expect(
      () => GetterSnapshot.fromStartupJson(payload),
      throwsA(isA<FormatException>()),
    );
  });

  test('runtime notification stream decodes pushed JSON events', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(eventMethodChannel, (call) async {
          if (call.method == 'listen') {
            await TestDefaultBinaryMessengerBinding
                .instance
                .defaultBinaryMessenger
                .handlePlatformMessage(
                  'test/runtime_notifications',
                  const StandardMethodCodec().encodeSuccessEnvelope(
                    jsonEncode(<String, Object?>{
                      'kind': 'task_changed',
                      'task': <String, Object?>{
                        'task_id': 'task-1',
                        'package_id': 'android/org.fdroid.fdroid',
                        'status': 'completed',
                      },
                    }),
                  ),
                  (_) {},
                );
          }
          return null;
        });

    const adapter = MethodChannelGetterAdapter(
      channel: channel,
      runtimeNotificationChannel: eventChannel,
    );

    final notification = await adapter.runtimeNotifications().first;

    expect(notification['kind'], 'task_changed');
    expect(
      (notification['task'] as Map<Object?, Object?>)['task_id'],
      'task-1',
    );
  });

  test('typed runtime update check returns getter-issued action id', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method != 'runtimeOperation') {
            fail('unexpected method ${call.method}');
          }
          final args = (call.arguments as Map<Object?, Object?>)
              .cast<String, Object?>();
          if (args['operation'] == 'update_check_package_issue_action') {
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'runtime operation',
              'data': <String, Object?>{
                'package': <String, Object?>{
                  'id': 'android/org.fdroid.fdroid',
                  'name': 'F-Droid',
                  'repository': 'official',
                  'permissions': <String, Object?>{'free_network': false},
                },
                'update': <String, Object?>{
                  'network_required': false,
                  'package_id': 'android/org.fdroid.fdroid',
                  'installed_version': '1.0.0',
                  'effective_local_version': '1.0.0',
                  'policy': <String, Object?>{'pin_version': null},
                  'status': 'update_available',
                  'selected': <String, Object?>{
                    'package_id': 'android/org.fdroid.fdroid',
                    'candidate': <String, Object?>{
                      'version': '1.2.0',
                      'artifacts': <Object?>[],
                    },
                  },
                  'actions': <Object?>[
                    <String, Object?>{
                      'type': 'download',
                      'url': 'https://example.invalid/app.apk',
                      'file_name': 'app.apk',
                    },
                  ],
                },
                'action': <String, Object?>{
                  'action_id': 'action-1',
                  'package_id': 'android/org.fdroid.fdroid',
                },
              },
              'warnings': <Object?>[],
            });
          }
          if (args['operation'] == 'task_submit') {
            return jsonEncode(<String, Object?>{
              'ok': true,
              'command': 'runtime operation',
              'data': _runtimeTaskJson('task-1', status: 'queued'),
              'warnings': <Object?>[],
            });
          }
          fail('unexpected runtime operation ${args['operation']}');
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final update = await adapter.checkPackageForUpdate(
      'android/org.fdroid.fdroid',
      repositoryId: 'official',
      installedVersion: '1.0.0',
    );
    final task = await adapter.submitRuntimeAction(update.action!.actionId);

    expect(update.action!.actionId, 'action-1');
    expect(update.update.selectedVersion, '1.2.0');
    expect(task.taskId, 'task-1');
    expect(task.downloadedFile!.fileName, 'app.apk');
    expect(task.downloadedFile!.sizeBytes, 4);
    expect(calls.first.arguments, <String, Object?>{
      'operation': 'update_check_package_issue_action',
      'payload': <String, Object?>{
        'package_id': 'android/org.fdroid.fdroid',
        'repository_id': 'official',
        'installed_version': '1.0.0',
      },
    });
    expect(calls.last.arguments, <String, Object?>{
      'operation': 'task_submit',
      'payload': <String, Object?>{'action_id': 'action-1'},
    });
  });

  test('typed runtime task controls parse task snapshots', () async {
    final operations = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final args = (call.arguments as Map<Object?, Object?>)
              .cast<String, Object?>();
          operations.add(args['operation']! as String);
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'runtime operation',
            'data':
                args['operation'] == 'task_list' ||
                    args['operation'] == 'task_clean'
                ? <String, Object?>{
                    'tasks': <Object?>[
                      _runtimeTaskJson('task-1', status: 'running'),
                    ],
                  }
                : _runtimeTaskJson('task-1', status: 'running'),
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final tasks = await adapter.listRuntimeTasks(active: true);
    final canceled = await adapter.cancelRuntimeTask('task-1');
    final cleaned = await adapter.cleanRuntimeTasks();

    expect(tasks.single.status, 'running');
    expect(canceled.taskId, 'task-1');
    expect(cleaned.single.taskId, 'task-1');
    expect(operations, <String>['task_list', 'task_cancel', 'task_clean']);
  });

  test('native runtime operation forwards operation and payload', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          return jsonEncode(<String, Object?>{
            'ok': true,
            'command': 'runtime operation',
            'data': <String, Object?>{
              'task_id': 'task-1',
              'package_id': 'android/org.fdroid.fdroid',
              'status': 'completed',
              'phase': <String, Object?>{'category': 'completed'},
              'capabilities': <String, Object?>{
                'cancel': false,
                'pause': false,
                'resume': false,
                'retry': false,
              },
              'updated_at': 1,
            },
            'warnings': <Object?>[],
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final data = await adapter.invokeRuntimeOperation(
      'task_get',
      payload: const <String, Object?>{'task_id': 'task-1'},
    );

    expect(captured!.method, 'runtimeOperation');
    expect(captured!.arguments, <String, Object?>{
      'operation': 'task_get',
      'payload': <String, Object?>{'task_id': 'task-1'},
    });
    expect(data['status'], 'completed');
  });

  test(
    'native adapter maps getter error envelope to bridge exception',
    () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            return jsonEncode(<String, Object?>{
              'ok': false,
              'command': call.method,
              'error': <String, Object?>{
                'code': 'autogen.preview_error',
                'message': 'Preview failed',
                'detail': 'bad inventory',
              },
            });
          });

      const adapter = MethodChannelGetterAdapter(channel: channel);

      await expectLater(
        adapter.previewInstalledAutogen(),
        throwsA(
          isA<GetterBridgeException>().having(
            (error) => error.error.code,
            'code',
            'autogen.preview_error',
          ),
        ),
      );
    },
  );

  test('jsonRpc sends JSON-RPC 2.0 envelope and decodes result', () async {
    MethodCall? captured;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          captured = call;
          final args = (call.arguments as Map).cast<String, Object?>();
          final req =
              jsonDecode(args['request'] as String) as Map<String, Object?>;
          expect(req['jsonrpc'], '2.0');
          expect(req['id'], isA<int>());
          expect(req['method'], 'permissions.list');
          expect(req['params'], <String, Object?>{'source': 'github'});
          return jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': req['id'],
            'result': <String, Object?>{
              'permissions': <Object?>[],
              'pending': <Object?>['source:github'],
            },
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    final result = await adapter.jsonRpcMap(
      'permissions.list',
      const <String, Object?>{'source': 'github'},
    );

    expect(captured!.method, 'jsonRpc');
    expect(result['pending'], <Object?>['source:github']);
  });

  test('jsonRpc throws structured GetterRpcException on RPC error', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return jsonEncode(<String, Object?>{
            'jsonrpc': '2.0',
            'id': 1,
            'error': <String, Object?>{
              'code': -32602,
              'message': 'invalid params',
              'data': <String, Object?>{'field': 'id'},
            },
          });
        });

    const adapter = MethodChannelGetterAdapter(channel: channel);
    await expectLater(
      adapter.jsonRpc('permissions.grant', const <String, Object?>{}),
      throwsA(
        isA<GetterRpcException>()
            .having((e) => e.code, 'code', -32602)
            .having((e) => e.message, 'message', 'invalid params')
            .having((e) => e.data, 'data', <String, Object?>{'field': 'id'}),
      ),
    );
  });

  test(
    'jsonRpc throws GetterRpcException on empty, malformed, and platform errors',
    () async {
      const adapter = MethodChannelGetterAdapter(channel: channel);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => '');
      await expectLater(
        adapter.jsonRpc('permissions.list'),
        throwsA(
          isA<GetterRpcException>().having((e) => e.code, 'code', -32603),
        ),
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async => '{not-json');
      await expectLater(
        adapter.jsonRpc('permissions.list'),
        throwsA(
          isA<GetterRpcException>().having((e) => e.code, 'code', -32700),
        ),
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => throw PlatformException(
              code: 'bridge.native_unavailable',
              message: 'unavailable',
            ),
          );
      await expectLater(
        adapter.jsonRpc('permissions.list'),
        throwsA(
          isA<GetterRpcException>()
              .having((e) => e.code, 'code', -32603)
              .having((e) => e.message, 'message', 'unavailable'),
        ),
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => jsonEncode(<String, Object?>{
              'jsonrpc': '2.0',
              'id': 1,
              'result': <Object?>['not', 'a', 'map'],
            }),
          );
      await expectLater(
        adapter.jsonRpcMap('permissions.list'),
        throwsA(
          isA<GetterRpcException>().having((e) => e.code, 'code', -32603),
        ),
      );
    },
  );
}

Map<String, Object?> _runtimeTaskJson(
  String taskId, {
  required String status,
}) => <String, Object?>{
  'task_id': taskId,
  'package_id': 'android/org.fdroid.fdroid',
  'status': status,
  'phase': <String, Object?>{'category': status},
  'progress': null,
  'capabilities': <String, Object?>{
    'cancel': true,
    'pause': false,
    'resume': false,
    'retry': false,
  },
  'current_diagnostic': null,
  'downloaded_file': <String, Object?>{
    'file_name': 'app.apk',
    'local_path': '/getter/downloads/task-1/app.apk',
    'size_bytes': 4,
    'sha256': 'sha256-test',
  },
  'updated_at': 1,
};

Map<String, Object?> _fdroidRefreshJson() => <String, Object?>{
  'operation': 'fdroid.catalog.refresh',
  'provider': 'fdroid',
  'endpoint_id': 'official',
  'endpoint_url': 'https://f-droid.org/repo',
  'cache_key': 'fdroid:fdroid-index-v1:official:fake',
  'source': 'refreshed',
  'app_count': 3,
  'release_count': 3,
  'source_response_sha512': <Object?>['sha512:fake'],
  'provenance_schema_version': 'provider-response-provenance-v1',
  'diagnostics': <Object?>[],
};

Map<String, Object?> _fdroidPreviewJson() => <String, Object?>{
  'operation': 'fdroid.autogen.preview',
  'provider': 'fdroid',
  'endpoint_id': 'official',
  'endpoint_url': 'https://f-droid.org/repo',
  'target_repo_id': 'autogen',
  'target_repo_path': '/getter/repo/autogen',
  'summary': <String, Object?>{
    'candidate_count': 1,
    'skipped_count': 0,
    'write_count': 1,
    'delete_count': 0,
  },
  'candidates': <Object?>[
    <String, Object?>{
      'package_id': 'android/f-droid/app/org.fdroid.fdroid',
      'kind': 'android',
      'display_name': 'F-Droid',
      'installed_target': <String, Object?>{
        'kind': 'android_package',
        'package_name': 'org.fdroid.fdroid',
      },
      'action': 'create',
      'output_relative_path': 'android/f-droid/app/org.fdroid.fdroid',
      'content_hash': 'sha512:fake-fdroid',
      'content': '-- fake generated F-Droid content',
    },
  ],
  'skipped': <Object?>[],
  'diagnostics': <Object?>[],
};

Map<String, Object?> _githubPreviewJson() => <String, Object?>{
  'operation': 'github.autogen.preview',
  'provider': 'github',
  'api_base_url': 'https://api.github.com',
  'owner': 'DUpdateSystem',
  'repo': 'UpgradeAll',
  'cache_key': 'github:github-releases-v1:fake:DUpdateSystem/UpgradeAll',
  'source': 'cache',
  'target_repo_id': 'autogen',
  'target_repo_path': '/getter/repo/autogen',
  'summary': <String, Object?>{
    'candidate_count': 1,
    'skipped_count': 0,
    'write_count': 1,
    'delete_count': 0,
  },
  'candidates': <Object?>[
    <String, Object?>{
      'package_id':
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
      'kind': 'android',
      'display_name': 'UpgradeAll',
      'installed_target': <String, Object?>{
        'kind': 'android_package',
        'package_name': 'net.xzos.upgradeall',
      },
      'action': 'create',
      'output_relative_path':
          'android/github/DUpdateSystem/UpgradeAll/net.xzos.upgradeall',
      'content_hash': 'sha512:fake-github',
      'content': '-- fake generated GitHub content',
    },
  ],
  'skipped': <Object?>[],
  'diagnostics': <Object?>[],
};

Map<String, Object?> _previewJson() => <String, Object?>{
  'operation': 'installed.preview',
  'target_repo_id': 'autogen',
  'target_repo_path': '/getter/repo/autogen',
  'scan': <String, Object?>{
    'stats': <String, Object?>{
      'total_seen': 2,
      'returned': 1,
      'filtered_system': 1,
      'filtered_self': 0,
    },
    'diagnostics': <Object?>[],
  },
  'summary': <String, Object?>{
    'candidate_count': 1,
    'skipped_count': 0,
    'write_count': 1,
    'delete_count': 0,
  },
  'candidates': <Object?>[
    <String, Object?>{
      'package_id': 'android/app/com.example.autogen',
      'kind': 'android',
      'display_name': 'Example Autogen',
      'installed_target': <String, Object?>{
        'kind': 'android_package',
        'package_name': 'com.example.autogen',
      },
      'action': 'create',
      'output_relative_path': 'android/app/com.example.autogen',
      'content_hash': 'sha512:fake',
      'content': '-- fake generated content',
    },
  ],
  'skipped': <Object?>[],
  'diagnostics': <Object?>[],
};

Map<String, Object?> _startupSnapshotJson() => <String, Object?>{
  'format': 'getter-startup-snapshot',
  'version': 1,
  'bootstrap': <String, Object?>{
    'lifecycle': 'already_initialized',
    'data_dir': '/getter',
    'main_db': <String, Object?>{
      'path': '/getter/main.db',
      'contract_version': 1,
      'created_this_call': false,
    },
    'cache_db': <String, Object?>{
      'path': '/getter/cache.db',
      'contract_version': 1,
      'created_this_call': false,
    },
    'repo': '/getter/repo',
    'rc': '/getter/rc',
    'repo_metadata': '/getter/repo/metadata.jsonc',
    'diagnostics': <Object?>[
      <String, Object?>{
        'code': 'storage.main_migrations_applied',
        'message': 'Main storage schema migrations were applied',
      },
    ],
  },
  'setup': <String, Object?>{'state': 'ready'},
  'repositories': <Object?>[
    <String, Object?>{
      'id': 'official',
      'name': 'Official',
      'priority': 0,
      'api_version': 'v1',
      'path': null,
      'revision': null,
    },
  ],
  'apps': <Object?>[
    <String, Object?>{
      'package_id': 'android/org.fdroid.fdroid',
      'repository_id': 'official',
      'name': 'F-Droid',
      'favorite': true,
      'pin_version': null,
      'installed_target': <String, Object?>{
        'kind': 'android_package',
        'id': 'org.fdroid.fdroid',
      },
      'installed_version': '1.20.0',
      'effective_installed_version': '1.20.0',
      'latest_version': '1.21.0',
      'update_status': 'available',
      'warning': <String, Object?>{'free_network': false},
      'diagnostics': <Object?>[
        <String, Object?>{
          'code': 'provider.cache_miss',
          'message': 'No cached provider response',
        },
      ],
    },
  ],
  'update_count': 1,
  'diagnostics': <Object?>[
    <String, Object?>{
      'code': 'platform.partial_inventory',
      'message': 'One package could not be inspected',
    },
  ],
};
