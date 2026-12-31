import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/telegram_auth_rpc.dart';
import 'package:upgradeall/features/autogen/autogen_url_parser.dart';
import 'package:upgradeall/features/sources/telegram_channel_setup_card.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeTelegramRpcClient implements GetterRpcClient {
  bool authorized = false;
  bool hasApiCredentials = false;
  String pendingStep = 'none';
  String? passwordHint;
  String? phoneMasked;
  bool require2fa = true;
  final List<String> calls = <String>[];

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add(method);
    switch (method) {
      case 'telegram.auth.status':
        return <String, Object?>{
          'authorized': authorized,
          'has_api_credentials': hasApiCredentials,
          'pending_step': pendingStep,
          'password_hint': passwordHint,
          'phone_masked': phoneMasked,
          'guide_url': kTelegramMyAppsUrl,
        };
      case 'telegram.auth.start_phone':
        hasApiCredentials = true;
        pendingStep = 'code';
        phoneMasked = '+8****00';
        return <String, Object?>{
          'status': 'code_required',
          'phone_masked': phoneMasked,
        };
      case 'telegram.auth.verify_code':
        if (require2fa) {
          pendingStep = 'password';
          passwordHint = 'my-cat';
          return <String, Object?>{
            'status': 'password_required',
            'password_hint': passwordHint,
          };
        }
        authorized = true;
        pendingStep = 'none';
        return <String, Object?>{'status': 'authorized'};
      case 'telegram.auth.verify_password':
        authorized = true;
        pendingStep = 'none';
        return <String, Object?>{'status': 'authorized'};
      case 'telegram.auth.logout':
        authorized = false;
        pendingStep = 'none';
        return <String, Object?>{'status': 'logged_out'};
      default:
        throw GetterRpcException(code: -32601, message: 'Unknown $method');
    }
  }
}

