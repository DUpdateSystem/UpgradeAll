import 'package:material_ui/material_ui.dart';

import '../data/host_bridge_client.dart';
import '../data/proposed_getter_api.dart';
import '../data/source_permission_grants.dart';
import '../getter_adapter.dart';
import '../legacy_migration_platform.dart';
import '../shared/device_segments.dart';
import '../shared/update_eligibility.dart';
import 'runtime_tasks_store.dart';

/// Dependencies shared by every route (shell destinations and pushed pages).
class AppServices extends InheritedWidget {
  const AppServices({
    super.key,
    required this.getter,
    required this.legacyMigrationPlatform,
    required this.tasks,
    required this.grants,
    this.hostBridge = const MethodChannelHostBridgeClient(),
    this.onSignOut,
    required super.child,
  });

  final GetterAdapter getter;
  final LegacyMigrationPlatform legacyMigrationPlatform;
  final RuntimeTasksStore tasks;
  final SourcePermissionGrantStore grants;

  /// Android host bridge (installers, SAF export, Play/root setup).
  final HostBridgeClient? hostBridge;

  /// Ends the browser session; null when the app is not signed in to one.
  final VoidCallback? onSignOut;

  static AppServices of(BuildContext context) {
    final services = context.dependOnInheritedWidgetOfExactType<AppServices>();
    assert(services != null, 'AppServices not found');
    return services!;
  }

  /// Like [of], or null when there is no [AppServices] above [context]
  /// (for example a page pumped on its own in a test).
  static AppServices? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppServices>();

  @override
  bool updateShouldNotify(AppServices oldWidget) =>
      getter != oldWidget.getter ||
      legacyMigrationPlatform != oldWidget.legacyMigrationPlatform ||
      tasks != oldWidget.tasks ||
      grants != oldWidget.grants ||
      onSignOut != oldWidget.onSignOut;
}

enum ShellDestination { updates, library, tasks, sources }

/// Owns the selected top-level destination and the merged view of every
/// connected getter endpoint (local first, then remote).
class ShellController extends ChangeNotifier {
  ShellController(
    GetterAdapter localGetter, {
    ShellDestination initial = ShellDestination.library,
    this.focusPackageId,
    DeviceRegistry? devices,
  }) : _current = initial,
       devices =
           devices ??
           DeviceRegistry(
             DeviceEndpoint(
               device: const DeviceSummary(
                 id: kLocalDeviceId,
                 displayName: '',
                 endpoint: 'local',
                 local: true,
               ),
               getter: localGetter,
             ),
           ) {
    this.devices.addListener(_onDevicesChanged);
  }

  final DeviceRegistry devices;
  ShellDestination _current;

  /// Package to pre-select in list–detail layouts (deep links, notifications).
  String? focusPackageId;

  Future<GetterSnapshot>? _snapshot;
  GetterSnapshot? _lastGoodSnapshot;
  DateTime? _lastCheckedAt;

  DateTime? get lastCheckedAt => _lastCheckedAt;

  void markCheckedNow() {
    _lastCheckedAt = DateTime.now();
    notifyListeners();
  }
  final Map<String, Future<GetterSnapshot>> _endpointSnapshots =
      <String, Future<GetterSnapshot>>{};
  Future<SegmentContext>? _segmentContext;

  /// The local getter (detail pages, migration, autogen ...).
  GetterAdapter get localGetter => devices.local.getter;

  ShellDestination get current => _current;

  /// Last known good snapshot, or synchronous cached snapshot from a
  /// [CachedSnapshotProvider] (such as WebGetterAdapter) for immediate first
  /// render while the live refresh runs in the background.
  GetterSnapshot? get cachedSnapshot {
    if (_lastGoodSnapshot != null) return _lastGoodSnapshot;
    final local = localGetter;
    if (local is CachedSnapshotProvider) {
      return (local as CachedSnapshotProvider).readCachedSnapshot();
    }
    return null;
  }

  Future<GetterSnapshot> get snapshot => _snapshot ??= _loadMerged();

