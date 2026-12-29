import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/host_bridge_client.dart';
import 'package:upgradeall/data/provider_setup_rpc.dart';
import 'package:upgradeall/features/sources/provider_setup_section.dart';
import 'package:upgradeall/features/sources/provider_setup_sheet.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeHostBridge implements HostBridgeClient {
  _FakeHostBridge({
    HostPlayWebLoginResult? webLoginResult,
    Map<String, Object?>? rootDetectResult,
  }) : webLoginResult =
           webLoginResult ??
           const HostPlayWebLoginResult(
             ok: true,
             emailMasked: 'u***@gmail.com',
           ),
       rootDetectResult =
           rootDetectResult ??
           const <String, Object?>{
             'root': true,
             'detected': true,
             'manager': 'kernelsu',
           };

  final HostPlayWebLoginResult webLoginResult;
  final Map<String, Object?> rootDetectResult;
  int webLoginCalls = 0;
  int rootDetectCalls = 0;

  @override
  Future<bool> hasSecret(String ref) async => false;

  @override
  Future<HostPlayWebLoginResult> playLaunchWebLogin() async {
    webLoginCalls++;
    return webLoginResult;
  }

  @override
  Future<Map<String, Object?>> playProbeAnonymous() async =>
      const <String, Object?>{'ok': true};

  @override
  Future<Map<String, Object?>> playReset() async => const <String, Object?>{
    'ok': true,
  };

  @override
  Future<Map<String, Object?>> playStatus() async => const <String, Object?>{
    'ok': true,
  };

  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) async {
    rootDetectCalls++;
    return rootDetectResult;
  }

  @override
  Future<Map<String, Object?>> rootListModules() async =>
      const <String, Object?>{'ok': true, 'modules': <Object?>[]};

  @override
  Future<Map<String, Object?>> installApkSession({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};

  @override
  Future<Map<String, Object?>> installMagiskModule({
    required String zipPath,
    String? manager,
    String? taskId,
  }) async => const <String, Object?>{'status': 'success'};

  @override
  Future<Map<String, Object?>> installExportSaf({
    required String path,
    String? suggestedName,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'success'};

  @override
  Future<Map<String, Object?>> installOpenExternal({
    required String path,
    String? mimeType,
  }) async => const <String, Object?>{'status': 'handed_off'};

  @override
  Future<Map<String, Object?>> installRootApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installShizukuApk({
    required List<String> apkPaths,
    String? taskId,
    String? packageName,
  }) async => const <String, Object?>{'status': 'success'};
  @override
  Future<Map<String, Object?>> installPreferences() async =>
      const <String, Object?>{
        'installer_method': 'system',
        'auto_delete_staged_artifact': false,
      };
  @override
  Future<Map<String, Object?>> setInstallPreferences({
    String? installerMethod,
    bool? autoDeleteStagedArtifact,
  }) async => <String, Object?>{
    'installer_method': installerMethod ?? 'system',
    'auto_delete_staged_artifact': autoDeleteStagedArtifact ?? false,
  };
  @override
  Future<Map<String, Object?>> shizukuStatus() async => const <String, Object?>{
    'state': 'not_installed',
    'ready': false,
  };
  @override
  Future<Map<String, Object?>> shizukuRequestPermission() async =>
      const <String, Object?>{'state': 'not_installed', 'ready': false};

  @override
  Future<Map<String, Object?>> backgroundCheckConfig() async =>
      const <String, Object?>{'ok': false, 'error_code': 'unavailable'};
  @override
  Future<Map<String, Object?>> setBackgroundCheckConfig({
    bool? enabled,
    int? intervalHours,
    bool? wifiOnly,
    bool? chargingOnly,
    bool? requireBatteryNotLow,
    bool? notifyUpdates,
  }) => backgroundCheckConfig();
  @override
  Future<Map<String, Object?>> runBackgroundCheckNow() async =>
      const <String, Object?>{'scheduled': false};
  @override
  Future<Map<String, Object?>> notificationPermissionStatus() async =>
      const <String, Object?>{'granted': true};
  @override
  Future<Map<String, Object?>> requestNotificationPermission() =>
      notificationPermissionStatus();
  @override
  Future<Map<String, Object?>> syncForegroundDownloadService({
    required int activeCount,
    int? percent,
    List<String> labels = const <String>[],
  }) async => <String, Object?>{'running': activeCount > 0};
  @override
  Future<Map<String, Object?>> foregroundDownloadServiceStatus() async =>
      const <String, Object?>{'running': false};
  @override
  Future<String?> consumeLaunchDestination() async => null;
}

class _FakeSetupRpc implements GetterRpcClient {
  final Map<String, Map<String, Object?>> statuses =
      <String, Map<String, Object?>>{
        'coolapk': <String, Object?>{
          'provider_id': 'coolapk',
          'state': 'unconfigured',
          'capabilities': <String>['check_updates', 'download'],
        },
        'google_play': <String, Object?>{
          'provider_id': 'google_play',
          'state': 'ready',
          'active_mode': 'anonymous',
          'identity_label': 'anon-****99',
          'capabilities': <String>['check_updates', 'download_free'],
        },
        'custom_lua': <String, Object?>{
          'provider_id': 'custom_lua',
          'state': 'rate_limited',
          'retry_after_secs': 30,
          'capabilities': <String>['check_updates'],
        },
      };

  final List<String> calls = <String>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add(method);
    switch (method) {
      case 'provider.setup.list':
        return <String, Object?>{
          'providers': <Object?>[
            <String, Object?>{
              'provider_id': 'coolapk',
              'display_name': 'CoolApk',
              'modes': <Object?>[
                <String, Object?>{
                  'id': 'anonymous',
                  'title': 'Anonymous guest',
                  'privacy_level': 'anonymous',
                  'recommended': true,
                  'one_tap': true,
                  'capabilities': <String>['check_updates', 'download'],
                },
                <String, Object?>{
                  'id': 'fallback',
                  'title': 'Fallback sign-in',
                  'privacy_level': 'account',
                  'recommended': false,
                  'one_tap': false,
                },
              ],
              'secret_refs': <String>['coolapk.cookie'],
            },
            <String, Object?>{
              'provider_id': 'google_play',
              'display_name': 'Google Play',
              'modes': <Object?>[
                <String, Object?>{
                  'id': 'anonymous',
                  'title': 'Anonymous checkin',
                  'privacy_level': 'anonymous',
                  'recommended': true,
                  'one_tap': true,
                },
              ],
              'secret_refs': <String>['google_play.aas_token'],
            },
            <String, Object?>{
              'provider_id': 'custom_lua',
              'display_name': 'Custom Third-Party Source',
              'modes': <Object?>[
                <String, Object?>{
                  'id': 'guest',
                  'title': 'Guest',
                  'privacy_level': 'none',
                  'recommended': true,
                  'one_tap': true,
                },
              ],
            },
          ],
        };
      case 'provider.setup.status':
        return statuses[params['provider_id'] as String]!;
      case 'provider.setup.start':
        final pid = params['provider_id'] as String;
        return <String, Object?>{
          'session_id': 'sess-$pid',
          'provider_id': pid,
          'mode': params['mode'] ?? 'anonymous',
          'step': <String, Object?>{
            'kind': 'auto_action',
            'step_id': '$pid.auto',
            'title': 'Prepare guest identity',
            'action_id': 'coolapk.ensure_guest_device',
            'auto_proceed': true,
          },
          'status': statuses[pid]!,
        };
      case 'provider.setup.submit':
        statuses['coolapk'] = <String, Object?>{
          'provider_id': 'coolapk',
          'state': 'ready',
          'active_mode': 'anonymous',
          'identity_label': 'guest-****00',
          'capabilities': <String>['check_updates', 'download'],
        };
        return <String, Object?>{
          'provider_id': 'coolapk',
          'mode': 'anonymous',
          'step': <String, Object?>{
            'kind': 'done',
            'step_id': 'coolapk.done',
            'title': 'CoolApk ready',
            'active_mode': 'anonymous',
            'identity_label': 'guest-****00',
          },
          'status': statuses['coolapk']!,
        };
      case 'provider.setup.reset':
        final pid = params['provider_id'] as String;
        statuses[pid] = <String, Object?>{
          'provider_id': pid,
          'state': 'unconfigured',
        };
        return <String, Object?>{
          'provider_id': pid,
          'cleared_secret_refs': <String>['google_play.aas_token'],
          'status': statuses[pid]!,
        };
      default:
        return <String, Object?>{'cancelled': true};
    }
  }
}

