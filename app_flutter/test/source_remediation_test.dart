import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:upgradeall/data/source_remediation.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/remediation_card.dart';

Map<String, Object?> _githubRateLimitJson() => <String, Object?>{
  'schema_version': 1,
  'code': 'github.rate_limited_anonymous',
  'severity': 'warning',
  'title': <String, Object?>{
    'zh': 'GitHub 匿名请求已达上限',
    'en': 'GitHub rate limit reached',
  },
  'message': <String, Object?>{
    'zh': '当前 IP 每小时最多匿名检查 60 次。配置一个只读 PAT 可提升到 5000 次/小时。',
    'en':
        'Anonymous requests are limited to 60/hr per IP. Add a read-only PAT to raise it to 5,000/hr.',
  },
  'links': <Object?>[
    <String, Object?>{
      'label': <String, Object?>{
        'zh': '前往 GitHub 创建只读 Token',
        'en': 'Create read-only token on GitHub',
      },
      'url': 'https://github.com/settings/tokens/new?description=UpgradeAll',
    },
  ],
  'actions': <Object?>[
    <String, Object?>{
      'type': 'configure_secret',
      'primary': true,
      'label': <String, Object?>{
        'zh': '填写 GitHub PAT',
        'en': 'Enter GitHub PAT',
      },
      'secret': <String, Object?>{
        'key': 'github.pat',
        'title': <String, Object?>{
          'zh': 'GitHub Personal Access Token',
          'en': 'GitHub Personal Access Token',
        },
        'placeholder': 'ghp_... / github_pat_...',
        'help': <String, Object?>{
          'zh': '公开仓库无需勾选任何权限。',
          'en': 'No scopes needed for public repos.',
        },
        'retry_after_save': true,
      },
    },
  ],
};

Map<String, Object?> _gitlabAuthJson() => <String, Object?>{
  'schema_version': 1,
  'code': 'gitlab.auth_required',
  'severity': 'warning',
  'title': <String, Object?>{
    'zh': 'GitLab 仓库需要访问令牌',
    'en': 'GitLab access token required',
  },
  'message': <String, Object?>{
    'zh': '访问此 GitLab 项目返回了权限错误。配置只读 Private Token（read_api）后重试。',
    'en':
        'GitLab rejected this request. Add a read-only Private Token (read_api) and retry.',
  },
  'links': <Object?>[
    <String, Object?>{
      'label': <String, Object?>{
        'zh': '前往 GitLab 创建只读 Token',
        'en': 'Create read-only token on GitLab',
      },
      'url':
          'https://gitlab.com/-/user_settings/personal_access_tokens?name=UpgradeAll&scopes=read_api',
    },
  ],
  'actions': <Object?>[
    <String, Object?>{
      'type': 'configure_secret',
      'primary': true,
      'label': <String, Object?>{
        'zh': '填写 GitLab Token',
        'en': 'Enter GitLab Token',
      },
      'secret': <String, Object?>{
        'key': 'gitlab.private_token',
        'title': <String, Object?>{
          'zh': 'GitLab Private Token',
          'en': 'GitLab Private Token',
        },
        'placeholder': 'glpat-...',
        'help': <String, Object?>{
          'zh': '仅需勾选 read_api 只读权限。',
          'en': 'Only the read_api scope is needed.',
        },
        'retry_after_save': true,
      },
    },
  ],
};

