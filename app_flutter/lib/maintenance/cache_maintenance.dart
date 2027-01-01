import 'package:flutter/painting.dart';

import '../getter_adapter.dart';

/// Measures and clears UpgradeAll's caches.
abstract class CacheMaintenance {
  const CacheMaintenance();

  /// Current cache size in bytes.
  Future<int> cacheSizeBytes();

  /// Clears caches and returns the cache size afterwards.
  Future<int> clearCache();
}

/// Clears Flutter's in-memory image and icon cache.
void clearFlutterImageCache() {
  final cache = PaintingBinding.instance.imageCache;
  cache
    ..clear()
    ..clearLiveImages();
}

/// Task ids whose downloaded files must be kept.
///
/// Keeps downloads of active tasks (queued, running, paused) and of tasks
/// that are waiting for the user or for installation.
Future<Set<String>> protectedDownloadTaskIds(GetterAdapter? getter) async {
  if (getter == null) return <String>{};
  try {
    final tasks = await getter.listRuntimeTasks();
    return <String>{
      for (final task in tasks)
        if (const <String>{'queued', 'running', 'paused'}.contains(task.status) ||
            const <String>{
              'waiting_user',
              'install',
            }.contains(task.phase.category))
          task.taskId,
    };
  } catch (_) {
    return <String>{};
  }
}

