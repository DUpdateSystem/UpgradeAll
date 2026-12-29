import 'package:flutter/foundation.dart';

import '../data/data_host_client.dart';
import '../data/getter_rpc.dart';
import '../data/proposed_getter_api.dart';
import '../getter_adapter.dart';
import 'package_platform.dart';

const String kLocalDeviceId = 'local';

/// One connected getter endpoint and the packages it reports.
class DeviceEndpoint {
  DeviceEndpoint({required this.device, required this.getter});

  final DeviceSummary device;
  final GetterAdapter getter;
}

/// A local editor key is not a remote identity or a connected endpoint.
typedef PendingDevice = ({String key, String name, String address});

class DeviceRegistry extends ChangeNotifier {
  DeviceRegistry(this.local, {List<DeviceEndpoint>? remotes})
    : endpoints = List.unmodifiable([local, ...?remotes]);

  final DeviceEndpoint local;
  final List<DeviceEndpoint> endpoints;
  List<PendingDevice> _pending = const [];
  List<PendingDevice> get pending => _pending;
  bool _busy = false;
  bool get busy => _busy;
  bool _loadFailed = false;
  bool get loadFailed => _loadFailed;
  bool _disposed = false;

  Future<void> loadPersisted(DataHostClient host) async {
    if (local.getter is! LocalGetterRpcClient || _disposed || busy) return;
    await _request('peer_list', const {}, legacyHost: host);
  }

  Future<void> save(
    String name,
    String address, {
    required bool force,
    List<String>? permissions,
    String? key,
  }) => _request('peer_save', {
    'name': name,
    'address': address,
    'force': force,
    'permissions': ?permissions,
    'key': ?key,
  });

  Future<void> remove(String key) => _request('peer_remove', {'key': key});

  Future<void> _request(
    String action,
    Map<String, Object?> params, {
    DataHostClient? legacyHost,
  }) async {
    if (_disposed || busy) throw StateError('Device registry unavailable');
    final Object client = local.getter;
    if (client is! LocalGetterRpcClient) {
      throw UnsupportedError('Local device settings unavailable');
    }
    _busy = true;
    notifyListeners();
    try {
      final result = await client.localSettings(action, params);
      if (_disposed) return;
      _apply(result);
      _loadFailed = false;
      if (legacyHost == null || result['legacy_imported'] != false) return;
      final records = await legacyHost.remoteDevices();
      if (_disposed || records == null) return;
      final imported = await client.localSettings('peer_list', {
        'legacy': [
          for (final r in records) {'name': r.name, 'endpoint': r.endpoint},
        ],
      });
      if (!_disposed) _apply(imported);
    } catch (_) {
      if (legacyHost == null) rethrow;
      _loadFailed = true;
    } finally {
      _busy = false;
      if (!_disposed) notifyListeners();
    }
  }

  void _apply(Map<String, Object?> result) {
    _pending = List.unmodifiable([
      for (final peer in result['peers'] as List)
        (
          key: peer['key'] as String,
          name: peer['name'] as String,
          address: (peer['seeds'] as List).singleOrNull as String? ?? '',
        ),
    ]);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class SegmentContext {
  const SegmentContext({
    this.devices = const <DeviceSummary>[],
    this.facts = const <String, PackageFacts>{},
    this.packageDevice = const <String, String>{},
  });

  final List<DeviceSummary> devices;
  final Map<String, PackageFacts> facts;

  /// package id → device id (which endpoint reported the package).
  final Map<String, String> packageDevice;

  /// True when there is at least one remote endpoint.
  bool get hasRemoteHosts => devices.any((d) => !d.local);

  String deviceIdOf(AppSummary app) =>
      packageDevice[app.id] ??
      devices.firstWhere((d) => d.local, orElse: () => devices.first).id;

  String platformOf(AppSummary app) =>
      platformTagOf(app.id, explicit: facts[app.id]?.platform);

  DeviceSummary device(String id) => devices.firstWhere(
    (d) => d.id == id,
    orElse: () =>
        DeviceSummary(id: id, displayName: id, endpoint: id, local: false),
  );
}

/// One device segment of a list.
class DeviceSegment {
  const DeviceSegment({required this.device, required this.items});

  final DeviceSummary device;
  final List<AppSummary> items;
}

/// Groups [items] by device/endpoint: local first, then remote endpoints in
/// registry order. Empty segments are dropped. With no remote endpoint the
/// result is a single unlabelled segment.
List<DeviceSegment> groupByDevice(
  List<AppSummary> items,
  SegmentContext context,
) {
  if (!context.hasRemoteHosts) {
    if (items.isEmpty) return const <DeviceSegment>[];
    final local = context.devices.isEmpty
        ? const DeviceSummary(
            id: kLocalDeviceId,
            displayName: '',
            endpoint: 'local',
            local: true,
          )
        : context.devices.firstWhere(
            (d) => d.local,
            orElse: () => context.devices.first,
          );
    return <DeviceSegment>[DeviceSegment(device: local, items: items)];
  }
  final buckets = <String, List<AppSummary>>{};
  for (final app in items) {
    buckets.putIfAbsent(context.deviceIdOf(app), () => <AppSummary>[]).add(app);
  }
  final ordered = <DeviceSummary>[
    ...context.devices.where((d) => d.local),
    ...context.devices.where((d) => !d.local),
  ];
  final result = <DeviceSegment>[];
  final seen = <String>{};
  for (final d in ordered) {
    if (!seen.add(d.id)) continue;
    final bucket = buckets[d.id];
    if (bucket == null || bucket.isEmpty) continue;
    result.add(DeviceSegment(device: d, items: bucket));
  }
  for (final entry in buckets.entries) {
    if (seen.contains(entry.key)) continue;
    result.add(
      DeviceSegment(device: context.device(entry.key), items: entry.value),
    );
  }
  return result;
}
