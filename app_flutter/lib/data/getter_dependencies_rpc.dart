/// Typed JSON-RPC client for getter versioned package dependencies and
/// unused-dependency autoremove (`depclean`).
library;

import '../getter_adapter.dart';
import 'getter_rpc.dart';

enum DependencyStatus {
  satisfied,
  missing,
  versionMismatch,
  conflict,
  invalidAtom;

  static DependencyStatus parse(String? raw) => switch (raw) {
    'satisfied' => DependencyStatus.satisfied,
    'missing' => DependencyStatus.missing,
    'version_mismatch' => DependencyStatus.versionMismatch,
    'conflict' => DependencyStatus.conflict,
    'invalid_atom' => DependencyStatus.invalidAtom,
    _ => DependencyStatus.missing,
  };
}

class DependencyEdge {
  const DependencyEdge({
    required this.atom,
    this.packageId,
    this.constraint,
    this.repository,
    this.installedVersion,
    required this.satisfied,
    required this.status,
    this.reason,
  });

  final String atom;
  final String? packageId;
  final String? constraint;
  final String? repository;
  final String? installedVersion;
  final bool satisfied;
  final DependencyStatus status;
  final String? reason;

  factory DependencyEdge.fromJson(Map<String, Object?> json) => DependencyEdge(
    atom: json['atom'] as String? ?? '',
    packageId: json['package_id'] as String?,
    constraint: json['constraint'] as String?,
    repository: json['repository'] as String?,
    installedVersion: json['installed_version'] as String?,
    satisfied: json['satisfied'] == true,
    status: DependencyStatus.parse(json['status'] as String?),
    reason: json['reason'] as String?,
  );
}

class ReverseDependencyEdge {
  const ReverseDependencyEdge({
    required this.packageId,
    required this.atom,
    this.constraint,
    this.installedVersion,
    required this.satisfied,
    required this.status,
    this.reason,
  });

  final String packageId;
  final String atom;
  final String? constraint;
  final String? installedVersion;
  final bool satisfied;
  final DependencyStatus status;
  final String? reason;

  factory ReverseDependencyEdge.fromJson(Map<String, Object?> json) =>
      ReverseDependencyEdge(
        packageId: json['package_id'] as String? ?? '',
        atom: json['atom'] as String? ?? '',
        constraint: json['constraint'] as String?,
        installedVersion: json['installed_version'] as String?,
        satisfied: json['satisfied'] == true,
        status: DependencyStatus.parse(json['status'] as String?),
        reason: json['reason'] as String?,
      );
}

class DependencyConflict {
  const DependencyConflict({
    required this.targetPackageId,
    this.candidateVersion,
    required this.requiredBy,
    required this.atom,
    this.constraint,
    required this.reason,
  });

  final String targetPackageId;
  final String? candidateVersion;
  final String requiredBy;
  final String atom;
  final String? constraint;
  final String reason;

  factory DependencyConflict.fromJson(Map<String, Object?> json) =>
      DependencyConflict(
        targetPackageId: json['target_package_id'] as String? ?? '',
        candidateVersion: json['candidate_version'] as String?,
        requiredBy: json['required_by'] as String? ?? '',
        atom: json['atom'] as String? ?? '',
        constraint: json['constraint'] as String?,
        reason: json['reason'] as String? ?? '',
      );
}

class PackageDependenciesInfo {
  const PackageDependenciesInfo({
    required this.packageId,
    this.installedVersion,
    required this.isWorld,
    required this.dependencies,
    required this.requiredBy,
    this.transitiveOrder = const <String>[],
    this.cycles = const <List<String>>[],
    this.conflicts = const <DependencyConflict>[],
  });

  final String packageId;
  final String? installedVersion;
  final bool isWorld;
  final List<DependencyEdge> dependencies;
  final List<ReverseDependencyEdge> requiredBy;
  final List<String> transitiveOrder;
  final List<List<String>> cycles;
  final List<DependencyConflict> conflicts;

  factory PackageDependenciesInfo.fromJson(Map<String, Object?> json) =>
      PackageDependenciesInfo(
        packageId: json['package_id'] as String? ?? '',
        installedVersion: json['installed_version'] as String?,
        isWorld: json['is_world'] == true,
        dependencies: _mapList(json['dependencies'], DependencyEdge.fromJson),
        requiredBy: _mapList(json['required_by'], ReverseDependencyEdge.fromJson),
        transitiveOrder: _stringList(json['transitive_order']),
        cycles: (json['cycles'] as List<Object?>? ?? const <Object?>[])
            .whereType<List<Object?>>()
            .map((cycle) => cycle.whereType<String>().toList())
            .toList(),
        conflicts: _mapList(json['conflicts'], DependencyConflict.fromJson),
      );
}

