/// Who "Update all" may touch, and who it must skip.
///
/// Owner decision (2026‑12‑10, ADR-0015):
/// * pinned packages are skipped;
/// * updates that need new permissions are skipped by default — including
///   sources that require the network permission (free_network /
///   allow_free_network). Built-in GitHub and F-Droid sources are not exempt.
///   They form the **needs-permissions group** until the user grants those
///   permissions;
/// * users can still check items of that group manually and press Update, or
///   use Authorize and update to grant the listed permissions and then update.
library;

import '../data/proposed_getter_api.dart';
import '../data/source_permission_grants.dart';
import '../getter_adapter.dart';

enum UpdateBlockReason { pinned, needsPermissions }

class UpdateEligibility {
  const UpdateEligibility({
    required this.packageId,
    required this.updatable,
    required this.reasons,
    this.permissionLabels = const <String>[],
  });

  final String packageId;

  /// Getter says an update is available (regardless of policy).
  final bool updatable;
  final Set<UpdateBlockReason> reasons;
  final List<String> permissionLabels;

  bool get isPinned => reasons.contains(UpdateBlockReason.pinned);
  bool get needsPermissions =>
      reasons.contains(UpdateBlockReason.needsPermissions);

  /// Included by the Update all button.
  bool get includedInUpdateAll => updatable && reasons.isEmpty;

  /// Can be selected manually (Update all group + permission group).
  bool get selectable => updatable && !isPinned;
}

class UpdateEligibilityIndex {
  const UpdateEligibilityIndex(
    this.facts, {
    this.grants,
    this.sources = const <String, SourcePermissionProfile>{},
  });

  final Map<String, PackageFacts> facts;
  final SourcePermissionGrantStore? grants;
  final Map<String, SourcePermissionProfile> sources;

  UpdateEligibility of(AppSummary app) {
    final f = facts[app.id];
    final reasons = <UpdateBlockReason>{};
    final labels = <String>[];
    final updatable = app.updateStatus == 'available';
    if (app.pinVersion != null) reasons.add(UpdateBlockReason.pinned);
    if (f != null) {
      for (final p in f.installPermissions) {
        final granted =
            grants?.isPackageGranted(packageId: app.id, id: p.name) ?? false;
        if (p.isNew && !granted) {
          reasons.add(UpdateBlockReason.needsPermissions);
          labels.add(p.name);
        }
      }
    }
    final source = f?.sourceId == null ? null : sources[f!.sourceId!];
    if (source != null && updatable) {
      for (final id in source.requested) {
        final granted =
            grants?.isSourceGranted(sourceId: source.id, id: id) ?? false;
        if (!granted) {
          reasons.add(UpdateBlockReason.needsPermissions);
          if (!labels.contains(id)) labels.add(id);
        }
      }
    }
    final freeNetwork =
        app.hasFreeNetworkWarning || (f?.requiresFreeNetwork ?? false);
    if (freeNetwork && updatable) {
      final sourceId = f?.sourceId;
      final granted =
          sourceId != null &&
          (grants?.isSourceGranted(
                sourceId: sourceId,
                id: SourcePermissionIds.network,
              ) ??
              false);
      if (!granted) {
        reasons.add(UpdateBlockReason.needsPermissions);
        if (!labels.contains(SourcePermissionIds.network)) {
          labels.add(SourcePermissionIds.network);
        }
      }
    }
    return UpdateEligibility(
      packageId: app.id,
      updatable: updatable,
      reasons: reasons,
      permissionLabels: labels,
    );
  }

  /// Permissions still required before these updates can leave the group.
  List<PendingGrant> pendingGrantsFor(Iterable<AppSummary> apps) {
    final lines = <PendingGrant>[];
    final seen = <String>{};
    for (final app in apps) {
      final eligibility = of(app);
      if (!eligibility.needsPermissions) continue;
      final facts = this.facts[app.id];
      final source = facts?.sourceId == null
          ? null
          : sources[facts!.sourceId!];
      for (final id in eligibility.permissionLabels) {
        final sourceLevel =
            id == SourcePermissionIds.network ||
            (source?.requested.contains(id) ?? false);
        final line = PendingGrant(
          sectionId: source?.id ?? app.id,
          sectionTitle: source?.name ?? app.name,
          permissionId: id,
          packageId: sourceLevel ? null : app.id,
        );
        if (seen.add(line.dedupeKey)) lines.add(line);
      }
    }
    return lines;
  }
}
