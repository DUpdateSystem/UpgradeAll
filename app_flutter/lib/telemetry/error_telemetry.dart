import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Error telemetry: classifies, deduplicates and forwards errors.
///
/// Almost every error is reported. The only errors skipped are Lua syntax /
/// authoring errors in rule scripts that are not part of getter's built-in
/// scripts, plus purely informational getter diagnostics. Lua runtime, builtin,
/// host, bridge and protocol failures are always reported, even when getter
/// wraps them in package.eval_error or "Lua runtime error".

/// Failures of getter itself, its builtins, or the host/platform. Always sent.
final List<RegExp> _alwaysReportPatterns = <RegExp>[
  RegExp(r'builtin[/\\]'),
  RegExp(r'provider refresh failed'),
  RegExp(r'failed to call native verifier'),
  RegExp(r'\bio:'),
  RegExp(r'\btls\b'),
  RegExp(r'\bjni\b'),
  RegExp(r'\bffi\b'),
  RegExp(r'\bpanic'),
  RegExp(r'native (?:verifier|callback|bridge|library)'),
  RegExp(r'host callback'),
  RegExp(r'bridge\.[a-z_]+'),
  RegExp(r'protocol error'),
];

/// LuaJIT / Lua parser messages produced when a script cannot be compiled.
final List<RegExp> _luaSyntaxPatterns = <RegExp>[
  RegExp(r'\bsyntax error\b'),
  RegExp(r'\bunexpected symbol\b'),
  RegExp(r"'<eof>' expected"),
  RegExp(r"'[\w.]+' expected near"),
  RegExp(r"'[\w.]+' expected \(to close"),
  RegExp(r'<name> or .* expected'),
  RegExp(r'\bfunction arguments expected\b'),
  RegExp(r'\bunfinished string\b'),
  RegExp(r'\bunfinished long string\b'),
  RegExp(r'\bunfinished long comment\b'),
  RegExp(r'\bmalformed number\b'),
  RegExp(r'\binvalid escape sequence\b'),
  RegExp(r'\binvalid long string delimiter\b'),
  RegExp(r'\bambiguous syntax\b'),
  RegExp(r'\bchunk has too many syntax levels\b'),
  RegExp(r"'=' or 'in' expected"),
  RegExp(r'\bno loop to break\b'),
  RegExp(r'\bcannot use .* outside a vararg function\b'),
  RegExp(r'\bconfig\.syntax_error\b'),
];

/// Informational getter diagnostics that are normal states, not errors.
const Set<String> _informationalCodes = <String>{'startup.provider_cache_miss'};

/// Returns true when an error with this [text] (and optional getter [code])
/// should be uploaded.
bool shouldReportTelemetryError(String text, {String? code}) {
  if (code != null && _informationalCodes.contains(code)) return false;
  final haystack = code == null ? text : '$code\n$text';
  final lower = haystack.toLowerCase();
  for (final pattern in _alwaysReportPatterns) {
    if (pattern.hasMatch(lower)) return true;
  }
  for (final pattern in _luaSyntaxPatterns) {
    if (pattern.hasMatch(lower)) return false;
  }
  return true;
}