  Future<SegmentContext> get segmentContext =>
      _segmentContext ??= _loadSegments();

  Future<UpdateEligibilityIndex> get eligibility async =>
      UpdateEligibilityIndex((await segmentContext).facts);

  void _onDevicesChanged() => reloadSnapshot();

  Future<GetterSnapshot> _loadMerged() async {
    final endpoints = devices.endpoints;
    _endpointSnapshots.clear();
    if (endpoints.length == 1) {
      final future = endpoints.first.getter.loadSnapshot();
      _endpointSnapshots[endpoints.first.device.id] = future;
      final snap = await future;
      _lastGoodSnapshot = snap;
      _lastCheckedAt = DateTime.now();
      return snap;
    }
    for (final e in endpoints) {
      _endpointSnapshots[e.device.id] = e.getter.loadSnapshot();
    }
    final snapshots = await Future.wait(<Future<GetterSnapshot>>[
      for (final e in endpoints) _endpointSnapshots[e.device.id]!,
    ]);
    final first = snapshots.first;
    final merged = GetterSnapshot(
      status: first.status,
      updateCount: snapshots.fold<int>(0, (sum, s) => sum + s.updateCount),
      apps: <AppSummary>[for (final s in snapshots) ...s.apps],
      repositories: first.repositories,
      setup: first.setup,
      diagnostics: first.diagnostics,
    );
    _lastGoodSnapshot = merged;
    _lastCheckedAt = DateTime.now();
    return merged;
  }

  Future<SegmentContext> _loadSegments() async {
    final packageDevice = <String, String>{};
    final facts = <String, PackageFacts>{};
    final deviceList = <DeviceSummary>[];
    final unknownStatusDevices = <String>{};
    for (final e in devices.endpoints) {
      deviceList.add(e.device);
      try {
        await snapshot; // make sure the merged snapshot started loading
        final endpointSnapshot =
            await (_endpointSnapshots[e.device.id] ?? e.getter.loadSnapshot());
        for (final app in endpointSnapshot.apps) {
          packageDevice[app.id] = e.device.id;
        }
        if (!endpointSnapshot.updateStatusKnown) {
          unknownStatusDevices.add(e.device.id);
        }
      } catch (_) {
        if (!e.device.local) unknownStatusDevices.add(e.device.id);
      }
      final getter = e.getter;
      if (getter is PackageFactsSource) {
        try {
          facts.addAll(await (getter as PackageFactsSource).loadPackageFacts());
        } catch (_) {}
      }
    }
    return SegmentContext(
      devices: deviceList,
      facts: facts,
      packageDevice: packageDevice,
      unknownStatusDevices: unknownStatusDevices,
    );
  }

  void updateGetter(GetterAdapter getter) {
    // Rebuilds happen with the same adapter in tests; nothing to do.
  }

  void reloadSnapshot() {
    _snapshot = null;
    _segmentContext = null;
    notifyListeners();
  }

  void select(ShellDestination destination) {
    if (_current == destination) return;
    _current = destination;
    notifyListeners();
  }

  @override
  void dispose() {
    devices.removeListener(_onDevicesChanged);
    super.dispose();
  }
}

class ShellScope extends InheritedNotifier<ShellController> {
  const ShellScope({
    super.key,
    required ShellController controller,
    required super.child,
  }) : super(notifier: controller);

  static ShellController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShellScope>();
    assert(scope != null, 'ShellScope not found');
    return scope!.notifier!;
  }

  /// Read without subscribing (for callbacks).
  static ShellController read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ShellScope>();
    assert(scope != null, 'ShellScope not found');
    return scope!.notifier!;
  }

  /// Read without subscribing, or null when there is no shell above [context]
  /// (for example a page pumped on its own in a test).
  static ShellController? maybeRead(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ShellScope>();
    return scope?.notifier;
  }

  /// Leave pushed pages and switch the shell to [destination].
  static void goTo(BuildContext context, ShellDestination destination) {
    Navigator.of(context).popUntil((route) => route.isFirst);
    read(context).select(destination);
  }
}
