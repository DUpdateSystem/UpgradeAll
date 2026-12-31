import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/app/app_settings.dart';
import 'package:upgradeall/data/getter_config_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/features/config/config_overview_page.dart';
import 'package:upgradeall/features/config/hooks_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/main.dart';

/// Minimal getter config RPC for the configuration and hooks pages.
class _ConfigRpc implements GetterRpcClient {
  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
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
                'values': <String>['stable', '~beta', '~prerelease'],
              },
              'widget': 'chips',
            },
            <String, Object?>{
              'name': 'FEATURES',
              'type': 'incremental_list',
              'item': <String, Object?>{
                'type': 'enum',
                'values': <String>['userpriv', 'test'],
              },
              'locked_on': <String>['userpriv'],
              'widget': 'chips',
            },
            <String, Object?>{
              'name': 'MAKEOPTS',
              'type': 'string',
              'widget': 'slider',
              'range': <String, Object?>{'min': 1, 'max': 16},
            },
          ],
          'readonly_variables': <Object?>[],
          'files': <Object?>[],
          'hooks': <Object?>[],
        };
      case 'config.classify':
        return <String, Object?>{
          'files': <Object?>[
            for (final (path, kind) in <(String, String)>[
              ('etc/portage/make.conf.lua', 'make.conf'),
              ('etc/portage/package.mask', 'package.mask'),
              ('etc/portage/repos.conf', 'repos.conf'),
            ])
              <String, Object?>{
                'path': path,
                'kind': kind,
                'mode': 'simple',
                'exists': true,
                'readonly': false,
                'hidden': false,
                'reasons': <Object?>[],
              },
          ],
        };
      case 'config.get':
        return <String, Object?>{
          'values': <String, Object?>{
            'ACCEPT_KEYWORDS': <String, Object?>{
              'raw': 'stable ~beta',
              'tokens': <String>['stable', '~beta'],
            },
            'FEATURES': <String, Object?>{
              'raw': 'userpriv',
              'tokens': <String>['userpriv'],
            },
            'GENTOO_MIRRORS': <String>[],
            'MAKEOPTS': <String, Object?>{
              'raw': '-j4',
              'parallel_jobs': 4,
              'effective_jobs': 4,
            },
            'http_proxy': null,
            'https_proxy': null,
          },
        };
      case 'file.read':
        return <String, Object?>{
          'path': params['path'],
          'kind': 'make.conf',
          'mode': 'simple',
          'bytes': 'return {}',
          'base_hash': 'h-1',
          'readonly': false,
          'reasons': <Object?>[],
        };
      case 'hooks.list':
        return <String, Object?>{
          'exposed_phases': <String>['pkg_setup', 'postsync'],
          'files': <Object?>[
            <String, Object?>{
              'file': 'etc/portage/postsync.d/10-demo.lua',
              'path': 'etc/portage/postsync.d/10-demo.lua',
              'kind': 'postsync',
              'mode': 'advanced',
              'enabled': true,
              'hidden': false,
              'base_hash': 'hk-1',
              'valid': true,
              'diagnostics': <Object?>[],
              'functions': <Object?>[
                <String, Object?>{
                  'name': 'postsync',
                  'phase': 'postsync',
                  'file': 'etc/portage/postsync.d/10-demo.lua',
                  'line': 1,
                  'enabled': true,
                  'file_enabled': true,
                  'function_enabled': true,
                  'may_abort': true,
                  'status': 'exposed',
                },
              ],
            },
          ],
        };
    }
    throw GetterRpcException(code: -32601, message: 'unsupported $method');
  }
}