/// Drops repeats of the same error inside [window] so a batch refresh that
/// fails the same way for many packages reports it once.
class TelemetryRateLimiter {
  TelemetryRateLimiter({
    this.window = const Duration(minutes: 5),
    this.maxKeys = 256,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration window;
  final int maxKeys;
  final DateTime Function() _clock;
  final Map<String, DateTime> _lastSent = <String, DateTime>{};

  bool allow(String key) {
    final now = _clock();
    final last = _lastSent[key];
    if (last != null && now.difference(last) < window) return false;
    _lastSent.remove(key);
    _lastSent[key] = now;
    while (_lastSent.length > maxKeys) {
      _lastSent.remove(_lastSent.keys.first);
    }
    return true;
  }
}

/// Destination for accepted error reports.
abstract interface class TelemetrySink {
  Future<void> recordError({
    required String message,
    String? stackTrace,
    required bool fatal,
    required Map<String, String> keys,
  });
}

/// Sink that discards everything (desktop, web, tests).
class NoopTelemetrySink implements TelemetrySink {
  const NoopTelemetrySink();

  @override
  Future<void> recordError({
    required String message,
    String? stackTrace,
    required bool fatal,
    required Map<String, String> keys,
  }) async {}
}

/// Android sink backed by the native telemetry channel. The native side is a
/// no-op in FOSS (-Pfree) builds.
class MethodChannelTelemetrySink implements TelemetrySink {
  const MethodChannelTelemetrySink([
    this._channel = const MethodChannel('net.xzos.upgradeall/telemetry'),
  ]);

  final MethodChannel _channel;

  @override
  Future<void> recordError({
    required String message,
    String? stackTrace,
    required bool fatal,
    required Map<String, String> keys,
  }) async {
    try {
      await _channel.invokeMethod<void>('recordError', <String, Object?>{
        'message': message,
        'stackTrace': stackTrace,
        'fatal': fatal,
        'keys': keys,
      });
    } on MissingPluginException {
      // Older host without the channel.
    } on PlatformException {
      // Telemetry must never surface errors to the app.
    }
  }
}

TelemetrySink defaultTelemetrySink() {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return const MethodChannelTelemetrySink();
  }
  return const NoopTelemetrySink();
}

/// Filters, deduplicates and forwards errors to a [TelemetrySink].
class ErrorTelemetry {
  ErrorTelemetry({TelemetrySink? sink, TelemetryRateLimiter? limiter})
    : _sink = sink ?? defaultTelemetrySink(),
      limiter = limiter ?? TelemetryRateLimiter();

  static ErrorTelemetry instance = ErrorTelemetry();

  final TelemetrySink _sink;
  final TelemetryRateLimiter limiter;

  /// Reports [error] unless the classifier skips it or it repeats too soon.
  /// Never throws.
  Future<void> record(
    Object error,
    StackTrace? stackTrace, {
    String? code,
    String? detail,
    bool fatal = false,
    String source = 'dart',
    Map<String, String> keys = const <String, String>{},
  }) async {
    try {
      final message = error is String ? error : error.toString();
      final text = detail == null || detail.isEmpty
          ? message
          : '$message\n$detail';
      if (!shouldReportTelemetryError(text, code: code)) return;
      final dedupKey = '${code ?? ''}|${_normalize(text)}';
      if (!limiter.allow(dedupKey)) return;
      final allKeys = <String, String>{
        'source': source,
        'platform': _platformName(),
        'error_code': ?code,
        ...keys,
      };
      await _sink.recordError(
        message: code == null ? message : '$code: $message',
        stackTrace: stackTrace?.toString() ?? detail,
        fatal: fatal,
        keys: allKeys,
      );
    } catch (_) {
      // Never let telemetry break the caller.
    }
  }

  static String _normalize(String text) {
    // Ignore line/column numbers so the same failure from different packages
    // or runs dedups together.
    final collapsed = text.replaceAll(RegExp(r'\d+'), '#').trim();
    return collapsed.length > 400 ? collapsed.substring(0, 400) : collapsed;
  }

  static String _platformName() {
    if (kIsWeb) return 'web';
    return defaultTargetPlatform.name;
  }
}

/// Installs handlers for uncaught Flutter framework and platform errors.
void installTelemetryErrorHandlers() {
  final previousFlutterOnError = FlutterError.onError;
  FlutterError.onError = (FlutterErrorDetails details) {
    unawaited(
      ErrorTelemetry.instance.record(
        details.exception,
        details.stack,
        fatal: false,
        source: 'flutter_error',
        keys: <String, String>{
          if (details.library != null) 'library': details.library!,
          if (details.context != null)
            'context': details.context!.toDescription(),
        },
      ),
    );
    if (previousFlutterOnError != null) {
      previousFlutterOnError(details);
    } else {
      FlutterError.presentError(details);
    }
  };

  final dispatcher = PlatformDispatcher.instance;
  final previousPlatformOnError = dispatcher.onError;
  dispatcher.onError = (Object error, StackTrace stackTrace) {
    unawaited(
      ErrorTelemetry.instance.record(
        error,
        stackTrace,
        fatal: true,
        source: 'platform_dispatcher',
      ),
    );
    return previousPlatformOnError?.call(error, stackTrace) ?? false;
  };
}
