import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../getter_adapter.dart';

/// Shared view of getter runtime tasks, kept fresh through
/// `runtimeNotificationEnvelopes()`. Used by the Tasks page and by the
/// Updates rows to mirror per-package task state (spinner / progress).
class RuntimeTasksStore extends ChangeNotifier {
  RuntimeTasksStore(this._getter);

  GetterAdapter _getter;
  StreamSubscription<RuntimeNotificationEnvelope>? _subscription;
  List<RuntimeTaskSnapshot> _tasks = const <RuntimeTaskSnapshot>[];
  bool _loaded = false;
  Object? _error;
  int _generation = 0;

  List<RuntimeTaskSnapshot> get tasks => _tasks;
  bool get loaded => _loaded;
  Object? get error => _error;

  void start() {
    _subscribe();
    refresh();
  }

  void updateGetter(GetterAdapter getter) {
    if (identical(getter, _getter)) return;
    _getter = getter;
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
      _error = null;
    } catch (error) {
      if (generation != _generation) return;
      _error = error;
    }
    _loaded = true;
    notifyListeners();
  }

  /// Latest task for [packageId] (by `updatedAt`), if any.
  RuntimeTaskSnapshot? taskForPackage(String packageId) {
    RuntimeTaskSnapshot? best;
    for (final task in _tasks) {
      if (task.packageId != packageId) continue;
      if (best == null || task.updatedAt >= best.updatedAt) best = task;
    }
    return best;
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