Widget _zhApp(Widget home) => MaterialApp(
  locale: const Locale('zh'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// Collects every visible text string in the current widget tree.
List<String> _visibleTexts(WidgetTester tester) => <String>[
  for (final widget in tester.widgetList<Text>(find.byType(Text)))
    widget.data ?? widget.textSpan?.toPlainText() ?? '',
  for (final widget in tester.widgetList<RichText>(find.byType(RichText)))
    widget.text.toPlainText(),
];

void _expectNoneOf(WidgetTester tester, List<String> forbidden) {
  final texts = _visibleTexts(tester);
  for (final phrase in forbidden) {
    final hits = texts.where((t) => t.contains(phrase)).toList();
    expect(hits, isEmpty, reason: 'Unexpected "$phrase" in Chinese UI: $hits');
  }
}

Future<void> _scrollThrough(WidgetTester tester, void Function() check) async {
  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 12; i++) {
    check();
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
  }
  check();
}

const List<String> _englishSettingsPhrases = <String>[
  'Backup & restore',
  'Export or restore',
  'Background checks',
  'Background & notifications',
  'Loading background',
  'Check interval',
  'Wi-Fi only',
  'Only while charging',
  'Notify about updates',
  'Run check now',
  'APK installer',
  'Installation',
  'Delete downloaded file',
  'Access token',
  'Edit device',
  'Test connection',
  'View packages',
  'Configuration & hooks',
  'Hooks',
];

void main() {
  test('app_en.arb and app_zh.arb have identical keys and translated zh', () {
    final en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, Object?>;
    final zh =
        jsonDecode(File('lib/l10n/app_zh.arb').readAsStringSync())
            as Map<String, Object?>;
    final enKeys = en.keys.where((k) => !k.startsWith('@')).toSet();
    final zhKeys = zh.keys.where((k) => !k.startsWith('@')).toSet();
    expect(enKeys.difference(zhKeys), isEmpty, reason: 'missing in zh');
    expect(zhKeys.difference(enKeys), isEmpty, reason: 'extra in zh');

    final han = RegExp(r'[\u4e00-\u9fff]');
    const allowedLatin = <String>{
      'appTitle',
      'addPackageInputHint',
      'configEditorSyntaxLua',
      'configEditorSyntaxIni',
      'configEditorSyntaxDiff',
      'configEditorSyntaxPortage',
      'filterMagisk',
      'installMethodShizuku',
      'installShizukuTitle',
      'taskFailureDetail',
      'percent',
      'progressBytes',
      'platformFreeBsd',
      'syspkgFreeBsdPorts',
      'syspkgVersionUpdate',
      // Format-only templates: placeholders and punctuation.
      'backupWarningItem',
      'backupDateTime',
    };
    final untranslated = <String>[
      for (final key in enKeys)
        if (en[key] is String &&
            zh[key] is String &&
            RegExp('[A-Za-z]{3,}').hasMatch(zh[key]! as String) &&
            !han.hasMatch(zh[key]! as String) &&
            !allowedLatin.contains(key))
          key,
    ];
    expect(untranslated, isEmpty, reason: 'zh values without Chinese');
  });

  test('zh strings avoid internal syntax and raw ids', () {
    final zh =
        jsonDecode(File('lib/l10n/app_zh.arb').readAsStringSync())
            as Map<String, Object?>;
    final jargon = RegExp(
      r'# pin-version|# tags:|# note:|free_network|allow_free_network|'
      r'base_hash|runtime\.logs|package\.mask|package\.accept_keywords|'
      r'world_sets|pin_version|JSON-RPC|schema|候选版本',
    );
    final hits = <String>[
      for (final entry in zh.entries)
        if (!entry.key.startsWith('@') &&
            entry.value is String &&
            jargon.hasMatch(entry.value! as String))
          '${entry.key}: ${entry.value}',
    ];
    expect(hits, isEmpty);
  });

  testWidgets('settings page is fully localized in Chinese', (tester) async {
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()..setLocaleOverride(const Locale('zh'));
    await tester.pumpWidget(UpgradeAllApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();
    expect(find.byKey(AppKeys.settingsRoute), findsOneWidget);

    final seen = <String>{};
    await _scrollThrough(tester, () {
      seen.addAll(_visibleTexts(tester));
      _expectNoneOf(tester, _englishSettingsPhrases);
    });
    for (final expected in <String>[
      '备份与恢复',
      '后台检查与通知',
      '设备',
      '安装方式',
      '高级设置与脚本',
      '自定义脚本',
      '日志',
    ]) {
      expect(seen, contains(expected), reason: 'missing $expected');
    }
  });

  testWidgets('backup page is localized in Chinese', (tester) async {
    tester.view.physicalSize = const Size(500, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final settings = AppSettings()..setLocaleOverride(const Locale('zh'));
    await tester.pumpWidget(UpgradeAllApp(settings: settings));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AppKeys.openSettings).first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(AppKeys.openBackup),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.byKey(AppKeys.openBackup));
    await tester.pumpAndSettle();
    expect(find.text('备份与恢复'), findsOneWidget);
    expect(find.text('导出备份'), findsOneWidget);
    expect(find.text('从文件恢复'), findsOneWidget);
    _expectNoneOf(tester, <String>[
      'Backup & restore',
      'Export backup',
      'Restore from file',
      'Local backup',
      'Server URL',
      'etc/portage',
      'world_sets',
    ]);
  });

  testWidgets('configuration and hooks pages are localized in Chinese', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = GetterConfigRpcClient(_ConfigRpc());
    await tester.pumpWidget(_zhApp(ConfigOverviewPage(client: client)));
    await tester.pumpAndSettle();
    expect(find.text('通用更新设置'), findsWidgets);
    expect(find.text('已追踪的应用'), findsOneWidget);
    expect(find.text('正式版'), findsOneWidget);
    expect(find.text('测试版'), findsOneWidget);
    expect(find.text('忽略更新的应用'), findsOneWidget);
    _expectNoneOf(tester, <String>[
      'make.conf',
      'ACCEPT_KEYWORDS',
      'FEATURES',
      'http_proxy',
      'package.mask',
      'repos.conf',
      'World',
      'stable',
      'userpriv',
    ]);

    await tester.pumpWidget(_zhApp(HooksPage(client: client)));
    await tester.pumpAndSettle();
    expect(find.text('自定义脚本'), findsWidgets);
    expect(find.text('同步来源后'), findsWidgets);
    _expectNoneOf(tester, <String>[
      'postsync',
      'pkg_setup',
      'etc/portage',
      'Hooks',
    ]);
  });
}
