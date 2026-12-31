import 'dart:io';

import '../data/getter_rpc.dart';
import '../getter_adapter.dart';

/// getter package id of the built-in UpgradeAll self-tracking entry.
const String selfTrackingPackageId = 'generic/upgradeall';

/// Metadata of the unified cross-platform UpgradeAll rule
/// (UpgradeAll-rules `packages/generic/github/DUpdateSystem/UpgradeAll`).
/// One rule covers Android, Linux, macOS and Windows; getter's
/// `luaclass.github_releases` picks the asset for the current platform and
/// architecture.
String selfTrackingMetadata() => '''
{
  "type": "generic",
  "display_name": "UpgradeAll",
  "generic": { "id": "upgradeall" },
  "android": { "package_name": "net.xzos.upgradeall" },
  "platforms": ["android", "linux", "macos", "windows"],
  "lua": { "9999.lua": { "permission": ["allow_free_network"] } }
}
''';

/// The unified cross-platform UpgradeAll rule (`9999.lua`).
String selfTrackingScript() => r'''
#!/bin/upa-lua v1
-- UpgradeAll itself. Managed by UpgradeAll; edits are replaced.
-- Cross-platform UpgradeAll.
local github_releases = require("luaclass.github_releases")

return github_releases.package {
  name = "UpgradeAll",
  owner = "DUpdateSystem",
  repo = "UpgradeAll",
  android_package = "net.xzos.upgradeall",
  assets = {
    android = {
      ["arm64-v8a"] = "^UpgradeAll_[0-9][0-9A-Za-z_.+-]*-arm64-v8a[.]apk$",
      ["armeabi-v7a"] = "^UpgradeAll_[0-9][0-9A-Za-z_.+-]*-armeabi-v7a[.]apk$",
      x86_64 = "^UpgradeAll_[0-9][0-9A-Za-z_.+-]*-x86_64[.]apk$",
      universal = "^UpgradeAll_(.+-universal|[0-9]+([.][0-9]+)*(-(alpha|beta|rc)[0-9A-Za-z.]*)?)[.]apk$",
    },
    linux = {
      x86_64 = "^UpgradeAll-x86_64[.]AppImage$",
      aarch64 = "^UpgradeAll-aarch64[.]AppImage$",
    },
    macos = {
      aarch64 = "^UpgradeAll-macos-arm64[.]dmg$",
      x86_64 = "^UpgradeAll-macos-x86_64[.]dmg$",
    },
    windows = {
      x86_64 = "^UpgradeAll-windows-x86_64[.]exe$",
      aarch64 = "^UpgradeAll-windows-arm64[.]exe$",
    },
  },
  asset = {
    exclude = "-debug[.]apk$",
  },
}
''';

Future<void> _writeIfChanged(String path, String contents) async {
  final file = File(path);
  if (await file.exists() && await file.readAsString() == contents) return;
  await file.parent.create(recursive: true);
  final temp = File('$path.$pid.tmp');
  await temp.writeAsString(contents, flush: true);
  await temp.rename(path);
}

/// Writes the built-in unified self package into getter's `local`
/// repository, makes sure that repository is registered, and tracks the
/// package in `world`.
Future<void> ensureSelfTrackingPackage({
  required String getterDirectory,
  required GetterRpcClient rpc,
}) async {
  final packageDir = '$getterDirectory/repo/local/generic/upgradeall';
  await _writeIfChanged('$packageDir/metadata.jsonc', selfTrackingMetadata());
  await _writeIfChanged('$packageDir/9999.lua', selfTrackingScript());

  final repos = await rpc.jsonRpcMap('repo.list');
  final registered = (repos['repositories'] as List? ?? const <Object?>[]).any(
    (repo) => repo is Map && repo['id'] == 'local',
  );
  if (!registered) {
    final conf = File('$getterDirectory/etc/portage/repos.conf');
    final text = await conf.exists() ? await conf.readAsString() : '';
    final hasLocal = RegExp(
      r'^\s*\[local\]\s*$',
      multiLine: true,
    ).hasMatch(text);
    if (!hasLocal) {
      final separator = text.isEmpty || text.endsWith('\n') ? '' : '\n';
      await conf.parent.create(recursive: true);
      await conf.writeAsString(
        '$text$separator\n[local]\nlocation = repo/local\npriority = 100\n',
      );
    }
  }

  final world = await rpc.jsonRpcMap('world.list');
  final tracked = (world['entries'] as List? ?? const <Object?>[]).any(
    (entry) => entry is Map && entry['package_id'] == selfTrackingPackageId,
  );
  if (!tracked) {
    await rpc.jsonRpcMap('world.add', <String, Object?>{
      'atom': selfTrackingPackageId,
    });
  }
}

AppSummary _withVersions(
  AppSummary app,
  String version,
  String? status,
  String? latest,
) {
  return AppSummary(
    id: app.id,
    name: app.name,
    installedVersion: version,
    latestVersion: latest ?? app.latestVersion,
    hasFreeNetworkWarning: app.hasFreeNetworkWarning,
    updateStatus: status ?? app.updateStatus,
    repositoryId: app.repositoryId,
    pinVersion: app.pinVersion,
    diagnostics: app.diagnostics,
    platforms: app.platforms,
    installedTargetKind: app.installedTargetKind,
    installedTargetId: app.installedTargetId,
  );
}

GetterSnapshot _replaceApp(
  GetterSnapshot snapshot,
  int index,
  AppSummary replacement,
  String? status,
  String previousStatus,
) {
  final apps = List<AppSummary>.of(snapshot.apps);
  apps[index] = replacement;
  final updateCount =
      snapshot.updateCount +
      (status == 'available' && previousStatus != 'available' ? 1 : 0);
  return GetterSnapshot(
    status: snapshot.status,
    updateCount: updateCount,
    apps: apps,
    repositories: snapshot.repositories,
    setup: snapshot.setup,
    diagnostics: snapshot.diagnostics,
    updateStatusKnown: snapshot.updateStatusKnown,
  );
}

/// Shows the running build as the installed version of the self package.
///
/// getter has no installed-version source for generic packages, so the
/// startup snapshot reports `not_installed`. Here the version of the running
/// process stands in and getter's own update check compares it with the
/// latest release.
Future<GetterSnapshot> applySelfTrackingToSnapshot(
  GetterSnapshot snapshot, {
  required GetterAdapter getter,
  required String version,
}) async {
  final index = snapshot.apps.indexWhere(
    (app) => app.id == selfTrackingPackageId,
  );
  if (index < 0) return snapshot;
  final app = snapshot.apps[index];
  String? status;
  String? latest;
  try {
    final result = await getter.checkPackageForUpdate(
      app.id,
      repositoryId: app.repositoryId,
      installedVersion: version,
    );
    status = switch (result.update.status) {
      'update_available' => 'available',
      'up_to_date' => 'up_to_date',
      'no_candidates' => 'no_candidates',
      _ => null,
    };
    latest = result.update.selectedVersion;
  } catch (_) {
    status = null;
  }
  if (status == null && app.updateStatus == 'not_installed') {
    status = 'no_candidates';
  }
  return _replaceApp(
    snapshot,
    index,
    _withVersions(app, version, status, latest),
    status,
    app.updateStatus,
  );
}
