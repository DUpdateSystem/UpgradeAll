import 'dart:convert';

import '../data/getter_rpc.dart';
import '../data/remote_getter_rpc.dart';
import '../getter_adapter.dart';
import 'web_storage.dart';

/// Builds the default same-origin `/rpc` endpoint from `Uri.base`, never
/// hardcoding `http://` or `https://`.
RemoteEndpoint defaultSameOriginRpcEndpoint([Uri? baseUri]) {
  final base = baseUri ?? Uri.base;
  final rpcUri = base.resolve('rpc');
  final port = rpcUri.hasPort
      ? rpcUri.port
      : (rpcUri.scheme == 'https' ? 443 : 80);
  return RemoteEndpoint(
    host: rpcUri.host.isEmpty ? 'localhost' : rpcUri.host,
    port: port,
    httpUri: rpcUri,
  );
}

/// Web UI [GetterAdapter] backed by a same-origin getter HTTP JSON-RPC server.
///
/// - Deduplicates concurrent `loadSnapshot()` calls to avoid redundant RPC traffic.
/// - Caches the last-loaded (non-secret) package list in [WebSessionStorage]
///   so repeat loads can render immediately and refresh in the background.
/// - Clears the cached package list on sign-out.
class WebGetterAdapter extends FakeGetterAdapter implements GetterRpcClient {
  WebGetterAdapter({
    required this.client,
    required this.storage,
    required this.displayName,
    this.onUnauthorized,
  });

  final GetterRpcClient client;
  final WebSessionStorage storage;
  final String displayName;
  final void Function()? onUnauthorized;

  Future<GetterSnapshot>? _inFlightSnapshot;

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({bool active = false, String? packageId}) async =>
      const <RuntimeTaskSnapshot>[];

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() =>
      const Stream<RuntimeNotificationEnvelope>.empty();

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) => client.jsonRpc(method, params);

  /// Reads the last cached non-secret package list, or null if none is stored.
  GetterSnapshot? readCachedSnapshot() {
    final raw = storage.readCachedSnapshotJson();
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final rawApps = decoded['apps'];
      if (rawApps is! List) return null;
      final apps = <AppSummary>[];
      for (final item in rawApps) {
        if (item is! Map) continue;
        final id = item['id'];
        final name = item['name'];
        if (id is! String || name is! String) continue;
        apps.add(
          AppSummary(
            id: id,
            name: name,
            installedVersion: null,
            latestVersion: null,
            hasFreeNetworkWarning: false,
            repositoryId: item['repositoryId'] as String?,
            pinVersion: item['pinVersion'] as String?,
          ),
        );
      }
      return GetterSnapshot(
        status: displayName,
        updateCount: 0,
        apps: apps,
        repositories: const <RepositorySummary>[],
      );
    } catch (_) {
      return null;
    }
  }

  void _writeCachedSnapshot(List<AppSummary> apps) {
    final payload = jsonEncode(<String, Object?>{
      'apps': <Map<String, Object?>>[
        for (final app in apps)
          <String, Object?>{
            'id': app.id,
            'name': app.name,
            if (app.repositoryId != null) 'repositoryId': app.repositoryId,
            if (app.pinVersion != null) 'pinVersion': app.pinVersion,
          },
      ],
    });
    storage.writeCachedSnapshotJson(payload);
  }

  void clearCache() {
    storage.clearCachedSnapshot();
  }

  @override
  Future<GetterSnapshot> loadSnapshot() {
    return _inFlightSnapshot ??= _fetchSnapshot().whenComplete(() {
      _inFlightSnapshot = null;
    });
  }

  Future<GetterSnapshot> _fetchSnapshot() async {
    final Map<String, Object?> result;
    try {
      result = await client.jsonRpcMap('world.list');
    } on GetterRpcException catch (error) {
      if (error.code == -32001) {
        onUnauthorized?.call();
      }
      final cached = readCachedSnapshot();
      if (cached != null) return cached;
      return GetterSnapshot(
        status: 'Server unreachable: ${error.message}',
        updateCount: 0,
        apps: const <AppSummary>[],
        repositories: const <RepositorySummary>[],
      );
    }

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
        apps.add(
          AppSummary(
            id: packageId,
            name: packageId.contains('/')
                ? packageId.substring(packageId.indexOf('/') + 1)
                : packageId,
            installedVersion: null,
            latestVersion: null,
            hasFreeNetworkWarning: false,
            repositoryId: repo is String ? repo : null,
            pinVersion: pin is String ? pin : null,
          ),
        );
      }
    }
    _writeCachedSnapshot(apps);
    return GetterSnapshot(
      status: displayName,
      updateCount: 0,
      apps: apps,
      repositories: const <RepositorySummary>[],
    );
  }
}