Widget _wrap(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets(
    'ProviderSetupSection renders built-in + third-party Lua providers, quick-start skips wizard, reset works',
    (tester) async {
      final rpc = _FakeSetupRpc();
      await tester.pumpWidget(
        _wrap(ProviderSetupSection(client: ProviderSetupRpcClient(rpc))),
      );
      await tester.pumpAndSettle();

      // Both built-in and third-party Lua providers render identically.
      expect(find.byKey(AppKeys.providerSetupCard('coolapk')), findsOneWidget);
      expect(
        find.byKey(AppKeys.providerSetupCard('google_play')),
        findsOneWidget,
      );
      expect(
        find.byKey(AppKeys.providerSetupCard('custom_lua')),
        findsOneWidget,
      );
      expect(find.text('Custom Third-Party Source'), findsOneWidget);
      expect(find.text('Retry in 30s'), findsOneWidget);

      // One-tap anonymous quick-start runs start -> submit(auto_action) -> done without opening sheet.
      await tester.tap(find.byKey(AppKeys.providerSetupQuickStart('coolapk')));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.providerSetupSheet), findsNothing);
      expect(find.text('guest-****00'), findsOneWidget);
      expect(rpc.calls, contains('provider.setup.start'));
      expect(rpc.calls, contains('provider.setup.submit'));

      // Reset opens confirmation dialog and calls provider.setup.reset.
      final reset = find.byKey(AppKeys.providerSetupReset('google_play'));
      await tester.ensureVisible(reset);
      await tester.pumpAndSettle();
      await tester.tap(reset);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
      await tester.pumpAndSettle();
      expect(rpc.calls, contains('provider.setup.reset'));
      expect(find.text('anon-****99'), findsNothing);
    },
  );

  group('ProviderSetupStepView renders all 8 primitives', () {
    testWidgets('auto_action submits on button tap and autoProceed', (
      tester,
    ) async {
      final submitted = <Map<String, Object?>>[];
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const AutoActionSetupStep(
              stepId: 'a1',
              title: 'Ensure guest',
              actionId: 'coolapk.ensure_guest_device',
              autoProceed: true,
            ),
            busy: false,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      await tester.pump();
      expect(submitted, hasLength(1));
      expect(submitted.first['action'], 'coolapk.ensure_guest_device');
    });

    testWidgets('form validates required/pattern/secret and submits payload', (
      tester,
    ) async {
      final submitted = <Map<String, Object?>>[];
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const FormSetupStep(
              stepId: 'f1',
              title: 'Token setup',
              fields: <SetupFormField>[
                SetupFormField(
                  id: 'endpoint',
                  label: 'Endpoint',
                  kind: SetupFormFieldKind.text,
                  required: true,
                  pattern: r'^https://',
                ),
                SetupFormField(
                  id: 'token',
                  label: 'Token',
                  kind: SetupFormFieldKind.secret,
                  required: true,
                  secretRef: 'github.pat',
                ),
                SetupFormField(
                  id: 'channel',
                  label: 'Channel',
                  kind: SetupFormFieldKind.select,
                  defaultValue: 'stable',
                  options: <SetupFormSelectOption>[
                    SetupFormSelectOption(value: 'stable', label: 'Stable'),
                    SetupFormSelectOption(value: 'beta', label: 'Beta'),
                  ],
                ),
                SetupFormField(
                  id: 'beta_opt',
                  label: 'Allow beta',
                  kind: SetupFormFieldKind.toggle,
                  defaultValue: false,
                ),
              ],
              actions: <SetupAction>[
                SetupAction(
                  id: 'save',
                  label: 'Save',
                  style: SetupActionStyle.primary,
                ),
              ],
            ),
            busy: false,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );

      // Invalid URL + empty secret fails validation.
      await tester.enterText(
        find.byKey(AppKeys.providerSetupField('endpoint')),
        'http://insecure.example',
      );
      await tester.tap(find.byKey(AppKeys.providerSetupSubmit));
      await tester.pumpAndSettle();
      expect(submitted, isEmpty);
      expect(
        find.text('Value does not match the required format.'),
        findsOneWidget,
      );
      expect(find.text('This field is required.'), findsOneWidget);

      // Valid input submits all fields and clears secret controller.
      await tester.enterText(
        find.byKey(AppKeys.providerSetupField('endpoint')),
        'https://api.example',
      );
      await tester.enterText(
        find.byKey(AppKeys.providerSetupField('token')),
        'ghp_secret_value',
      );
      await tester.tap(find.byKey(AppKeys.providerSetupField('beta_opt')));
      await tester.tap(find.byKey(AppKeys.providerSetupSubmit));
      await tester.pumpAndSettle();
      expect(submitted, hasLength(1));
      expect(submitted.first['endpoint'], 'https://api.example');
      expect(submitted.first['token'], 'ghp_secret_value');
      expect(submitted.first['channel'], 'stable');
      expect(submitted.first['beta_opt'], isTrue);
      final tokenField = tester.widget<TextFormField>(
        find.byKey(AppKeys.providerSetupField('token')),
      );
      expect(tokenField.controller!.text, isEmpty);
    });

    testWidgets(
      'oauth_or_web launches Play WebView login and submits complete',
      (tester) async {
        final submitted = <Map<String, Object?>>[];
        final bridge = _FakeHostBridge();
        await tester.pumpWidget(
          _wrap(
            ProviderSetupStepView(
              step: const OauthOrWebSetupStep(
                stepId: 'w1',
                title: 'Sign in with Google',
                url: 'https://accounts.google.com/EmbeddedSetup',
                capability: 'play.webview_login',
                secretRef: 'google_play.aas_token',
                captureHint: 'oauth_token',
                actions: <SetupAction>[
                  SetupAction(
                    id: 'complete',
                    label: 'Finish sign-in',
                    style: SetupActionStyle.primary,
                  ),
                ],
              ),
              busy: false,
              hostBridge: bridge,
              onSubmit: (input) async => submitted.add(input),
              onRetry: () async {},
              onFallbackMode: (_) async {},
              onSwitchMode: () async {},
              onReset: () async {},
              onDone: () {},
            ),
          ),
        );
        await tester.tap(find.byKey(AppKeys.providerSetupOpenWeb));
        await tester.pumpAndSettle();
        expect(bridge.webLoginCalls, 1);
        expect(submitted.single['action'], 'complete');
      },
    );

    testWidgets('oauth_or_web shows notice when WebView login cancelled', (
      tester,
    ) async {
      final submitted = <Map<String, Object?>>[];
      final bridge = _FakeHostBridge(
        webLoginResult: const HostPlayWebLoginResult(
          ok: false,
          cancelled: true,
          errorCode: 'cancelled',
        ),
      );
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const OauthOrWebSetupStep(
              stepId: 'w2',
              title: 'Sign in with Google',
              url: 'https://accounts.google.com/EmbeddedSetup',
              capability: 'play.webview_login',
            ),
            busy: false,
            hostBridge: bridge,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      await tester.tap(find.byKey(AppKeys.providerSetupOpenWeb));
      await tester.pumpAndSettle();
      expect(submitted, isEmpty);
      expect(
        find.text('Sign-in was cancelled. You can retry anytime.'),
        findsOneWidget,
      );
    });

    testWidgets('device_code_or_qr renders code, badges, and poll button', (
      tester,
    ) async {
      final submitted = <Map<String, Object?>>[];
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const DeviceCodeOrQrSetupStep(
              stepId: 'd1',
              title: 'Enter device code',
              userCode: 'WXYZ-9876',
              verificationUrl: 'https://github.com/login/device',
              pollIntervalSecs: 5,
              expiresInSecs: 600,
              actions: <SetupAction>[
                SetupAction(
                  id: 'poll',
                  label: 'I authorized',
                  style: SetupActionStyle.primary,
                ),
              ],
            ),
            busy: false,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      expect(find.text('WXYZ-9876'), findsOneWidget);
      expect(find.text('Expires in 600s'), findsOneWidget);
      expect(find.text('Checks every 5s'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.providerSetupSubmit));
      await tester.pumpAndSettle();
      expect(submitted.single['action'], 'poll');
    });

    testWidgets('host_capability probes root.detect and submits granted', (
      tester,
    ) async {
      final submitted = <Map<String, Object?>>[];
      final bridge = _FakeHostBridge();
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const HostCapabilitySetupStep(
              stepId: 'h1',
              title: 'Root optional',
              capability: 'root.detect_module_manager',
              reason: 'Detects Magisk / KernelSU / APatch',
              optional: true,
              actions: <SetupAction>[
                SetupAction(
                  id: 'detect',
                  label: 'Detect manager',
                  style: SetupActionStyle.primary,
                ),
                SetupAction(
                  id: 'readonly',
                  label: 'Read-only',
                  style: SetupActionStyle.secondary,
                ),
              ],
            ),
            busy: false,
            hostBridge: bridge,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      await tester.tap(find.byKey(AppKeys.providerSetupProbeHost));
      await tester.pumpAndSettle();
      expect(bridge.rootDetectCalls, 1);
      expect(submitted.single['status'], 'granted');
    });

    testWidgets('choice selects card and submits choice id', (tester) async {
      final submitted = <Map<String, Object?>>[];
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const ChoiceSetupStep(
              stepId: 'c1',
              title: 'Pick fallback',
              choices: <SetupChoice>[
                SetupChoice(
                  id: 'cookie',
                  label: 'Paste Cookie',
                  privacyLevel: SetupPrivacyLevel.account,
                  recommended: true,
                ),
                SetupChoice(
                  id: 'web_login',
                  label: 'WebView Login',
                  privacyLevel: SetupPrivacyLevel.account,
                ),
              ],
              actions: <SetupAction>[
                SetupAction(
                  id: 'continue',
                  label: 'Continue',
                  style: SetupActionStyle.primary,
                ),
              ],
            ),
            busy: false,
            onSubmit: (input) async => submitted.add(input),
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      await tester.tap(find.byKey(AppKeys.providerSetupChoice('web_login')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.providerSetupSubmit));
      await tester.pumpAndSettle();
      expect(submitted.single['choice'], 'web_login');
    });

    testWidgets('done renders redacted summary, switch mode, and reset', (
      tester,
    ) async {
      var switched = false;
      var resetCalled = false;
      var doneCalled = false;
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const DoneSetupStep(
              stepId: 'done1',
              title: 'All set',
              activeMode: 'anonymous',
              identityLabel: 'guest-****77',
              capabilities: <String>['check_updates', 'download'],
              preferences: <String, Object?>{'channel': 'stable'},
            ),
            busy: false,
            onSubmit: (_) async {},
            onRetry: () async {},
            onFallbackMode: (_) async {},
            onSwitchMode: () async => switched = true,
            onReset: () async => resetCalled = true,
            onDone: () => doneCalled = true,
          ),
        ),
      );
      expect(find.text('guest-****77'), findsOneWidget);
      expect(find.text('channel: stable'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.providerSetupDoneSwitchMode));
      await tester.tap(find.byKey(AppKeys.providerSetupDoneReset));
      await tester.tap(find.byKey(AppKeys.providerSetupSubmit));
      expect(switched, isTrue);
      expect(resetCalled, isTrue);
      expect(doneCalled, isTrue);
    });

    testWidgets('error renders code, retry, and fallback mode', (tester) async {
      var retried = false;
      String? fallback;
      await tester.pumpWidget(
        _wrap(
          ProviderSetupStepView(
            step: const ErrorSetupStep(
              stepId: 'e1',
              title: 'Anonymous rate limited',
              error: SetupErrorInfo(
                code: 'rate_limited',
                message: 'Too many requests',
                recoverable: true,
                fallbackMode: 'account',
              ),
            ),
            busy: false,
            onSubmit: (_) async {},
            onRetry: () async => retried = true,
            onFallbackMode: (mode) async => fallback = mode,
            onSwitchMode: () async {},
            onReset: () async {},
            onDone: () {},
          ),
        ),
      );
      expect(find.text('Error code: rate_limited'), findsOneWidget);
      expect(find.text('Too many requests'), findsOneWidget);
      await tester.tap(find.byKey(AppKeys.providerSetupFallback));
      await tester.tap(find.byKey(AppKeys.providerSetupRetry));
      expect(fallback, 'account');
      expect(retried, isTrue);
    });
  });
}
