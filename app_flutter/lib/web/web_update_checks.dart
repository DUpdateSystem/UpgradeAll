import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../data/source_permission_grants.dart';
import '../features/sources/permission_grant_sheet.dart';
import '../getter_adapter.dart';

final RegExp _required = RegExp(
  r'getter\.permission_required:([a-zA-Z0-9_.:/-]+(?:,[a-zA-Z0-9_.:/-]+)*)',
);

List<String> webRequiredPermissions(Object error) {
  final match = _required.firstMatch(error.toString());
  if (match == null) return const <String>[];
  return match.group(1)!.split(',').where((id) => id.isNotEmpty).toList();
}

/// Collects the permissions the given apps need for update checks, without
/// including unrelated sources or installation permissions.
Future<List<PendingGrant>> webMissingCheckPermissions(
  SourcePermissionGrantStore grants,
  Map<AppSummary, Object> failures,
) async {
  await grants.refresh();
  final lines = <PendingGrant>[];
  final seen = <String>{};
  for (final failure in failures.entries) {
    final app = failure.key;
    final missing = webRequiredPermissions(failure.value);
    final ids = <String>{...missing.where((id) => !id.startsWith('install:'))};
    final parts = app.id.split('/');
    final provider =
        parts.length > 2 &&
            (parts.first == 'android' ||
                parts.first == 'magisk' ||
                parts.first == 'generic')
        ? parts[1]
        : parts.first;
    SourcePermissionProfile? profile = grants.profileFor(
      provider == 'izzyondroid' ? 'fdroid:izzyondroid' : provider,
    );
    if (profile == null) {
      for (final id in missing) {
        if (id.startsWith('source:')) {
          profile = grants.profileFor(id.substring('source:'.length));
        } else if (id != SourcePermissionIds.network) {
          final matching = grants.profiles
              .where((p) => p.requested.contains(id))
              .toList();
          if (matching.length == 1) profile = matching.single;
        }
        if (profile != null) break;
      }
    }
    if (profile != null) {
      for (final id in profile.requested) {
        if (!id.startsWith('install:')) ids.add(id);
      }
    }
    for (final record in grants.statuses) {
      if (record.subjects.any((s) => s.startsWith('script:${app.id}:')) &&
          !record.id.startsWith('install:')) {
        ids.add(record.id);
      }
    }
    for (final id in ids) {
      if (grants.hasRpc && grants.grantedIds.contains(id)) continue;
      if (!seen.add(id)) continue;
      lines.add(
        PendingGrant(
          sectionId: profile?.id ?? app.repositoryId ?? app.id,
          sectionTitle: profile?.name ?? app.name,
          permissionId: id,
        ),
      );
    }
  }
  return lines;
}

class WebUpdateCheckSummary {
  final Map<String, RuntimeUpdateCheckResult> results =
      <String, RuntimeUpdateCheckResult>{};
  final Map<String, Object> errors = <String, Object>{};
}

/// Runs read-only web update checks and asks once per round for all missing
/// permissions across the selected apps.
Future<WebUpdateCheckSummary> runWebUpdateChecks(
  BuildContext context,
  List<AppSummary> apps, {
  String? pinVersion,
  bool usePinOverride = false,
}) async {
  final services = AppServices.of(context);
  final summary = WebUpdateCheckSummary();
  var pending = List<AppSummary>.of(apps);
  for (var round = 0; round < 4 && pending.isNotEmpty; round++) {
    final failures = <AppSummary, Object>{};
    for (final app in pending) {
      if (!context.mounted) return summary;
      try {
        final result = await services.getter.checkPackageForUpdate(
          app.id,
          installedVersion: app.installedVersion,
          pinVersion: usePinOverride ? pinVersion : app.pinVersion,
        );
        summary.results[app.id] = result;
        summary.errors.remove(app.id);
      } catch (error) {
        summary.errors[app.id] = error;
        if (webRequiredPermissions(error).isNotEmpty) {
          failures[app] = error;
        }
      }
    }
    if (failures.isEmpty || round == 3 || !context.mounted) break;
    try {
      await services.grants.ensureCatalog(services.getter);
      final lines = await webMissingCheckPermissions(services.grants, failures);
      if (!context.mounted || lines.isEmpty) break;
      final confirmed = await confirmPermissionGrants(context, lines);
      if (!confirmed || !context.mounted) break;
      await services.grants.apply(lines);
      pending = failures.keys.toList();
    } catch (error) {
      for (final app in failures.keys) {
        summary.errors[app.id] = error;
      }
      break;
    }
  }
  return summary;
}
