import 'dart:io';

import 'package:flutter/painting.dart';

import '../getter_adapter.dart';
import 'android_maintenance.dart';
import 'cache_maintenance.dart';
import 'desktop_storage.dart';

/// Cache maintenance for native desktop builds (Linux, Windows, macOS).
class DesktopCacheMaintenance extends CacheMaintenance {
  DesktopCacheMaintenance({DesktopStoragePaths? paths, this.getter})
    : paths = paths ?? DesktopStoragePaths.resolve();

  final DesktopStoragePaths paths;
  final GetterAdapter? getter;

  @override
  Future<int> cacheSizeBytes() async {
    var total = await getterCacheSizeBytes(paths.getterDir);
    for (final dir in paths.cacheDirs) {
      total += await pathSizeBytes(dir);
    }
    total += PaintingBinding.instance.imageCache.currentSizeBytes;
    return total;
  }

  @override
  Future<int> clearCache() async {
    final protectedIds = await protectedDownloadTaskIds(getter);
    await clearGetterApiCache(paths.getterDir);
    await clearGetterDownloads(
      paths.getterDir,
      protectedTaskIds: protectedIds,
    );
    for (final dir in paths.cacheDirs) {
      await _clearDirectoryContents(dir);
    }
    clearFlutterImageCache();
    return cacheSizeBytes();
  }
}

Future<void> _clearDirectoryContents(String path) async {
  final dir = Directory(path);
  if (!await dir.exists()) return;
  try {
    await for (final entry in dir.list(followLinks: false)) {
      await deletePathIfExists(entry.path);
    }
  } on FileSystemException {
    // Best effort.
  }
}

/// Cache maintenance for Android, delegated to the host channel.
class AndroidCacheMaintenance extends CacheMaintenance {
  const AndroidCacheMaintenance({
    this.channel = const AndroidMaintenanceChannel(),
    this.getter,
  });

  final AndroidMaintenanceChannel channel;
  final GetterAdapter? getter;

  @override
  Future<int> cacheSizeBytes() async =>
      await channel.cacheSize() +
      PaintingBinding.instance.imageCache.currentSizeBytes;

  @override
  Future<int> clearCache() async {
    final protectedIds = await protectedDownloadTaskIds(getter);
    clearFlutterImageCache();
    final native = await channel.clearCache(protectedIds.toList());
    return native + PaintingBinding.instance.imageCache.currentSizeBytes;
  }
}
