/// Typed client for getter's `runtime.logs` / `runtime.logs.clear` JSON-RPC
/// methods (getter `crates/getter-operations/src/runtime_logs.rs`).
///
/// `runtime.logs` params: `{ since_id?: u64, level?: string, target?: string,
/// limit?: usize }`. `level` is a *minimum* severity
/// (`trace` < `debug` < `info` < `warn` < `error`); `target` is a
/// case-sensitive substring match on the entry target.
///
/// Without `since_id` the newest matching entries are returned and
/// `next_since_id` is the latest id assigned so far. With `since_id` the oldest
/// matching entries after it are returned (up to `limit`) and `next_since_id`
/// is the last returned id, so repeated polls never skip entries.
library;

import 'getter_rpc.dart';

/// Severity levels accepted by `runtime.logs`, least to most severe.
enum RuntimeLogLevel {
  trace('trace'),
  debug('debug'),
  info('info'),
  warn('warn'),
  error('error');

  const RuntimeLogLevel(this.wireName);

  /// Value used in the `level` RPC parameter and in entry `level` fields.
  final String wireName;

  /// Parses a wire level; unknown values fall back to [RuntimeLogLevel.info],
  /// matching getter's own normalization of unknown recorded levels.
  static RuntimeLogLevel parse(Object? value) {
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      for (final level in RuntimeLogLevel.values) {
        if (level.wireName == normalized) return level;
      }
      if (normalized == 'warning') return RuntimeLogLevel.warn;
    }
    return RuntimeLogLevel.info;
  }
}

/// One structured runtime log entry.
class RuntimeLogEntry {
  const RuntimeLogEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.target,
    required this.message,
    this.fields,
  });

  factory RuntimeLogEntry.fromJson(Map<String, Object?> json) {
    final rawFields = json['fields'];
    return RuntimeLogEntry(
      id: _int(json['id']),
      timestamp: json['timestamp'] is String
          ? json['timestamp']! as String
          : '',
      level: RuntimeLogLevel.parse(json['level']),
      target: json['target'] is String ? json['target']! as String : '',
      message: json['message'] is String ? json['message']! as String : '',
      fields: rawFields is Map ? rawFields.cast<String, Object?>() : null,
    );
  }

  /// Strictly monotonic id, never reused (also not after clear).
  final int id;

  /// RFC 3339 UTC timestamp with millisecond precision.
  final String timestamp;
  final RuntimeLogLevel level;
  final String target;
  final String message;

  /// Optional structured fields (already redacted by getter).
  final Map<String, Object?>? fields;

  bool get hasFields => fields != null && fields!.isNotEmpty;

  /// Single plain-text line, used by "copy logs".
  String toPlainText() {
    final buffer = StringBuffer()
      ..write(timestamp)
      ..write(' ')
      ..write(level.wireName.toUpperCase().padRight(5))
      ..write(' ')
      ..write(target)
      ..write(': ')
      ..write(message);
    if (hasFields) {
      buffer
        ..write(' ')
        ..write(
          fields!.entries
              .map((entry) => '${entry.key}=${entry.value}')
              .join(' '),
        );
    }
    return buffer.toString();
  }
}

/// One `runtime.logs` response page.
class RuntimeLogsPage {
  const RuntimeLogsPage({
    required this.entries,
    required this.nextSinceId,
    required this.droppedCount,
    required this.totalBuffered,
    required this.remaining,
    required this.capacity,
    required this.latestId,
  });

  factory RuntimeLogsPage.fromJson(Map<String, Object?> json) {
    final rawEntries = json['entries'];
    final entries = <RuntimeLogEntry>[];
    if (rawEntries is List) {
      for (final raw in rawEntries) {
        if (raw is Map) {
          entries.add(RuntimeLogEntry.fromJson(raw.cast<String, Object?>()));
        }
      }
    }
    return RuntimeLogsPage(
      entries: entries,
      nextSinceId: _int(json['next_since_id']),
      droppedCount: _int(json['dropped_count']),
      totalBuffered: _int(json['total_buffered']),
      remaining: _int(json['remaining']),
      capacity: _int(json['capacity']),
      latestId: _int(json['latest_id']),
    );
  }

  /// Entries in chronological (ascending id) order.
  final List<RuntimeLogEntry> entries;

  /// Pass as `since_id` on the next poll to continue tailing.
  final int nextSinceId;

  /// Entries after `since_id` that were evicted or cleared before this poll.
  final int droppedCount;

  /// Entries currently held in the buffer (before filtering).
  final int totalBuffered;

  /// Matching entries after this page that a follow-up poll returns.
  final int remaining;

  /// Current buffer capacity.
  final int capacity;

  /// Highest id assigned so far (0 when nothing was ever recorded).
  final int latestId;
}

/// Typed wrapper over [GetterRpcClient] for `runtime.logs*`.
class RuntimeLogsRpcClient {
  const RuntimeLogsRpcClient(this.rpc);

  final GetterRpcClient rpc;

  /// Calls `runtime.logs`. Omitted parameters are not sent.
  Future<RuntimeLogsPage> fetchLogs({
    int? sinceId,
    RuntimeLogLevel? minLevel,
    String? target,
    int? limit,
  }) async {
    final params = <String, Object?>{
      'since_id': ?sinceId,
      if (minLevel != null) 'level': minLevel.wireName,
      if (target != null && target.isNotEmpty) 'target': target,
      'limit': ?limit,
    };
    return RuntimeLogsPage.fromJson(
      await rpc.jsonRpcMap('runtime.logs', params),
    );
  }

  /// Calls `runtime.logs.clear` and returns the number of cleared entries.
  Future<int> clearLogs() async {
    final result = await rpc.jsonRpcMap('runtime.logs.clear');
    return _int(result['cleared']);
  }
}

/// Resolves a [RuntimeLogsRpcClient] when [adapter] implements [GetterRpcClient].
RuntimeLogsRpcClient? runtimeLogsRpcClientFor(Object? adapter) {
  if (adapter is GetterRpcClient) {
    return RuntimeLogsRpcClient(adapter);
  }
  return null;
}

int _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return 0;
}
