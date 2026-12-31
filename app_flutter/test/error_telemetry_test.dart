import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/telemetry/error_telemetry.dart';

class _RecordingSink implements TelemetrySink {
  final List<Map<String, Object?>> reports = <Map<String, Object?>>[];

  @override
  Future<void> recordError({
    required String message,
    String? stackTrace,
    required bool fatal,
    required Map<String, String> keys,
  }) async {
    reports.add(<String, Object?>{
      'message': message,
      'stackTrace': stackTrace,
      'fatal': fatal,
      'keys': keys,
    });
  }
}

void main() {
  group('shouldReportTelemetryError', () {
    test('skips Lua syntax errors in user/repository rule scripts', () {
      const samples = <String>[
        "Lua runtime error in repo/packages/foo/9999.lua: repo/packages/foo/9999.lua:3: unexpected symbol near ')'",
        "[string \"custom.lua\"]:2: 'end' expected near '<eof>'",
        "[string \"custom.lua\"]:4: '<eof>' expected near 'then'",
        "custom.lua:1: unfinished string near '\"abc'",
        "custom.lua:7: malformed number near '1e'",
        "custom.lua:2: 'then' expected near 'x'",
      ];
      for (final sample in samples) {
        expect(
          shouldReportTelemetryError(sample, code: 'package.eval_error'),
          isFalse,
          reason: sample,
        );
      }
    });

    test('reports builtin Lua failures even when wrapped as eval errors', () {
      const tls =
          'builtin/luaclass/http_cache.lua:308: provider refresh failed: io: unexpected error: failed to call native verifier: Error';
      expect(
        shouldReportTelemetryError(
          'Lua runtime error: $tls',
          code: 'package.eval_error',
        ),
        isTrue,
      );
      expect(
        shouldReportTelemetryError(
          'builtin/luaclass/init.lua:12: unexpected symbol near \'x\'',
        ),
        isTrue,
        reason:
            'syntax errors inside builtin scripts mean the runtime is broken',
      );
    });

    test('reports Lua runtime errors in user scripts', () {
      expect(
        shouldReportTelemetryError(
          "Lua runtime error in custom.lua: custom.lua:5: attempt to index a nil value (global 'http')",
          code: 'startup.package_eval_failed',
        ),
        isTrue,
      );
    });

    test('reports host, bridge and Dart errors', () {
      expect(shouldReportTelemetryError('io: connection reset'), isTrue);
      expect(shouldReportTelemetryError('tls handshake failed'), isTrue);
      expect(shouldReportTelemetryError('jni error: class not found'), isTrue);
      expect(shouldReportTelemetryError('thread panicked at getter'), isTrue);
      expect(
        shouldReportTelemetryError(
          'Getter native bridge returned an empty response',
          code: 'bridge.empty_response',
        ),
        isTrue,
      );
      expect(shouldReportTelemetryError('Bad state: No element'), isTrue);
      expect(
        shouldReportTelemetryError('Null check operator used on a null value'),
        isTrue,
      );
    });

    test('skips informational cache-miss diagnostics only', () {
      expect(
        shouldReportTelemetryError(
          'Not checked yet',
          code: 'startup.provider_cache_miss',
        ),
        isFalse,
      );
    });
  });

  group('ErrorTelemetry', () {
    test(
      'forwards reportable errors with keys and skips syntax errors',
      () async {
        final sink = _RecordingSink();
        final telemetry = ErrorTelemetry(sink: sink);
        await telemetry.record(
          "custom.lua:3: unexpected symbol near ')'",
          null,
          code: 'package.eval_error',
        );
        await telemetry.record(
          'builtin/luaclass/http_cache.lua:308: provider refresh failed: io: unexpected error: failed to call native verifier: Error',
          null,
          code: 'startup.package_eval_failed',
          keys: <String, String>{'package_id': 'demo'},
          source: 'getter_diagnostic',
        );
        await telemetry.record(StateError('broken widget'), StackTrace.current);
        expect(sink.reports, hasLength(2));
        final first = sink.reports.first;
        expect(first['message'], contains('failed to call native verifier'));
        final keys = first['keys']! as Map<String, String>;
        expect(keys['error_code'], 'startup.package_eval_failed');
        expect(keys['package_id'], 'demo');
        expect(keys['source'], 'getter_diagnostic');
        expect(keys['platform'], isNotEmpty);
        expect(sink.reports.last['message'], contains('broken widget'));
      },
    );

    test('rate limits identical errors inside the window', () async {
      var now = DateTime(2027, 1, 1);
      final sink = _RecordingSink();
      final telemetry = ErrorTelemetry(
        sink: sink,
        limiter: TelemetryRateLimiter(
          window: const Duration(minutes: 5),
          clock: () => now,
        ),
      );
      const message =
          'builtin/luaclass/http_cache.lua:308: provider refresh failed: failed to call native verifier';
      for (var i = 0; i < 40; i++) {
        await telemetry.record(
          message,
          null,
          code: 'startup.package_eval_failed',
        );
      }
      // Same failure at a different line still counts as a repeat.
      await telemetry.record(
        message.replaceFirst(':308:', ':309:'),
        null,
        code: 'startup.package_eval_failed',
      );
      expect(sink.reports, hasLength(1));
      await telemetry.record('different failure', null);
      expect(sink.reports, hasLength(2));
      now = now.add(const Duration(minutes: 6));
      await telemetry.record(
        message,
        null,
        code: 'startup.package_eval_failed',
      );
      expect(sink.reports, hasLength(3));
    });
  });
}