Widget _wrap(Widget child, {Locale locale = const Locale('zh')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  group('SourceRemediation client-side security guardrails', () {
    test('parses valid GitHub PAT remediation and resolves locale', () {
      final rem = SourceRemediation.tryParse(
        _githubRateLimitJson(),
        expectedSourceId: 'github',
      );
      expect(rem, isNotNull);
      expect(rem!.title.resolve(const Locale('zh', 'CN')), 'GitHub 匿名请求已达上限');
      expect(rem.title.resolve(const Locale('fr')), 'GitHub rate limit reached');
      expect(rem.links.single.host, 'github.com');
      final action = rem.actions.single as ConfigureSecretAction;
      expect(action.key, 'github.pat');
      expect(action.providerId, 'github');
      expect(action.retryAfterSave, isTrue);
    });

    test('rejects unsafe non-https link URLs', () {
      for (final badUrl in <String>[
        'http://github.com/settings/tokens',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'data:text/html,hi',
        'https://user:pass@github.com/settings/tokens',
        'https://github.com/bad url',
      ]) {
        final raw = _githubRateLimitJson();
        ((raw['links'] as List<Object?>).first as Map<String, Object?>)['url'] =
            badUrl;
        expect(
          SourceRemediation.tryParse(raw, expectedSourceId: 'github'),
          isNull,
          reason: 'should reject $badUrl',
        );
      }
    });

    test('rejects cross-source secret and option keys', () {
      final raw = _githubRateLimitJson();
      (((raw['actions'] as List<Object?>).first as Map<String, Object?>)['secret']
              as Map<String, Object?>)['key'] =
          'gitlab.private_token';
      expect(
        SourceRemediation.tryParse(raw, expectedSourceId: 'github'),
        isNull,
      );
      // Even without explicit expectedSourceId, code prefix "github.*" blocks "gitlab.*"
      expect(SourceRemediation.tryParse(raw), isNull);

      final badOption = <String, Object?>{
        'schema_version': 1,
        'code': 'github.bad_opt',
        'severity': 'warning',
        'title': 'Bad option',
        'message': 'Cross-namespace option',
        'actions': <Object?>[
          <String, Object?>{
            'type': 'configure_option',
            'label': 'Change proxy',
            'option': <String, Object?>{
              'key': 'global.proxy',
              'title': 'Proxy',
            },
          },
        ],
      };
      expect(SourceRemediation.tryParse(badOption), isNull);
    });

    test('rejects unsupported schema_version', () {
      final raw = _githubRateLimitJson()..['schema_version'] = 2;
      expect(SourceRemediation.tryParse(raw), isNull);
    });

    test('RuntimeUpdateCheckResult extracts remediation from stale-cache diagnostic', () {
      final result = RuntimeUpdateCheckResult.fromJson(<String, Object?>{
        'package': <String, Object?>{
          'id': 'android/com.example.app',
          'name': 'Example',
          'repository': 'official',
        },
        'update': <String, Object?>{
          'package_id': 'android/com.example.app',
          'status': 'up_to_date',
          'actions': const <Object?>[],
        },
        'action': null,
        'provider_calls': <Object?>[
          <String, Object?>{
            'provider': 'github',
            'diagnostics': <Object?>[
              <String, Object?>{
                'code': 'provider.github.rate_limited',
                'message': 'rate limited',
                'remediation': _githubRateLimitJson(),
              },
            ],
          },
        ],
      });
      expect(result.remediation, isNotNull);
      expect(result.remediation!.code, 'github.rate_limited_anonymous');
    });
  });

  group('SourceRemediationCard widget', () {
    testWidgets(
      'renders GitHub PAT card with visible domain, opens masked dialog, saves secret and auto-retries',
      (WidgetTester tester) async {
        final rem = SourceRemediation.tryParse(_githubRateLimitJson())!;
        String? openedUrl;
        String? savedProvider;
        String? savedKey;
        String? savedValue;
        int retryCount = 0;

        await tester.pumpWidget(
          _wrap(
            SourceRemediationCard(
              remediation: rem,
              onOpenUrl: (url) async {
                openedUrl = url;
                return true;
              },
              onSaveSecret: (providerId, key, value) async {
                savedProvider = providerId;
                savedKey = key;
                savedValue = value;
              },
              onRetry: () async {
                retryCount += 1;
              },
            ),
            locale: const Locale('zh'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('GitHub 匿名请求已达上限'), findsOneWidget);
        expect(find.textContaining('(github.com)'), findsOneWidget);

        // Clicking link opens exact https:// URL
        await tester.tap(find.byKey(const ValueKey<String>('remediation.link.github.com')));
        await tester.pumpAndSettle();
        expect(
          openedUrl,
          'https://github.com/settings/tokens/new?description=UpgradeAll',
        );

        // Clicking "填写 GitHub PAT" opens masked secret dialog
        await tester.tap(find.text('填写 GitHub PAT'));
        await tester.pumpAndSettle();

        final inputFinder = find.byKey(const ValueKey<String>('remediation.secret.input'));
        expect(inputFinder, findsOneWidget);
        final textField = tester.widget<TextField>(inputFinder);
        expect(textField.obscureText, isTrue);
        expect(find.text('公开仓库无需勾选任何权限。'), findsOneWidget);

        await tester.enterText(inputFinder, 'ghp_test_token_123');
        await tester.tap(find.byKey(const ValueKey<String>('remediation.secret.save')));
        await tester.pumpAndSettle();

        expect(savedProvider, 'github');
        expect(savedKey, 'github.pat');
        expect(savedValue, 'ghp_test_token_123');
        expect(retryCount, 1);
      },
    );

    testWidgets(
      'renders GitLab token card with visible gitlab.com domain and saves gitlab.private_token',
      (WidgetTester tester) async {
        final rem = SourceRemediation.tryParse(_gitlabAuthJson())!;
        String? savedProvider;
        String? savedKey;
        String? savedValue;
        int retryCount = 0;

        await tester.pumpWidget(
          _wrap(
            SourceRemediationCard(
              remediation: rem,
              onSaveSecret: (providerId, key, value) async {
                savedProvider = providerId;
                savedKey = key;
                savedValue = value;
              },
              onRetry: () async {
                retryCount += 1;
              },
            ),
            locale: const Locale('en'),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('GitLab access token required'), findsOneWidget);
        expect(find.textContaining('(gitlab.com)'), findsOneWidget);

        await tester.tap(find.text('Enter GitLab Token'));
        await tester.pumpAndSettle();

        final inputFinder = find.byKey(const ValueKey<String>('remediation.secret.input'));
        await tester.enterText(inputFinder, 'glpat-example-secret');
        await tester.tap(find.byKey(const ValueKey<String>('remediation.secret.save')));
        await tester.pumpAndSettle();

        expect(savedProvider, 'gitlab');
        expect(savedKey, 'gitlab.private_token');
        expect(savedValue, 'glpat-example-secret');
        expect(retryCount, 1);
      },
    );
  });
}
