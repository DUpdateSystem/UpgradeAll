import 'dart:io';

import '../data/getter_rpc.dart';
import '../getter_adapter.dart';
import 'windows_self.dart';

String windowsSelfTrackingMetadata() => '''
{
  "type": "generic",
  "display_name": "UpgradeAll",
  "generic": { "id": "upgradeall" },
  "platforms": ["windows"],
  "lua": { "9999.lua": { "permission": ["allow_free_network"] } }
}
''';

/// Package script tracking GitHub Releases of DUpdateSystem/UpgradeAll for
/// the Windows installer of [arch].
String windowsSelfTrackingScript(String arch) =>
    '''
#!/bin/upa-lua v1
-- UpgradeAll itself (Windows per-user installer). Managed by UpgradeAll; edits are replaced.
local github_releases = require("luaclass.github_releases")

return github_releases.package {
  name = "UpgradeAll",
  owner = "DUpdateSystem",
  repo = "UpgradeAll",
  asset = { include = "^UpgradeAll-windows-$arch[.]exe\$" },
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

/// Writes the built-in self package into getter's `local` repository, makes
/// sure that repository is registered, and tracks the package in `world`.
Future<void> ensureWindowsSelfTrackingPackage({
  required String getterDirectory,
  required GetterRpcClient rpc,
  required String arch,
}) async {
  final packageDir = '$getterDirectory/repo/local/generic/upgradeall';
  await _writeIfChanged(
    '$packageDir/metadata.jsonc',
    windowsSelfTrackingMetadata(),
  );
  await _writeIfChanged(
    '$packageDir/9999.lua',
    windowsSelfTrackingScript(arch),
  );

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
    (entry) => entry is Map && entry['package_id'] == windowsSelfPackageId,
  );
  if (!tracked) {
    await rpc.jsonRpcMap('world.add', <String, Object?>{
      'atom': windowsSelfPackageId,
    });
  }
}

AppSummary _withInstalledVersion(
  AppSummary app,
  String version,
  String? status,
) {
  return AppSummary(
    id: app.id,
    name: app.name,
    installedVersion: version,
    latestVersion: app.latestVersion,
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

/// Shows the running build as the installed version of the self package.
///
/// getter has no installed-version source for generic packages, so the
/// startup snapshot reports `not_installed`. Here the build version stands in
/// and getter's own update check compares it with the latest release.
Future<GetterSnapshot> applyWindowsSelfTrackingToSnapshot(
  GetterSnapshot snapshot, {
  required GetterAdapter getter,
  required String version,
}) async {
  final index = snapshot.apps.indexWhere(
    (app) => app.id == windowsSelfPackageId,
  );
  if (index < 0) return snapshot;
  final app = snapshot.apps[index];
  String? status;
  final String? latest = app.latestVersion;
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
    final selected = result.update.selectedVersion;
    final apps = List<AppSummary>.of(snapshot.apps);
    if (status == null && app.updateStatus == 'not_installed') {
      status = 'no_candidates';
    }
    apps[index] = _withInstalledVersion(app, version, status);
    if (selected != null && selected != latest) {
      final updated = apps[index];
      apps[index] = AppSummary(
        id: updated.id,
        name: updated.name,
        installedVersion: updated.installedVersion,
        latestVersion: selected,
        hasFreeNetworkWarning: updated.hasFreeNetworkWarning,
        updateStatus: updated.updateStatus,
        repositoryId: updated.repositoryId,
        pinVersion: updated.pinVersion,
        diagnostics: updated.diagnostics,
        platforms: updated.platforms,
        installedTargetKind: updated.installedTargetKind,
        installedTargetId: updated.installedTargetId,
      );
    }
    final updateCount =
        snapshot.updateCount +
        (status == 'available' && app.updateStatus != 'available' ? 1 : 0);
    return GetterSnapshot(
      status: snapshot.status,
      updateCount: updateCount,
      apps: apps,
      repositories: snapshot.repositories,
      setup: snapshot.setup,
      diagnostics: snapshot.diagnostics,
      updateStatusKnown: snapshot.updateStatusKnown,
    );
  } catch (_) {
    status = null;
  }
  if (status == null && app.updateStatus == 'not_installed') {
    status = 'no_candidates';
  }
  final apps = List<AppSummary>.of(snapshot.apps);
  apps[index] = _withInstalledVersion(app, version, status);
  return GetterSnapshot(
    status: snapshot.status,
    updateCount: snapshot.updateCount,
    apps: apps,
    repositories: snapshot.repositories,
    setup: snapshot.setup,
    diagnostics: snapshot.diagnostics,
    updateStatusKnown: snapshot.updateStatusKnown,
  );
}