class UnusedDependencyEntry {
  const UnusedDependencyEntry({
    required this.packageId,
    required this.installedVersion,
    required this.name,
    this.repositoryId,
    required this.reason,
  });

  final String packageId;
  final String installedVersion;
  final String name;
  final String? repositoryId;
  final String reason;

  factory UnusedDependencyEntry.fromJson(Map<String, Object?> json) =>
      UnusedDependencyEntry(
        packageId: json['package_id'] as String? ?? '',
        installedVersion: json['installed_version'] as String? ?? '',
        name: json['name'] as String? ?? (json['package_id'] as String? ?? ''),
        repositoryId: json['repository_id'] as String?,
        reason: json['reason'] as String? ?? '',
      );
}

class AutoremovePlan {
  const AutoremovePlan({
    required this.unusedDependencies,
    this.worldPackages = const <String>[],
    this.vdbPackages = const <String>[],
  });

  final List<UnusedDependencyEntry> unusedDependencies;
  final List<String> worldPackages;
  final List<String> vdbPackages;

  factory AutoremovePlan.fromJson(Map<String, Object?> json) => AutoremovePlan(
    unusedDependencies: _mapList(
      json['unused_dependencies'],
      UnusedDependencyEntry.fromJson,
    ),
    worldPackages: _stringList(json['world_packages']),
    vdbPackages: _stringList(json['vdb_packages']),
  );
}

class AutoremoveItemResult {
  const AutoremoveItemResult({
    required this.packageId,
    required this.removed,
    this.installedVersion,
    this.reason,
  });

  final String packageId;
  final bool removed;
  final String? installedVersion;
  final String? reason;

  factory AutoremoveItemResult.fromJson(Map<String, Object?> json) =>
      AutoremoveItemResult(
        packageId: json['package_id'] as String? ?? '',
        removed: json['removed'] == true,
        installedVersion: json['installed_version'] as String?,
        reason: json['reason'] as String?,
      );
}

class AutoremoveExecuteResult {
  const AutoremoveExecuteResult({
    required this.removed,
    required this.skipped,
    required this.results,
  });

  final List<String> removed;
  final List<AutoremoveItemResult> skipped;
  final List<AutoremoveItemResult> results;

  factory AutoremoveExecuteResult.fromJson(Map<String, Object?> json) =>
      AutoremoveExecuteResult(
        removed: _stringList(json['removed']),
        skipped: _mapList(json['skipped'], AutoremoveItemResult.fromJson),
        results: _mapList(json['results'], AutoremoveItemResult.fromJson),
      );
}

class GetterDependenciesRpcClient {
  const GetterDependenciesRpcClient(this.rpc);

  final GetterRpcClient rpc;

  Future<PackageDependenciesInfo> packageDependencies(
    String packageId, {
    String? candidateVersion,
  }) async {
    final params = <String, Object?>{'package_id': packageId};
    if (candidateVersion != null && candidateVersion.isNotEmpty) {
      params['candidate_version'] = candidateVersion;
    }
    final result = await rpc.jsonRpcMap('package.dependencies', params);
    return PackageDependenciesInfo.fromJson(result);
  }

  Future<AutoremovePlan> autoremovePlan() async {
    final result = await rpc.jsonRpcMap('package.autoremove_plan');
    return AutoremovePlan.fromJson(result);
  }

  Future<AutoremoveExecuteResult> autoremove({
    List<String>? packageIds,
    bool force = false,
  }) async {
    final params = <String, Object?>{'force': force};
    if (packageIds != null) {
      params['package_ids'] = packageIds;
    }
    final result = await rpc.jsonRpcMap('package.autoremove', params);
    return AutoremoveExecuteResult.fromJson(result);
  }

  Future<void> keepInWorld(String packageId) async {
    await rpc.jsonRpcMap('world.add', <String, Object?>{'atom': packageId});
  }
}

GetterDependenciesRpcClient? dependenciesClientFor(GetterAdapter getter) {
  if (getter is GetterRpcClient) {
    return GetterDependenciesRpcClient(getter as GetterRpcClient);
  }
  return null;
}

List<String> _stringList(Object? raw) =>
    (raw as List<Object?>? ?? const <Object?>[]).whereType<String>().toList();

List<T> _mapList<T>(Object? raw, T Function(Map<String, Object?>) parse) =>
    (raw as List<Object?>? ?? const <Object?>[])
        .whereType<Map<Object?, Object?>>()
        .map((m) => parse(m.cast<String, Object?>()))
        .toList();
