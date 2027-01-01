import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import '../data/getter_rpc.dart';
import '../getter_adapter.dart';
import '../shared/uninstall_dialog.dart';
import 'cache_maintenance.dart';
import 'macos_web_maintenance.dart';

export 'cache_maintenance.dart';
export 'cache_tile.dart';

bool get _isMacOsBrowser => defaultTargetPlatform == TargetPlatform.macOS;

MacOsLauncherMaintenance? _launcher(GetterAdapter? getter) {
  if (!_isMacOsBrowser || getter is! GetterRpcClient) return null;
  return MacOsLauncherMaintenance(getter as GetterRpcClient);
}

/// On the web, only the macOS app (Web UI served by its launcher) can
/// uninstall itself.
UninstallBackend? defaultPlatformUninstallBackend(GetterAdapter? getter) {
  final launcher = _launcher(getter);
  return launcher == null ? null : MacOsWebUninstallBackend(launcher);
}

bool get usesLinuxUninstallTile =>
    defaultTargetPlatform != TargetPlatform.windows &&
    defaultTargetPlatform != TargetPlatform.android &&
    defaultTargetPlatform != TargetPlatform.macOS;

CacheMaintenance defaultCacheMaintenance(GetterAdapter? getter) {
  final launcher = _launcher(getter);
  if (launcher != null) {
    return MacOsWebCacheMaintenance(launcher, getter: getter);
  }
  return const _ImageOnlyCacheMaintenance();
}

/// Fallback for web sessions without host file access: only Flutter's
/// in-memory image cache can be measured and cleared.
class _ImageOnlyCacheMaintenance extends CacheMaintenance {
  const _ImageOnlyCacheMaintenance();

  @override
  Future<int> cacheSizeBytes() async =>
      PaintingBinding.instance.imageCache.currentSizeBytes;

  @override
  Future<int> clearCache() async {
    clearFlutterImageCache();
    return cacheSizeBytes();
  }
}
