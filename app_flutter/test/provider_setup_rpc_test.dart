import 'package:flutter_test/flutter_test.dart';

import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/provider_setup_rpc.dart';

class _RecordingRpcClient implements GetterRpcClient {
  _RecordingRpcClient(this.handler);

  final Object? Function(String method, Map<String, Object?> params) handler;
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
  group('ProviderSetupRpcClient', () {
    test('dispatches all 7 provider.setup.* RPC methods cleanly', () async {
      final rpc = _RecordingRpcClient((method, params) {
        return switch (method) {
          'provider.setup.list' => <String, Object?>{
            'providers': <Object?>[
              <String, Object?>{
                'provider_id': 'google_play',
                'display_name': 'Google Play',
                'modes': <Object?>[
                  <String, Object?>{
                    'id': 'account',
                    'title': 'Google account',
                    'privacy_level': 'account',
                    'recommended': false,
                    'one_tap': false,
                    'capabilities': <String>['check_updates', 'download_paid'],
                  },
                  <String, Object?>{
                    'id': 'anonymous',
                    'title': 'Anonymous checkin',
                    'privacy_level': 'anonymous',
                    'recommended': true,
                    'one_tap': true,
                    'capabilities': <String>['check_updates', 'download_free'],
                  },
                ],
                'secret_refs': <String>['google_play.aas_token'],
                'host_capabilities': <String>[
                  'play.anonymous_checkin',
                  'play.webview_login',
                ],
              },
            ],
          },
          'provider.setup.describe' => <String, Object?>{
            'provider_id': params['provider_id'],
            'display_name': 'GitHub',
            'modes': <Object?>[
              <String, Object?>{
                'id': 'token',
                'title': 'Token',
                'privacy_level': 'account',
              },
              <String, Object?>{
                'id': 'anonymous',
                'title': 'Anonymous',
                'privacy_level': 'none',
                'recommended': true,
                'one_tap': true,
              },
            ],
            'secret_refs': <String>['github.pat'],
          },
          'provider.setup.status' => <String, Object?>{
            'provider_id': params['provider_id'],
            'state': 'rate_limited',
            'active_mode': 'anonymous',
            'identity_label': 'guest-****1234',
            'capabilities': <String>['check_updates'],
            'secret_refs': <Object?>[
              <String, Object?>{
                'secret_ref': 'coolapk.cookie',
                'present': false,
              },
            ],
            'retry_after_secs': 45,
            'message': 'Try again later.',
          },
          'provider.setup.start' => <String, Object?>{
            'session_id': 'setup-1-abcd',
            'provider_id': params['provider_id'],
            'mode': params['mode'] ?? 'anonymous',
            'step': <String, Object?>{
              'kind': 'auto_action',
              'step_id': 's1',
              'title': 'Initialize guest',
              'action_id': 'coolapk.ensure_guest_device',
              'auto_proceed': true,
            },
            'status': <String, Object?>{
              'provider_id': params['provider_id'],
              'state': 'unconfigured',
            },
          },
          'provider.setup.submit' => <String, Object?>{
            'provider_id': 'coolapk',
            'mode': 'anonymous',
            'stored_secret_refs': <String>['coolapk.cookie'],
            'step': <String, Object?>{
              'kind': 'done',
              'step_id': 's2',
              'title': 'Ready',
              'active_mode': 'anonymous',
              'identity_label': 'guest-****1234',
              'capabilities': <String>['check_updates', 'download'],
              'preferences': <String, Object?>{'region': 'global'},
            },
            'status': <String, Object?>{
              'provider_id': 'coolapk',
              'state': 'ready',
              'active_mode': 'anonymous',
            },
          },
          'provider.setup.cancel' => <String, Object?>{'cancelled': true},
          'provider.setup.reset' => <String, Object?>{
            'provider_id': params['provider_id'],
            'cleared_secret_refs': <String>['coolapk.cookie'],
            'action_result': <String, Object?>{'ok': true},
            'status': <String, Object?>{
              'provider_id': params['provider_id'],
              'state': 'unconfigured',
            },
          },
          _ => throw StateError('Unexpected method $method'),
        };
      });

      final client = ProviderSetupRpcClient(rpc);

      final list = await client.list();
      expect(list, hasLength(1));
      // Modes sorted anonymous-first even when server sends account first.
      expect(list.first.modes.map((m) => m.id), <String>[
        'anonymous',
        'account',
      ]);
      expect(list.first.preferredMode?.id, 'anonymous');

      final described = await client.describe('github');
      expect(described.displayName, 'GitHub');
      expect(described.modes.first.privacyLevel, SetupPrivacyLevel.none);

      final status = await client.status('coolapk');
      expect(status.state, SetupStatusState.rateLimited);
      expect(status.retryAfterSecs, 45);
      expect(status.identityLabel, 'guest-****1234');
      expect(status.hasAnyStoredSecret, isFalse);

      final started = await client.start('coolapk', mode: 'anonymous');
      expect(started.sessionId, 'setup-1-abcd');
      expect(started.step, isA<AutoActionSetupStep>());

      final submitted = await client.submit('setup-1-abcd', <String, Object?>{
        'action': 'coolapk.ensure_guest_device',
      });
      expect(submitted.sessionId, isNull);
      expect(submitted.step, isA<DoneSetupStep>());
      expect(submitted.storedSecretRefs, <String>['coolapk.cookie']);
      expect(submitted.status.state, SetupStatusState.ready);

      expect(await client.cancel('setup-1-abcd'), isTrue);

      final reset = await client.reset('coolapk');
      expect(reset.clearedSecretRefs, <String>['coolapk.cookie']);
      expect(reset.status.state, SetupStatusState.unconfigured);

      expect(rpc.calls.map((c) => c.$1), <String>[
        'provider.setup.list',
        'provider.setup.describe',
        'provider.setup.status',
        'provider.setup.start',
        'provider.setup.submit',
        'provider.setup.cancel',
        'provider.setup.reset',
      ]);
    });

    test('round-trips all 8 SetupStep primitives', () {
      final rawSteps = <Map<String, Object?>>[
        <String, Object?>{
          'kind': 'auto_action',
          'step_id': 'auto1',
          'title': 'Auto',
          'action_id': 'coolapk.ensure_guest_device',
          'params': <String, Object?>{'dry_run': false},
          'auto_proceed': true,
          'actions': <Object?>[
            <String, Object?>{'id': 'run', 'label': 'Run', 'style': 'primary'},
          ],
        },
        <String, Object?>{
          'kind': 'form',
          'step_id': 'form1',
          'title': 'Form',
          'fields': <Object?>[
            <String, Object?>{
              'id': 'pat',
              'label': 'PAT',
              'kind': 'secret',
              'required': true,
              'secret_ref': 'github.pat',
              'help_url': 'https://github.com/settings/tokens',
            },
            <String, Object?>{
              'id': 'channel',
              'label': 'Channel',
              'kind': 'select',
              'required': false,
              'default_value': 'stable',
              'options': <Object?>[
                <String, Object?>{'value': 'stable', 'label': 'Stable'},
                <String, Object?>{'value': 'beta', 'label': 'Beta'},
              ],
            },
            <String, Object?>{
              'id': 'prerelease',
              'label': 'Include prerelease',
              'kind': 'toggle',
              'required': false,
              'default_value': true,
            },
          ],
        },
        <String, Object?>{
          'kind': 'oauth_or_web',
          'step_id': 'web1',
          'title': 'Web',
          'url': 'https://accounts.google.com/EmbeddedSetup',
          'capability': 'play.webview_login',
          'secret_ref': 'google_play.aas_token',
          'capture_hint': 'oauth_token',
        },
        <String, Object?>{
          'kind': 'device_code_or_qr',
          'step_id': 'dev1',
          'title': 'Device',
          'user_code': 'ABCD-1234',
          'verification_url': 'https://github.com/login/device',
          'qr_payload': 'https://github.com/login/device?user_code=ABCD-1234',
          'poll_interval_secs': 5,
          'expires_in_secs': 900,
        },
        <String, Object?>{
          'kind': 'host_capability',
          'step_id': 'cap1',
          'title': 'Root',
          'capability': 'root.detect_module_manager',
          'reason': 'Reads /data/adb/modules',
          'optional': true,
        },
        <String, Object?>{
          'kind': 'choice',
          'step_id': 'ch1',
          'title': 'Choice',
          'choices': <Object?>[
            <String, Object?>{
              'id': 'cookie',
              'label': 'Paste cookie',
              'description': 'Stored securely',
              'privacy_level': 'account',
              'recommended': true,
            },
          ],
        },
        <String, Object?>{
          'kind': 'done',
          'step_id': 'done1',
          'title': 'Done',
          'active_mode': 'anonymous',
          'identity_label': 'guest',
          'capabilities': <String>['check_updates'],
          'preferences': <String, Object?>{'dispenser_url': 'https://x.test'},
        },
        <String, Object?>{
          'kind': 'error',
          'step_id': 'err1',
          'title': 'Error',
          'error': <String, Object?>{
            'code': 'rate_limited',
            'message': 'Too many requests',
            'recoverable': true,
            'fallback_mode': 'account',
          },
        },
      ];

      for (final raw in rawSteps) {
        final parsed = SetupStep.fromJson(raw);
        expect(parsed.kind, raw['kind']);
        expect(SetupStep.fromJson(parsed.toJson()).toJson(), parsed.toJson());
      }
    });

    test('rejects unknown status/privacy/step values', () {
      expect(
        () => SetupPrivacyLevel.fromWire('plaintext'),
        throwsFormatException,
      );
      expect(() => SetupStatusState.fromWire('mystery'), throwsFormatException);
      expect(
        () => SetupStep.fromJson(<String, Object?>{
          'kind': 'layout_tree',
          'step_id': 'x',
          'title': 'Bad',
        }),
        throwsFormatException,
      );
    });
  });
}
