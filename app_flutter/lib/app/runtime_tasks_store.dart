import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/host_bridge_client.dart';
import '../getter_adapter.dart';
import '../shared/download_speed_estimator.dart';

/// Shared view of getter runtime tasks, kept fresh through
/// `runtimeNotificationEnvelopes()`. Used by the Tasks page, Package Detail
/// hero, and Updates rows to mirror per-package task state, progress, and
/// client-estimated download throughput.
class RuntimeTasksStore extends ChangeNotifier {
  RuntimeTasksStore(
    this._getter, {
    DownloadSpeedEstimator? speedEstimator,
    this._hostBridge,
  }) : _speedEstimator = speedEstimator ?? DownloadSpeedEstimator();

  /// Android host bridge used to keep the download foreground service in
  /// sync with active tasks (M3). Null disables the sync (tests, desktop).
  HostBridgeClient? _hostBridge;
  String? _lastForegroundSync;
  Future<void> _foregroundSyncChain = Future<void>.value();

  set hostBridge(HostBridgeClient? hostBridge) {
    _hostBridge = hostBridge;
    _lastForegroundSync = null;
  }

  GetterAdapter _getter;
  final DownloadSpeedEstimator _speedEstimator;
  StreamSubscription<RuntimeNotificationEnvelope>? _subscription;
  List<RuntimeTaskSnapshot> _tasks = const <RuntimeTaskSnapshot>[];
  bool _loaded = false;
  Object? _error;
  int _generation = 0;

  List<RuntimeTaskSnapshot> get tasks => _tasks;
  bool get loaded => _loaded;
  Object? get error => _error;
  DownloadSpeedEstimator get speedEstimator => _speedEstimator;

  void start() {
    _subscribe();
    refresh();
  }

  void updateGetter(GetterAdapter getter) {
    if (identical(getter, _getter)) return;
    _getter = getter;
    _speedEstimator.clear();
    _subscribe();
    refresh();
  }

  void _subscribe() {
    _subscription?.cancel();
    _subscription = _getter.runtimeNotificationEnvelopes().listen((
      notification,
    ) {
      if (notification.kind == 'task_changed') refresh();
    }, onError: (_) {});
  }

  Future<void> refresh() async {
    final generation = ++_generation;
    try {
      final tasks = await _getter.listRuntimeTasks();
      if (generation != _generation) return;
      _tasks = tasks;
      final activeIds = <String>{};
      for (final task in tasks) {
        activeIds.add(task.taskId);
        _speedEstimator.record(task);
      }
      _speedEstimator.prune(activeIds);
      _error = null;
    } catch (error) {
      if (generation != _generation) return;
      _error = error;
    }
    _loaded = true;
    _syncForegroundService();
    notifyListeners();
  }

  /// Reports active download/install tasks to the Android foreground service.
  ///
  /// Sends an update only when the summarized state changed, and always sends
  /// the first idle state so a stale service from a previous UI session stops.
  void _syncForegroundService() {
    final host = _hostBridge;
    if (host == null) return;
    final active = _tasks.where((t) => !isTaskFinished(t.status)).toList();
    int? percent;
    if (active.isNotEmpty) {
      var current = 0;
      var total = 0;
      var known = true;
      for (final task in active) {
        final progress = task.progress;
        final size = progress?.total;
        if (progress == null || size == null || size <= 0) {
          known = false;
          break;
        }
        current += progress.current.clamp(0, size);
        total += size;
      }
      if (known && total > 0) percent = (current * 100) ~/ total;
    }
    final labels = <String>[
      for (final task in active) task.packageId.split('/').last,
    ];
    final signature = '${active.length}|$percent|${labels.join(',')}';
    if (signature == _lastForegroundSync) return;
    _lastForegroundSync = signature;
    final count = active.length;
    _foregroundSyncChain = _foregroundSyncChain.then((_) async {
      try {
        await host.syncForegroundDownloadService(
          activeCount: count,
          percent: percent,
          labels: labels,
        );
      } catch (_) {
        // Non-Android hosts and tests simply have no foreground service.
      }
    });
  }

  /// Completes when pending foreground-service sync calls have finished.
  @visibleForTesting
  Future<void> get foregroundSyncDone => _foregroundSyncChain;

  /// Latest task for [packageId] (by `updatedAt`), if any.
  RuntimeTaskSnapshot? taskForPackage(String packageId) {
    RuntimeTaskSnapshot? best;
    for (final task in _tasks) {
      if (task.packageId != packageId) continue;
      if (best == null || task.updatedAt >= best.updatedAt) best = task;
    }
    return best;
  }

  /// Latest estimated download speed sample for [taskId].
  DownloadSpeedSample? speedForTask(String taskId) =>
      _speedEstimator.estimateFor(taskId);

  /// Latest estimated download speed sample for the latest task of [packageId].
  DownloadSpeedSample? speedForPackage(String packageId) {
    final task = taskForPackage(packageId);
    if (task == null) return null;
    return _speedEstimator.estimateFor(task.taskId);
  }

  int get activeCount => _tasks.where((t) => !isTaskFinished(t.status)).length;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

const Set<String> kFinishedTaskStatuses = <String>{
  'completed',
  'succeeded',
  'failed',
  'cancelled',
  'canceled',
  'removed',
};

bool isTaskFinished(String status) => kFinishedTaskStatuses.contains(status);
