/// Who "Update all" may touch, and who it must skip.
///
/// Owner decision (2026‑12‑10):
/// * pinned packages are skipped;
/// * updates that need new permissions are skipped by default — including
///   sources that require the network permission (free_network /
///   allow_free_network). They form the **needs-permissions group**;
/// * users can still check items of that group manually and press Update.
library;

import '../data/proposed_getter_api.dart';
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
  const UpdateEligibilityIndex([this.facts = const <String, PackageFacts>{}]);

  final Map<String, PackageFacts> facts;

  UpdateEligibility of(AppSummary app) {
    final f = facts[app.id];
    final reasons = <UpdateBlockReason>{};
    final labels = <String>[];
    if (app.pinVersion != null) reasons.add(UpdateBlockReason.pinned);
    if (f != null) {
      for (final p in f.installPermissions) {
        if (p.isNew) {
          reasons.add(UpdateBlockReason.needsPermissions);
          labels.add(p.name);
        }
      }
    }
    final freeNetwork =
        app.hasFreeNetworkWarning || (f?.requiresFreeNetwork ?? false);
    if (freeNetwork && app.updateStatus == 'available') {
      reasons.add(UpdateBlockReason.needsPermissions);
    }
    return UpdateEligibility(
      packageId: app.id,
      updatable: app.updateStatus == 'available',
      reasons: reasons,
      permissionLabels: labels,
    );
  }
}
