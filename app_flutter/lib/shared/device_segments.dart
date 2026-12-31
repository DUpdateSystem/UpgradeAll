/// Device/host segmentation of package lists.
///
/// Remote device management = a PC's getter exposes its existing JSON-RPC
/// methods over the network, and the app connects to it as just another getter
/// endpoint. A device in the UI is `{display name, getter RPC endpoint}`
/// (local in-process/native, or remote URL). Lists are one list with one
/// segment per connected getter endpoint; the local device comes first and
/// each segment starts with a dashed divider whose centered label is the
/// device name ("┄┄ Pixel 8 ┄┄", "┄┄ xz-desktop ┄┄").
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/data_host_client.dart';
import '../data/remote_getter_rpc.dart';

import '../data/proposed_getter_api.dart';
import '../getter_adapter.dart';
import 'package_platform.dart';
import '../data/system_packages_rpc.dart';

const String kLocalDeviceId = 'local';

/// One connected getter endpoint and the packages it reports.
class DeviceEndpoint {
  DeviceEndpoint({
    required this.device,
    required this.getter,
    this.removable = false,
  });

  final DeviceSummary device;
  final GetterAdapter getter;
  final bool removable;
}

/// App-side list of connected getter endpoints (local + remote getter
/// JSON-RPC endpoints). Remote entries dial their endpoint through
/// [RemoteGetterAdapter] unless a factory overrides it (tests, demo).
class DeviceRegistry extends ChangeNotifier {
  DeviceRegistry(
    DeviceEndpoint local, {
    List<DeviceEndpoint>? remotes,
    this.remoteAdapterFactory,
    this.persistence,
  }) : _local = local,
       _remotes = <DeviceEndpoint>[...?remotes];

  final DeviceEndpoint _local;
  final List<DeviceEndpoint> _remotes;
  int _counter = 0;

  /// Builds the adapter for a remote endpoint.
  final GetterAdapter Function(String id, String displayName, String endpoint)?
  remoteAdapterFactory;

  /// Loads/saves the remote list (Android host preferences).
  DevicePersistence? persistence;

  bool _loaded = false;

  List<DeviceEndpoint> get endpoints => <DeviceEndpoint>[_local, ..._remotes];

  DeviceEndpoint get local => _local;

  static String tokenRefFor(String id) =>
      'remote.device_${id.replaceAll(RegExp('[^a-z0-9_]'), '_')}.token';

  GetterAdapter _adapterFor(String id, String name, String endpoint) {
    final factory = remoteAdapterFactory;
    if (factory != null) return factory(id, name, endpoint);
    final parsed = parseRemoteEndpoint(endpoint);
    if (parsed == null) return _local.getter;
    return RemoteGetterAdapter(
      RemoteGetterRpcClient(parsed),
      displayName: name,
    );
  }

  DeviceEndpoint addRemote(String displayName, String rpcUrl, {String? id}) {
    final deviceId = id ?? 'remote_${++_counter}';
    final endpoint = DeviceEndpoint(
      device: DeviceSummary(
        id: deviceId,
        displayName: displayName,
        endpoint: rpcUrl,
        local: false,
      ),
      getter:
          id == null &&
              remoteAdapterFactory == null &&
              parseRemoteEndpoint(rpcUrl) == null
          ? _local.getter
          : _adapterFor(deviceId, displayName, rpcUrl),
      removable: true,
    );
    _remotes.add(endpoint);
    notifyListeners();
    _persist();
    return endpoint;
  }

  /// Renames or re-points a remote endpoint.
  void updateRemote(String deviceId, String displayName, String rpcUrl) {
    final index = _remotes.indexWhere(
      (e) => e.device.id == deviceId && e.removable,
    );
    if (index < 0) return;
    _remotes[index] = DeviceEndpoint(
      device: DeviceSummary(
        id: deviceId,
        displayName: displayName,
        endpoint: rpcUrl,
        local: false,
      ),
      getter: _adapterFor(deviceId, displayName, rpcUrl),
      removable: true,
    );
    notifyListeners();
    _persist();
  }

  void remove(String deviceId) {
    _remotes.removeWhere((e) => e.device.id == deviceId && e.removable);
    notifyListeners();
    _persist();
  }

  /// Restores persisted remote devices once.
  Future<void> loadPersisted() async {
    final store = persistence;
    if (store == null || _loaded) return;
    _loaded = true;
    final records = await store.load();
    if (records == null) return;
    for (final r in records) {
      if (r.id.isEmpty || _remotes.any((e) => e.device.id == r.id)) continue;
      final n = int.tryParse(r.id.replaceFirst('remote_', ''));
      if (n != null && n > _counter) _counter = n;
      _remotes.add(
        DeviceEndpoint(
          device: DeviceSummary(
            id: r.id,
            displayName: r.name,
            endpoint: r.endpoint,
            local: false,
          ),
          getter: _adapterFor(r.id, r.name, r.endpoint),
          removable: true,
        ),
      );
    }
    notifyListeners();
  }

  void _persist() {
    final store = persistence;
    if (store == null) return;
    unawaited(
      store.save(<RemoteDeviceRecord>[
        for (final e in _remotes)
          if (e.removable)
            RemoteDeviceRecord(
              id: e.device.id,
              name: e.device.displayName,
              endpoint: e.device.endpoint,
            ),
      ]),
    );
  }

  void updateLocalGetter(GetterAdapter getter) {}
}

/// Persistence contract for remote devices.
abstract interface class DevicePersistence {
  Future<List<RemoteDeviceRecord>?> load();
  Future<void> save(List<RemoteDeviceRecord> devices);
}

class SegmentContext {
  const SegmentContext({
    this.devices = const <DeviceSummary>[],
    this.facts = const <String, PackageFacts>{},
    this.packageDevice = const <String, String>{},
    this.unknownStatusDevices = const <String>{},
  });

  final List<DeviceSummary> devices;
  final Map<String, PackageFacts> facts;

  /// package id → device id (which endpoint reported the package).
  final Map<String, String> packageDevice;

  /// Devices whose snapshot did not evaluate installation or update state,
  /// or that could not be reached. Their packages are shown as unknown.
  final Set<String> unknownStatusDevices;

  /// True when there is at least one remote endpoint.
  bool get hasRemoteHosts => devices.any((d) => !d.local);

  String deviceIdOf(AppSummary app) =>
      packageDevice[app.id] ??
      devices.firstWhere((d) => d.local, orElse: () => devices.first).id;

  List<String> platformsOf(AppSummary app) {
    if (app.platforms.isNotEmpty) return app.platforms;
    final explicit = facts[app.id]?.platform;
    if (explicit != null && explicit.isNotEmpty) {
      return [platformTagOf(app.id, explicit: explicit)];
    }
    final parts = app.id.toLowerCase().split('/');
    final direct = parts.length >= 2
        ? SystemPackageManager.tryParse(parts.first)
        : null;
    final nested =
        parts.length >= 3 &&
            (parts.first == 'linux' || parts.first == 'freebsd')
        ? SystemPackageManager.tryParse(parts[1])
        : null;
    final manager = direct ?? nested;
    if (manager != null) return manager.platforms;
    return [platformTagOf(app.id)];
  }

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
