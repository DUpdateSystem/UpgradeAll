/// Remote getter JSON-RPC client and a [GetterAdapter] view of a remote
/// endpoint, so remote devices appear as their own segment in Updates and
/// Library (UI_MD3_SPEC §5).
library;

import 'dart:async';
import 'dart:convert';

import '../getter_adapter.dart';
import 'getter_rpc.dart';
import 'remote_getter_rpc_stub.dart'
    if (dart.library.io) 'remote_getter_rpc_io.dart'
    if (dart.library.js_interop) 'remote_getter_rpc_web.dart';

export 'remote_getter_rpc_stub.dart'
    if (dart.library.io) 'remote_getter_rpc_io.dart'
    if (dart.library.js_interop) 'remote_getter_rpc_web.dart'
    show RemoteEndpoint;

/// Parses `host:port`, `tcp://host:port`, `http(s)://host[:port][/path]`,
/// or bracketed IPv6. Returns null when invalid.
RemoteEndpoint? parseRemoteEndpoint(String raw) {
  var text = raw.trim();
  if (text.isEmpty) return null;
  var scheme = '';
  final schemeIndex = text.indexOf('://');
  if (schemeIndex > 0) {
    scheme = text.substring(0, schemeIndex).toLowerCase();
    if (scheme != 'tcp' && scheme != 'http' && scheme != 'https') return null;
  } else {
    text = 'tcp://$text';
    scheme = 'tcp';
  }
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) return null;
  final isHttp = scheme == 'http' || scheme == 'https';
  final int port;
  if (uri.hasPort) {
    port = uri.port;
  } else if (scheme == 'http') {
    port = 80;
  } else if (scheme == 'https') {
    port = 443;
  } else {
    return null; // tcp endpoints need an explicit port
  }
  if (port <= 0 || port > 65535) return null;
  return RemoteEndpoint(
    host: uri.host,
    port: port,
    httpUri: isHttp ? uri : null,
  );
}

/// JSON-RPC 2.0 client for a remote getter endpoint.
class RemoteGetterRpcClient implements GetterRpcClient {
  RemoteGetterRpcClient(
    this.endpoint, {
    this.tokenProvider,
    this.timeout = const Duration(seconds: 30),
    this.timeoutProvider,
  });

  final RemoteEndpoint endpoint;

  /// Supplies the optional bearer token (HTTP endpoints only).
  final Future<String?> Function()? tokenProvider;
  final Duration timeout;

  /// Optional dynamic timeout supplier (e.g. user-configured HTTP timeout in Settings).
  final Duration Function()? timeoutProvider;

  Duration get effectiveTimeout => timeoutProvider?.call() ?? timeout;

  int _nextId = 1;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final id = _nextId++;
    final request = jsonEncode(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    });
    final token = tokenProvider == null ? null : await tokenProvider!();
    final Object? raw;
    try {
      final effectiveTimeout = switch (method) {
        'repo.sync' =>
          timeout > const Duration(seconds: 300)
              ? timeout
              : const Duration(seconds: 300),
        'package.check_update' =>
          timeout > const Duration(seconds: 90)
              ? timeout
              : const Duration(seconds: 90),
        _ => timeout,
      };
      raw = await sendRemoteJsonRpc(
        endpoint,
        request,
        bearerToken: token,
        timeout: effectiveTimeout,
      );
    } on GetterRpcException {
      rethrow;
    } on TimeoutException {
      throw GetterRpcException(
        code: -32603,
        message: 'Timed out connecting to ${endpoint.host}:${endpoint.port}.',
      );
    } catch (error) {
      final text = error.toString();
      if (text.contains('SocketException')) {
        throw GetterRpcException(
          code: -32603,
          message: 'Cannot reach ${endpoint.host}:${endpoint.port}.',
        );
      }
      throw GetterRpcException(
        code: -32603,
        message: 'Remote getter request failed: $error',
      );
    }
    final Object? decoded;
    if (raw is String) {
      try {
        decoded = jsonDecode(raw);
      } on FormatException {
        throw const GetterRpcException(
          code: -32700,
          message: 'Remote endpoint did not return a JSON-RPC response.',
        );
      }
    } else {
      decoded = raw;
    }
    if (decoded is! Map) {
      throw const GetterRpcException(
        code: -32603,
        message: 'Remote endpoint returned a non-object response.',
      );
    }
    final envelope = decoded.cast<String, Object?>();
    final error = envelope['error'];
    if (error is Map) {
      final code = error['code'];
      throw GetterRpcException(
        code: code is num ? code.toInt() : -32603,
        message: error['message'] is String
            ? error['message'] as String
            : 'Remote getter JSON-RPC error',
        data: error['data'],
      );
    }
    return envelope['result'];
  }
}

/// Result of a connectivity test against a remote getter.
class RemoteProbeResult {
  const RemoteProbeResult({
    required this.reachable,
    this.trackedCount,
    this.message,
    this.errorCode,
    this.worldListResult,
  });

  final bool reachable;
  final int? trackedCount;
  final String? message;
  final int? errorCode;
  final Map<String, Object?>? worldListResult;
}

