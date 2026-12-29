import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:upgradeall/app/app_keys.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/runtime_logs_rpc.dart';
import 'package:upgradeall/features/settings/logs_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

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
    calls.add((method, Map<String, Object?>.of(params)));
    return handler(method, params);
  }
}

Map<String, Object?> _entry(
  int id,
  String level,
  String target,
  String message, {
  Map<String, Object?>? fields,
}) => <String, Object?>{
  'id': id,
  'timestamp': '2026-12-26T00:00:0${id % 10}.12${id % 10}Z',
  'level': level,
  'target': target,
  'message': message,
  'fields': ?fields,
};

Map<String, Object?> _page(
  List<Map<String, Object?>> entries, {
  required int nextSinceId,
  int dropped = 0,
  int? totalBuffered,
  int remaining = 0,
  int capacity = 1000,
  int? latestId,
}) => <String, Object?>{
  'entries': entries,
  'next_since_id': nextSinceId,
  'dropped_count': dropped,
  'total_buffered': totalBuffered ?? entries.length,
  'remaining': remaining,
  'capacity': capacity,
  'latest_id': latestId ?? nextSinceId,
};

/// In-memory stand-in for getter's ring buffer with the same query semantics.
class _FakeLogServer {
  _FakeLogServer(this.entries);

  final List<Map<String, Object?>> entries;
  int latestId = 0;
  int cleared = 0;
  Object? failWith;

  static const _ranks = <String>['trace', 'debug', 'info', 'warn', 'error'];

  Object? handle(String method, Map<String, Object?> params) {
    final failure = failWith;
    if (failure != null) throw failure;
    if (method == 'runtime.logs.clear') {
      final count = entries.length;
      entries.clear();
      cleared += count;
      return <String, Object?>{'cleared': count};
    }
    if (method != 'runtime.logs') {
      throw GetterRpcException(code: -32601, message: 'method not found');
    }
    final since = params['since_id'] as int?;
    final level = params['level'] as String?;
    final minRank = level == null ? 0 : _ranks.indexOf(level);
    final target = params['target'] as String?;
    final matches = entries.where((entry) {
      final id = entry['id']! as int;
      if (since != null && id <= since) return false;
      if (_ranks.indexOf(entry['level']! as String) < minRank) return false;
      if (target != null && !(entry['target']! as String).contains(target)) {
        return false;
      }
      return true;
    }).toList();
    final limit = (params['limit'] as int?) ?? 200;
    final List<Map<String, Object?>> page;
    final int next;
    if (since == null) {
      page = matches.length > limit
          ? matches.sublist(matches.length - limit)
          : matches;
      next = latestId;
    } else {
      page = matches.take(limit).toList();
      next = page.isEmpty ? since : page.last['id']! as int;
    }
    return _page(
      page,
      nextSinceId: next,
      totalBuffered: entries.length,
      latestId: latestId,
    );
  }
}

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

