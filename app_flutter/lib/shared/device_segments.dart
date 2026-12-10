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

import 'package:flutter/foundation.dart';

import '../data/proposed_getter_api.dart';
import '../getter_adapter.dart';
import 'package_platform.dart';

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

/// App-side list of connected getter endpoints. Mocked "add device (name +
/// RPC URL)": a remote entry reuses the demo adapter instead of dialing.
class DeviceRegistry extends ChangeNotifier {
  DeviceRegistry(DeviceEndpoint local, {List<DeviceEndpoint>? remotes})
    : _local = local,
      _remotes = <DeviceEndpoint>[...?remotes];

  final DeviceEndpoint _local;
  final List<DeviceEndpoint> _remotes;
  int _counter = 0;

  List<DeviceEndpoint> get endpoints => <DeviceEndpoint>[_local, ..._remotes];

  DeviceEndpoint get local => _local;

  DeviceEndpoint addRemote(String displayName, String rpcUrl) {
    final endpoint = DeviceEndpoint(
      device: DeviceSummary(
        id: 'remote-${++_counter}',
        displayName: displayName,
        endpoint: rpcUrl,
        local: false,
      ),
      getter: _local.getter,
      removable: true,
    );
    _remotes.add(endpoint);
    notifyListeners();
    return endpoint;
  }

  void remove(String deviceId) {
    _remotes.removeWhere((e) => e.device.id == deviceId && e.removable);
    notifyListeners();
  }

  void updateLocalGetter(GetterAdapter getter) {}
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
    orElse: () => DeviceSummary(
      id: id,
      displayName: id,
      endpoint: id,
      local: false,
    ),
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
