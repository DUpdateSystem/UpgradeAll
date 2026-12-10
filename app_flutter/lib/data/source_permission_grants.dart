/// App-layer record of which source permissions the user has granted.
///
/// Getter (master `11e877c`, same tree as `089876e`) declares script
/// permissions such as `allow_free_network` but has no grant or revoke
/// operation. This store is the seam a future getter `permissions.grant` /
/// `permissions.revoke` API should replace. Built-in sources start with
/// nothing granted (ADR-0015).
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'proposed_getter_api.dart';

/// Script permission id getter already validates on package metadata.
abstract final class SourcePermissionIds {
  static const network = 'allow_free_network';
}

/// What a future getter grant API would return for one source.
class SourcePermissionProfile {
  const SourcePermissionProfile({
    required this.id,
    required this.name,
    required this.builtin,
    required this.requested,
  });

  final String id;
  final String name;

  /// Shipped with getter (GitHub, F-Droid). Still not pre-granted.
  final bool builtin;

  /// Permission ids this source asks for. Order is display order.
  final List<String> requested;

  bool get requestsNetwork => requested.contains(SourcePermissionIds.network);

  List<String> pending(SourcePermissionGrantStore store) => <String>[
    for (final id in requested)
      if (!store.isSourceGranted(id: id, sourceId: this.id)) id,
  ];

  static SourcePermissionProfile fromProvider(ProviderSummary provider) {
    return SourcePermissionProfile(
      id: provider.id,
      name: provider.name,
      builtin: provider.kind == 'builtin',
      requested: <String>[
        if (provider.requiresNetwork) SourcePermissionIds.network,
      ],
    );
  }
}

/// One line in the confirmation sheet. [packageId] set means a package
/// install permission; otherwise the grant is for the whole source.
class PendingGrant {
  const PendingGrant({
    required this.sectionId,
    required this.sectionTitle,
    required this.permissionId,
    this.packageId,
  });

  final String sectionId;
  final String sectionTitle;
  final String permissionId;
  final String? packageId;

  String get dedupeKey => '$sectionId|$permissionId|${packageId ?? ''}';
}

String permissionDisplayName(String permissionId, AppLocalizations l10n) {
  if (permissionId == SourcePermissionIds.network) {
    return l10n.freeNetworkPermission;
  }
  return permissionId;
}

/// In-memory grants. Never starts pre-granted, including for built-in sources.
class SourcePermissionGrantStore extends ChangeNotifier {
  final List<SourcePermissionProfile> _profiles = <SourcePermissionProfile>[];
  final Set<String> _sourceGrants = <String>{};
  final Set<String> _packageGrants = <String>{};
  Future<void>? _catalogLoad;

  List<SourcePermissionProfile> get profiles =>
      List<SourcePermissionProfile>.unmodifiable(_profiles);

  List<SourcePermissionProfile> get builtinProfiles => <SourcePermissionProfile>[
    for (final profile in _profiles)
      if (profile.builtin) profile,
  ];

  bool get hasPending => profiles.any((profile) => profile.pending(this).isNotEmpty);

  bool get builtinHasPending =>
      builtinProfiles.any((profile) => profile.pending(this).isNotEmpty);

  SourcePermissionProfile? profileFor(String sourceId) {
    for (final profile in _profiles) {
      if (profile.id == sourceId) return profile;
    }
    return null;
  }

  bool isSourceGranted({required String sourceId, required String id}) =>
      _sourceGrants.contains(_sourceKey(sourceId, id));

  bool isPackageGranted({required String packageId, required String id}) =>
      _packageGrants.contains(_packageKey(packageId, id));

  /// Loads provider-declared requests once. Sources that do not implement
  /// the catalog still get the built-in GitHub and F-Droid requests, ungranted.
  Future<void> ensureCatalog(dynamic getter) {
    return _catalogLoad ??= _loadCatalog(getter);
  }

  Future<void> _loadCatalog(dynamic getter) async {
    if (getter is ProviderCatalogSource) {
      final providers = await getter.listProviders();
      _profiles
        ..clear()
        ..addAll(providers.map(SourcePermissionProfile.fromProvider));
    }
    if (_profiles.isEmpty) {
      _profiles.addAll(const <SourcePermissionProfile>[
        SourcePermissionProfile(
          id: 'github',
          name: 'GitHub',
          builtin: true,
          requested: <String>[SourcePermissionIds.network],
        ),
        SourcePermissionProfile(
          id: 'fdroid',
          name: 'F-Droid',
          builtin: true,
          requested: <String>[SourcePermissionIds.network],
        ),
      ]);
    }
    notifyListeners();
  }

  List<PendingGrant> pendingForProfiles(Iterable<SourcePermissionProfile> selected) {
    final lines = <PendingGrant>[];
    final seen = <String>{};
    for (final profile in selected) {
      for (final id in profile.pending(this)) {
        final line = PendingGrant(
          sectionId: profile.id,
          sectionTitle: profile.name,
          permissionId: id,
        );
        if (seen.add(line.dedupeKey)) lines.add(line);
      }
    }
    return lines;
  }

  void apply(Iterable<PendingGrant> lines) {
    var changed = false;
    for (final line in lines) {
      final key = line.packageId == null
          ? _sourceKey(line.sectionId, line.permissionId)
          : _packageKey(line.packageId!, line.permissionId);
      final target = line.packageId == null ? _sourceGrants : _packageGrants;
      changed = target.add(key) || changed;
    }
    if (changed) notifyListeners();
  }

  void revokeSource({required String sourceId, required String permissionId}) {
    if (_sourceGrants.remove(_sourceKey(sourceId, permissionId))) {
      notifyListeners();
    }
  }

  static String _sourceKey(String sourceId, String permissionId) =>
      '$sourceId|$permissionId';

  static String _packageKey(String packageId, String permissionId) =>
      '$packageId|$permissionId';
}