void main() {
  group('RuntimeLogsRpcClient', () {
    test(
      'runtime.logs sends only provided params and parses the page',
      () async {
        final rpc = _RecordingRpcClient(
          (method, params) => _page(
            <Map<String, Object?>>[
              _entry(
                4,
                'warn',
                'getter::download',
                'retrying',
                fields: {'attempt': 2, 'url': 'https://example.invalid/a.apk'},
              ),
              _entry(5, 'error', 'getter::provider::github', 'rate limited'),
            ],
            nextSinceId: 5,
            dropped: 1,
            totalBuffered: 7,
            remaining: 0,
            capacity: 1000,
            latestId: 5,
          ),
        );
        final client = RuntimeLogsRpcClient(rpc);

        final all = await client.fetchLogs();
        expect(rpc.calls.single.$1, 'runtime.logs');
        expect(rpc.calls.single.$2, isEmpty);
        expect(all.entries, hasLength(2));
        expect(all.entries.first.id, 4);
        expect(all.entries.first.level, RuntimeLogLevel.warn);
        expect(all.entries.first.fields, containsPair('attempt', 2));
        expect(all.entries.last.hasFields, isFalse);
        expect(all.nextSinceId, 5);
        expect(all.droppedCount, 1);
        expect(all.totalBuffered, 7);
        expect(all.capacity, 1000);
        expect(all.latestId, 5);

        await client.fetchLogs(
          sinceId: 5,
          minLevel: RuntimeLogLevel.warn,
          target: 'github',
          limit: 50,
        );
        expect(rpc.calls.last.$2, <String, Object?>{
          'since_id': 5,
          'level': 'warn',
          'target': 'github',
          'limit': 50,
        });
      },
    );

    test('runtime.logs.clear returns the cleared count', () async {
      final rpc = _RecordingRpcClient(
        (method, params) => <String, Object?>{'cleared': 12},
      );
      final cleared = await RuntimeLogsRpcClient(rpc).clearLogs();
      expect(cleared, 12);
      expect(rpc.calls.single.$1, 'runtime.logs.clear');
    });

    test('propagates JSON-RPC errors', () async {
      final rpc = _RecordingRpcClient((method, params) {
        throw const GetterRpcException(code: -32602, message: 'bad level');
      });
      await expectLater(
        RuntimeLogsRpcClient(rpc).fetchLogs(minLevel: RuntimeLogLevel.info),
        throwsA(isA<GetterRpcException>()),
      );
    });

    test('runtimeLogsRpcClientFor only resolves GetterRpcClient adapters', () {
      expect(runtimeLogsRpcClientFor(Object()), isNull);
      expect(runtimeLogsRpcClientFor(null), isNull);
      expect(
        runtimeLogsRpcClientFor(_RecordingRpcClient((m, p) => null)),
        isNotNull,
      );
    });

    test('plain text rendering includes fields', () {
      final entry = RuntimeLogEntry.fromJson(
        _entry(1, 'info', 'getter::sync', 'done', fields: {'repos': 3}),
      );
      expect(entry.toPlainText(), contains('INFO'));
      expect(entry.toPlainText(), contains('getter::sync: done'));
      expect(entry.toPlainText(), contains('repos=3'));
    });
  });

  group('LogsPage', () {
    late _FakeLogServer server;
    late _RecordingRpcClient rpc;

    setUp(() {
      server = _FakeLogServer(<Map<String, Object?>>[
        _entry(1, 'debug', 'getter::sync', 'debug detail'),
        _entry(2, 'info', 'getter::sync', 'sync finished'),
        _entry(
          3,
          'warn',
          'getter::download',
          'mirror failed',
          fields: {'mirror': 'ghproxy'},
        ),
        _entry(4, 'error', 'getter::provider::github', 'rate limited'),
      ])..latestId = 4;
      rpc = _RecordingRpcClient(server.handle);
    });

    Future<void> pumpLogs(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(LogsPage(client: RuntimeLogsRpcClient(rpc))),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('renders entries, badges, stats and expandable fields', (
      tester,
    ) async {
      await pumpLogs(tester);
      expect(find.byKey(AppKeys.logsRoute), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(1)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(4)), findsOneWidget);
      expect(find.text('sync finished'), findsOneWidget);
      expect(find.text('WARN'), findsOneWidget);
      expect(find.text('ERROR'), findsOneWidget);
      expect(find.text('4 of 1000 buffered'), findsOneWidget);
      expect(rpc.calls.first.$2, <String, Object?>{'limit': 500});

      expect(find.byKey(AppKeys.logsEntryFields(3)), findsNothing);
      await tester.tap(find.byKey(AppKeys.logsEntry(3)));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsEntryFields(3)), findsOneWidget);
      expect(find.textContaining('ghproxy'), findsOneWidget);
    });

    testWidgets('level chips request the matching minimum level', (
      tester,
    ) async {
      await pumpLogs(tester);
      await tester.tap(find.byKey(AppKeys.logsLevelWarn));
      await tester.pumpAndSettle();
      expect(rpc.calls.last.$2['level'], 'warn');
      expect(find.byKey(AppKeys.logsEntry(1)), findsNothing);
      expect(find.byKey(AppKeys.logsEntry(2)), findsNothing);
      expect(find.byKey(AppKeys.logsEntry(3)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(4)), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.logsLevelError));
      await tester.pumpAndSettle();
      expect(rpc.calls.last.$2['level'], 'error');
      expect(find.byKey(AppKeys.logsEntry(3)), findsNothing);
      expect(find.byKey(AppKeys.logsEntry(4)), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.logsLevelAll));
      await tester.pumpAndSettle();
      expect(rpc.calls.last.$2.containsKey('level'), isFalse);
      expect(find.byKey(AppKeys.logsEntry(1)), findsOneWidget);
    });

    testWidgets('search filters by target, message and fields locally', (
      tester,
    ) async {
      await pumpLogs(tester);
      final callsBefore = rpc.calls.length;
      await tester.enterText(find.byKey(AppKeys.logsSearch), 'GITHUB');
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsEntry(4)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(2)), findsNothing);

      await tester.enterText(find.byKey(AppKeys.logsSearch), 'ghproxy');
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsEntry(3)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(4)), findsNothing);

      await tester.enterText(find.byKey(AppKeys.logsSearch), 'nothing-here');
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsEmpty), findsOneWidget);
      expect(find.text('No logs match the current filters'), findsOneWidget);
      expect(rpc.calls.length, callsBefore);
    });

    testWidgets('tail polls incrementally with since_id and appends', (
      tester,
    ) async {
      await pumpLogs(tester);
      server.entries.add(
        _entry(5, 'info', 'getter::download', 'download done'),
      );
      server.latestId = 5;

      await tester.tap(find.byKey(AppKeys.logsTail));
      await tester.pumpAndSettle();
      expect(rpc.calls.last.$1, 'runtime.logs');
      expect(rpc.calls.last.$2['since_id'], 4);
      expect(find.byKey(AppKeys.logsEntry(5)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(2)), findsOneWidget);
      expect(find.text('5 of 1000 buffered'), findsOneWidget);

      // Tail keeps the active level filter.
      await tester.tap(find.byKey(AppKeys.logsLevelError));
      await tester.pumpAndSettle();
      server.entries
        ..add(_entry(6, 'info', 'getter::sync', 'sync again'))
        ..add(_entry(7, 'error', 'getter::sync', 'sync failed'));
      server.latestId = 7;
      await tester.tap(find.byKey(AppKeys.logsTail));
      await tester.pumpAndSettle();
      expect(rpc.calls.last.$2['since_id'], 5);
      expect(rpc.calls.last.$2['level'], 'error');
      expect(find.byKey(AppKeys.logsEntry(7)), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(6)), findsNothing);
    });

    testWidgets('tail reports dropped entries', (tester) async {
      rpc = _RecordingRpcClient((method, params) {
        if (params.containsKey('since_id')) {
          return _page(
            <Map<String, Object?>>[_entry(9, 'info', 'getter::sync', 'later')],
            nextSinceId: 9,
            dropped: 3,
            totalBuffered: 2,
          );
        }
        return server.handle(method, params);
      });
      await pumpLogs(tester);
      await tester.tap(find.byKey(AppKeys.logsTail));
      await tester.pumpAndSettle();
      expect(find.textContaining('3 dropped since last poll'), findsOneWidget);
    });

    testWidgets('clear asks for confirmation, clears and reloads', (
      tester,
    ) async {
      await pumpLogs(tester);
      await tester.tap(find.byKey(AppKeys.logsClear));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsClearDialog), findsOneWidget);

      // Cancel keeps the logs.
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        rpc.calls.where((call) => call.$1 == 'runtime.logs.clear'),
        isEmpty,
      );
      expect(find.byKey(AppKeys.logsEntry(2)), findsOneWidget);

      await tester.tap(find.byKey(AppKeys.logsClear));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.logsClearConfirm));
      await tester.pumpAndSettle();
      expect(
        rpc.calls.where((call) => call.$1 == 'runtime.logs.clear'),
        hasLength(1),
      );
      expect(server.cleared, 4);
      expect(find.text('Cleared 4 log messages'), findsOneWidget);
      expect(find.byKey(AppKeys.logsEntry(2)), findsNothing);
      expect(find.byKey(AppKeys.logsEmpty), findsOneWidget);
      expect(find.text('0 of 1000 buffered'), findsOneWidget);
    });

    testWidgets('copy puts the visible logs on the clipboard', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpLogs(tester);
      await tester.enterText(find.byKey(AppKeys.logsSearch), 'sync');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(AppKeys.logsCopy));
      await tester.pumpAndSettle();
      expect(copied, isNotNull);
      expect(copied, contains('sync finished'));
      expect(copied, isNot(contains('rate limited')));
      expect(find.text('Copied 2 log messages'), findsOneWidget);
    });

    testWidgets('shows an error state with retry when loading fails', (
      tester,
    ) async {
      server.failWith = const GetterRpcException(
        code: -32603,
        message: 'bridge down',
      );
      await pumpLogs(tester);
      expect(find.byKey(AppKeys.logsError), findsOneWidget);
      expect(find.textContaining('bridge down'), findsOneWidget);

      server.failWith = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byKey(AppKeys.logsError), findsNothing);
      expect(find.byKey(AppKeys.logsEntry(2)), findsOneWidget);
    });

    testWidgets('shows the empty state when the buffer is empty', (
      tester,
    ) async {
      server.entries.clear();
      server.latestId = 0;
      await pumpLogs(tester);
      expect(find.byKey(AppKeys.logsEmpty), findsOneWidget);
      expect(find.text('No logs yet'), findsOneWidget);
    });

    testWidgets(
      'without a JSON-RPC getter the page explains it is unavailable',
      (tester) async {
        await tester.pumpWidget(_app(LogsPage(getter: Object())));
        await tester.pumpAndSettle();
        expect(find.byKey(AppKeys.logsEmpty), findsOneWidget);
        expect(find.byKey(AppKeys.logsRefresh), findsNothing);
        expect(rpc.calls, isEmpty);
      },
    );
  });
}