Widget _wrap(Widget child, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('parseTelegramChannelUrl', () {
    test('detects public, private, and invite Telegram channel formats', () {
      final p1 = parseTelegramChannelUrl('@upallci')!;
      expect(p1.kind, TelegramChannelKind.publicChannel);
      expect(p1.username, 'upallci');
      expect(p1.requiresMtproto, isFalse);

      final p2 = parseTelegramChannelUrl('https://t.me/s/UpAllCI/1024')!;
      expect(p2.kind, TelegramChannelKind.publicChannel);
      expect(p2.username, 'upallci');

      final p3 = parseTelegramChannelUrl('https://t.me/c/1234567890/42')!;
      expect(p3.kind, TelegramChannelKind.privateChannelId);
      expect(p3.channelId, 1234567890);
      expect(p3.requiresMtproto, isTrue);

      final p4 = parseTelegramChannelUrl('-1001234567890')!;
      expect(p4.kind, TelegramChannelKind.privateChannelId);
      expect(p4.channelId, 1234567890);

      final p5 = parseTelegramChannelUrl('https://t.me/+AbCdEf123')!;
      expect(p5.kind, TelegramChannelKind.inviteLink);
      expect(p5.inviteHash, 'AbCdEf123');
      expect(p5.requiresMtproto, isTrue);

      expect(parseTelegramChannelUrl('https://github.com/foo/bar'), isNull);
    });
  });

  group('TelegramChannelSetupCard', () {
    testWidgets(
      'highlights MTProto 模式（推荐） as FilledButton and switches modes',
      (tester) async {
        final rpc = _FakeTelegramRpcClient();
        await tester.pumpWidget(
          _wrap(TelegramChannelSetupCard(authClient: TelegramAuthRpcClient(rpc))),
        );
        await tester.pumpAndSettle();

        // Highlighted primary FilledButton with exact Chinese label
        final mtprotoBtn = find.byKey(TelegramChannelSetupCard.mtprotoModeButtonKey);
        expect(mtprotoBtn, findsOneWidget);
        expect(find.text('MTProto 模式（推荐）'), findsOneWidget);
        expect(tester.widget(mtprotoBtn), isA<FilledButton>());

        // Secondary OutlinedButton for anonymous mode
        final anonBtn = find.byKey(TelegramChannelSetupCard.anonymousModeButtonKey);
        expect(anonBtn, findsOneWidget);
        expect(find.text('免登录公开模式'), findsOneWidget);
        expect(tester.widget(anonBtn), isA<OutlinedButton>());

        // Guide card with my.telegram.org/apps visible in MTProto mode
        expect(find.byKey(TelegramChannelSetupCard.apiGuideCardKey), findsOneWidget);
        expect(find.textContaining('my.telegram.org/apps'), findsWidgets);

        // Switch to anonymous mode
        await tester.tap(anonBtn);
        await tester.pumpAndSettle();
        expect(find.byKey(TelegramChannelSetupCard.apiGuideCardKey), findsNothing);
        expect(find.textContaining('https://t.me/s/<channel>'), findsOneWidget);
      },
    );

    testWidgets(
      'validates user-supplied api_id/api_hash and completes 2FA login flow',
      (tester) async {
        final rpc = _FakeTelegramRpcClient();
        await tester.pumpWidget(
          _wrap(
            TelegramChannelSetupCard(authClient: TelegramAuthRpcClient(rpc)),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        // Empty api_id rejected before RPC call (no built-in credentials!)
        await tester.ensureVisible(find.text('Send login code'));
        await tester.tap(find.text('Send login code'));
        await tester.pumpAndSettle();
        expect(rpc.calls.where((m) => m == 'telegram.auth.start_phone'), isEmpty);
        expect(find.textContaining('api_id'), findsWidgets);

        // Enter valid api_id, api_hash, phone
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.apiIdFieldKey),
          '1234567',
        );
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.apiHashFieldKey),
          'abcdef0123456789',
        );
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.phoneFieldKey),
          '+8613800138000',
        );
        await tester.ensureVisible(find.text('Send login code'));
        await tester.tap(find.text('Send login code'));
        await tester.pumpAndSettle();
        expect(rpc.calls, contains('telegram.auth.start_phone'));

        // Verify login code -> triggers 2FA password step
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.codeFieldKey),
          '54321',
        );
        await tester.ensureVisible(find.text('Verify login code'));
        await tester.tap(find.text('Verify login code'));
        await tester.pumpAndSettle();
        expect(find.byKey(TelegramChannelSetupCard.passwordFieldKey), findsOneWidget);

        // Verify 2FA password -> authorized
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.passwordFieldKey),
          'secret-2fa',
        );
        await tester.ensureVisible(find.text('Verify 2FA password'));
        await tester.tap(find.text('Verify 2FA password'));
        await tester.pumpAndSettle();
        expect(find.text('Sign out'), findsOneWidget);

        // Live channel URL detection
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.channelInputFieldKey),
          'https://t.me/c/987654321',
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Detected private channel (t.me/c/987654321)'), findsOneWidget);
      },
    );

    testWidgets(
      'Esc with unsaved input opens confirmation dialog and second Esc only closes dialog',
      (tester) async {
        final rpc = _FakeTelegramRpcClient();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          body: SingleChildScrollView(
                            child: TelegramChannelSetupCard(
                              authClient: TelegramAuthRpcClient(rpc),
                            ),
                          ),
                        ),
                      ),
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        // Type unsaved text into api_id
        await tester.enterText(
          find.byKey(TelegramChannelSetupCard.apiIdFieldKey),
          '99999',
        );
        await tester.pumpAndSettle();

        // First Esc opens confirmation dialog (does NOT pop route)
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Telegram 配置尚未保存'), findsOneWidget);

        // Second Esc only closes dialog, stays on edit page!
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Telegram 配置尚未保存'), findsNothing);
        expect(find.byKey(TelegramChannelSetupCard.apiIdFieldKey), findsOneWidget);
      },
    );
  });
}
