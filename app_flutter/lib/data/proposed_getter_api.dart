/// Proposed getter capabilities the MD3 UI needs but the current
/// [GetterAdapter] contract does not expose yet.
///
/// Adapters may optionally implement these interfaces. The UI feature-detects
/// them (`getter is PackageInsightSource`) and renders an explicit
/// "not provided by getter yet" state otherwise. Shapes here are UI-facing
/// proposals for the Rust getter API, not final wire formats.
library;

import '../getter_adapter.dart';

/// Per-package release history, changelog, provenance and advisories.
/// Proposed getter call: `package.insight(package_id)`.
abstract interface class PackageInsightSource {
  Future<PackageInsight> loadPackageInsight(String packageId);
}

/// Provider (Lua source logic) catalog.
/// Proposed getter call: `providers.list()`.
abstract interface class ProviderCatalogSource {
  Future<List<ProviderSummary>> listProviders();
}

/// Resolve a user-typed URL / identifier to a provider + package draft.
/// Proposed getter call: `package.resolve_input(text)`.
abstract interface class PackageInputResolver {
  Future<PackageInputResolution?> resolvePackageInput(String input);
}

/// Mutating the tracked-package policy (pin/unpin, enable, favorite).
/// Proposed getter call: `tracked.set_policy(package_id, {...})`.
abstract interface class TrackedPackagePolicyWriter {
  Future<void> setPinVersion(String packageId, String? version);
}

/// Device/host identity and remote-host connections.
///
/// NOTE (owner, 2026‑12‑10): no special remote API is needed. A remote device
/// (e.g. a PC) exposes getter's *existing* JSON-RPC methods over the network,
/// and the app connects to it as just another getter endpoint. In the UI a
/// "device" is therefore `{display name, getter RPC endpoint}` where the
/// endpoint is either local (in-process / native bridge) or a remote URL.
/// List segments = one per connected getter endpoint, labelled with the
/// device name. Device names come from the endpoint/connection config on the
/// app side (mocked here).
abstract interface class DeviceCatalogSource {
  Future<List<DeviceSummary>> listDevices();
}

class DeviceSummary {
  const DeviceSummary({
    required this.id,
    required this.displayName,
    required this.endpoint,
    required this.local,
    this.connection = DeviceConnectionState.online,
  });

  /// Stable id of the connection.
  final String id;

  /// User-facing name, e.g. "Pixel 8", "xz-desktop".
  final String displayName;

  /// Getter RPC endpoint: `local` (in-process / native bridge) or a remote
  /// JSON-RPC URL.
  final String endpoint;

  /// True for the device running this UI; rendered as the first segment.
  final bool local;

  final DeviceConnectionState connection;
}

enum DeviceConnectionState { online, offline, connecting }

/// Per-package facts not in `AppSummary` today.
/// Proposed getter call: `packages.facts()` / extra `startup.apps[]` fields.
abstract interface class PackageFactsSource {
  Future<Map<String, PackageFacts>> loadPackageFacts();
}

class PackageFacts {
  const PackageFacts({
    required this.packageId,
    this.platform,
    this.sourceId,
    this.installPermissions = const <PermissionDelta>[],
    this.requiresFreeNetwork = false,
  });

  final String packageId;

  /// Provider/source that serves this package (`github`, `fdroid`, …).
  /// Used to match source-level permission grants. Not an exemption.
  final String? sourceId;

  /// Platform tag: `android`, `cli`, `pc`, `linux`, ...
  /// Falls back to the package-id prefix when absent.
  final String? platform;

  /// Permission changes the *candidate* update introduces.
  final List<PermissionDelta> installPermissions;

  /// The package's provider needs unrestricted network access
  /// (`free_network` / `allow_free_network`). Counts as "needs permissions"
  /// for Update all.
  final bool requiresFreeNetwork;
}

class PermissionDelta {
  const PermissionDelta({required this.name, this.isNew = true});

  final String name;
  final bool isNew;
}

class PackageInsight {
  const PackageInsight({
    required this.packageId,
    this.summary,
    this.upstreamUrl,
    this.providerId,
    this.releases = const <PackageRelease>[],
    this.sources = const <PackageSourceBinding>[],
    this.advisories = const <SecurityAdvisory>[],
  });

  final String packageId;
  final String? summary;
  final String? upstreamUrl;
  final String? providerId;
  final List<PackageRelease> releases;
  final List<PackageSourceBinding> sources;
  final List<SecurityAdvisory> advisories;
}

class PackageRelease {
  const PackageRelease({
    required this.version,
    this.publishedAt,
    this.channel = 'stable',
    this.changelog,
    this.artifactNames = const <String>[],
  });

  final String version;
  final DateTime? publishedAt;
  final String channel;
  final String? changelog;
  final List<String> artifactNames;
}

/// One repository/overlay layer contributing to a package definition.
class PackageSourceBinding {
  const PackageSourceBinding({
    required this.repositoryId,
    required this.providerId,
    required this.active,
    this.detail,
  });

  final String repositoryId;
  final String providerId;
  final bool active;
  final String? detail;
}

class SecurityAdvisory {
  const SecurityAdvisory({
    required this.id,
    required this.summary,
    required this.severity,
    this.fixedIn,
  });

  /// e.g. OSV / GHSA / CVE id.
  final String id;
  final String summary;
  final String severity;
  final String? fixedIn;
}

class ProviderSummary {
  const ProviderSummary({
    required this.id,
    required this.name,
    required this.kind,
    this.description,
    this.requiresNetwork = true,
    this.hasCredentials = false,
    this.packageCount = 0,
  });

  final String id;
  final String name;

  /// `builtin`, `lua`, `overlay`.
  final String kind;
  final String? description;
  final bool requiresNetwork;
  final bool hasCredentials;
  final int packageCount;
}

class PackageInputResolution {
  const PackageInputResolution({
    required this.providerId,
    required this.providerName,
    this.githubInput,
    this.packageId,
  });

  final String providerId;
  final String providerName;
  final GithubAutogenPreviewInput? githubInput;
  final String? packageId;
}