/// Calls `world.list` to check that the endpoint is a reachable getter.
Future<RemoteProbeResult> probeRemoteGetter(GetterRpcClient client) async {
  try {
    final result = await client.jsonRpcMap('world.list');
    final entries = result['entries'];
    return RemoteProbeResult(
      reachable: true,
      trackedCount: entries is List ? entries.length : 0,
      worldListResult: result,
    );
  } on GetterRpcException catch (error) {
    return RemoteProbeResult(
      reachable: false,
      message: error.message,
      errorCode: error.code,
    );
  } catch (error) {
    return RemoteProbeResult(reachable: false, message: error.toString());
  }
}

/// Result of querying `device.installed` on a remote getter instance.
class RemoteInstalledInventory {
  const RemoteInstalledInventory({
    required this.available,
    this.versions = const <String, String>{},
  });

  static const RemoteInstalledInventory unavailable = RemoteInstalledInventory(
    available: false,
  );

  final bool available;
  final Map<String, String> versions;

  /// Looks up the real installed version for [packageId], or `null` when
  /// unavailable or not installed. Never fabricates an installed version.
  String? versionFor(String packageId) {
    if (!available) return null;
    final direct = versions[packageId];
    if (direct != null && direct.isNotEmpty) return direct;
    final slash = packageId.indexOf('/');
    if (slash >= 0 && slash + 1 < packageId.length) {
      final tail = versions[packageId.substring(slash + 1)];
      if (tail != null && tail.isNotEmpty) return tail;
    }
    return null;
  }
}

/// Queries `device.installed` on [client]. Returns [RemoteInstalledInventory.unavailable]
/// if the server has no local device inventory, is an older getter (`-32601`),
/// or fails transiently. Re-throws `-32001` (unauthorized) when [rethrowUnauthorized] is true.
Future<RemoteInstalledInventory> fetchRemoteInstalledInventory(
  GetterRpcClient client, {
  bool rethrowUnauthorized = false,
}) async {
  try {
    final result = await client.jsonRpcMap('device.installed');
    if (result['available'] != true) {
      return RemoteInstalledInventory.unavailable;
    }
    final rawVersions = result['installed_versions'];
    final versions = <String, String>{};
    if (rawVersions is Map) {
      for (final entry in rawVersions.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String &&
            key.isNotEmpty &&
            value is String &&
            value.trim().isNotEmpty) {
          versions[key] = value.trim();
        }
      }
    }
    return RemoteInstalledInventory(
      available: true,
      versions: Map<String, String>.unmodifiable(versions),
    );
  } on GetterRpcException catch (error) {
    if (rethrowUnauthorized && error.code == -32001) rethrow;
    return RemoteInstalledInventory.unavailable;
  } catch (_) {
    return RemoteInstalledInventory.unavailable;
  }
}

/// Read-only [GetterAdapter] backed by a remote getter endpoint.
///
/// The snapshot lists the remote `world.list` tracked packages and queries
/// `device.installed` to surface real installed versions whenever the remote
/// getter has local device inventory. Headless or older servers honestly
/// report `installedVersion: null` and `updateStatus: 'unknown'`.
class RemoteGetterAdapter extends FakeGetterAdapter implements GetterRpcClient {
  RemoteGetterAdapter(this.client, {required this.displayName});

  final RemoteGetterRpcClient client;
  final String displayName;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => client.jsonRpc(method, params);

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    final Map<String, Object?> result;
    try {
      result = await client.jsonRpcMap('world.list');
    } on GetterRpcException catch (error) {
      // Keep the merged Updates/Library view usable when a remote is offline.
      return GetterSnapshot(
        status: 'Remote getter $displayName unreachable: ${error.message}',
        updateCount: 0,
        apps: const <AppSummary>[],
        repositories: const <RepositorySummary>[],
        updateStatusKnown: false,
      );
    }
    final inventory = await fetchRemoteInstalledInventory(client);
    final entries = result['entries'];
    final apps = <AppSummary>[];
    final seen = <String>{};
    if (entries is List) {
      for (final entry in entries) {
        if (entry is! Map) continue;
        final packageId = entry['package_id'];
        if (packageId is! String || packageId.isEmpty) continue;
        if (!seen.add(packageId)) continue;
        final repo = entry['resolved_repository'] ?? entry['repository'];
        final pin = entry['pin_version'];
        final installedVersion = inventory.versionFor(packageId);
        apps.add(
          AppSummary(
            id: packageId,
            name: packageId.contains('/')
                ? packageId.substring(packageId.indexOf('/') + 1)
                : packageId,
            installedVersion: installedVersion,
            latestVersion: null,
            hasFreeNetworkWarning: false,
            updateStatus: 'unknown',
            repositoryId: repo is String ? repo : null,
            pinVersion: pin is String ? pin : null,
          ),
        );
      }
    }
    return GetterSnapshot(
      status: 'Remote getter $displayName',
      updateCount: 0,
      apps: apps,
      repositories: const <RepositorySummary>[],
      updateStatusKnown: false,
    );
  }
}
