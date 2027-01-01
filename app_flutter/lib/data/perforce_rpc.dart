/// Typed JSON-RPC 2.0 client and immutable models for getter's `perforce.*`
/// update source endpoints (`p4` CLI + Swarm v11 HTTP API).
library;

import 'getter_rpc.dart';

enum PerforceTransportMode {
  auto('auto'),
  p4Cli('p4_cli'),
  swarm('swarm');

  const PerforceTransportMode(this.wire);
  final String wire;
}

enum PerforceTrackMode {
  file('file'),
  changes('changes'),
  labels('labels');

  const PerforceTrackMode(this.wire);
  final String wire;
}

class PerforceConnectionTestModel {
  const PerforceConnectionTestModel({
    required this.ok,
    required this.transportUsed,
    this.serverAddress,
    this.serverVersion,
    this.user,
    required this.authenticated,
    required this.message,
  });

  final bool ok;
  final String transportUsed;
  final String? serverAddress;
  final String? serverVersion;
  final String? user;
  final bool authenticated;
  final String message;

  factory PerforceConnectionTestModel.fromJson(Map<String, Object?> json) {
    return PerforceConnectionTestModel(
      ok: json['ok'] == true,
      transportUsed: _optStr(json, 'transport_used') ?? 'auto',
      serverAddress: _optStr(json, 'server_address'),
      serverVersion: _optStr(json, 'server_version'),
      user: _optStr(json, 'user'),
      authenticated: json['authenticated'] == true,
      message: _optStr(json, 'message') ?? '',
    );
  }
}

class PerforceCandidateModel {
  const PerforceCandidateModel({
    required this.version,
    required this.revisionPin,
    this.change,
    this.fileRev,
    this.changelog,
    required this.fileName,
    required this.downloadUrl,
    this.size,
    this.digest,
    this.action,
    this.publishedAt,
  });

  final String version;
  final String revisionPin;
  final int? change;
  final int? fileRev;
  final String? changelog;
  final String fileName;
  final String downloadUrl;
  final int? size;
  final String? digest;
  final String? action;
  final int? publishedAt;

  factory PerforceCandidateModel.fromJson(Map<String, Object?> json) {
    return PerforceCandidateModel(
      version: _optStr(json, 'version') ?? '',
      revisionPin: _optStr(json, 'revision_pin') ?? '',
      change: _optInt(json, 'change'),
      fileRev: _optInt(json, 'file_rev'),
      changelog: _optStr(json, 'changelog'),
      fileName: _optStr(json, 'file_name') ?? '',
      downloadUrl: _optStr(json, 'download_url') ?? '',
      size: _optInt(json, 'size'),
      digest: _optStr(json, 'digest'),
      action: _optStr(json, 'action'),
      publishedAt: _optInt(json, 'published_at'),
    );
  }
}

class PerforcePackagePreviewModel {
  const PerforcePackagePreviewModel({
    required this.packageId,
    required this.sourceId,
    required this.name,
    this.transportUsed,
    required this.luaScript,
    required this.candidates,
  });

  final String packageId;
  final String sourceId;
  final String name;
  final String? transportUsed;
  final String luaScript;
  final List<PerforceCandidateModel> candidates;

  factory PerforcePackagePreviewModel.fromJson(Map<String, Object?> json) {
    final rawCandidates = json['candidates'];
    final candidates = rawCandidates is List
        ? rawCandidates
              .whereType<Map>()
              .map(
                (m) => PerforceCandidateModel.fromJson(
                  Map<String, Object?>.from(m),
                ),
              )
              .toList(growable: false)
        : const <PerforceCandidateModel>[];
    return PerforcePackagePreviewModel(
      packageId: _optStr(json, 'package_id') ?? '',
      sourceId: _optStr(json, 'source_id') ?? '',
      name: _optStr(json, 'name') ?? '',
      transportUsed: _optStr(json, 'transport_used'),
      luaScript: _optStr(json, 'lua_script') ?? '',
      candidates: candidates,
    );
  }
}

class PerforceSavedPackageModel {
  const PerforceSavedPackageModel({
    required this.packageId,
    required this.sourceId,
    required this.scriptPath,
    required this.luaScript,
    required this.addedToWorld,
  });

  final String packageId;
  final String sourceId;
  final String scriptPath;
  final String luaScript;
  final bool addedToWorld;

  factory PerforceSavedPackageModel.fromJson(Map<String, Object?> json) {
    return PerforceSavedPackageModel(
      packageId: _optStr(json, 'package_id') ?? '',
      sourceId: _optStr(json, 'source_id') ?? '',
      scriptPath: _optStr(json, 'script_path') ?? '',
      luaScript: _optStr(json, 'lua_script') ?? '',
      addedToWorld: json['added_to_world'] == true,
    );
  }
}

class PerforceRpcClient {
  const PerforceRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<PerforceConnectionTestModel> testConnection({
    String? sourceId,
    String? p4port,
    String? swarmUrl,
    String? username,
    bool unicodeServer = false,
    String? client,
    String? sslFingerprint,
    String? p4Path,
    PerforceTransportMode transport = PerforceTransportMode.auto,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'perforce.test_connection',
      <String, Object?>{
        if (sourceId != null && sourceId.trim().isNotEmpty)
          'source_id': sourceId.trim(),
        if (p4port != null && p4port.trim().isNotEmpty)
          'p4port': p4port.trim(),
        if (swarmUrl != null && swarmUrl.trim().isNotEmpty)
          'swarm_url': swarmUrl.trim(),
        if (username != null && username.trim().isNotEmpty)
          'username': username.trim(),
        if (unicodeServer) 'unicode_server': true,
        if (client != null && client.trim().isNotEmpty)
          'client': client.trim(),
        if (sslFingerprint != null && sslFingerprint.trim().isNotEmpty)
          'ssl_fingerprint': sslFingerprint.trim(),
        if (p4Path != null && p4Path.trim().isNotEmpty)
          'p4_path': p4Path.trim(),
        if (transport != PerforceTransportMode.auto)
          'transport': transport.wire,
      },
    );
    return PerforceConnectionTestModel.fromJson(result);
  }

  Future<PerforcePackagePreviewModel> previewPackage({
    required String sourceId,
    required PerforceTrackMode mode,
    String? depotPath,
    String? artifactPath,
    String? versionFile,
    String? labelPattern,
    bool archiveZip = false,
    int limit = 20,
    String? name,
    String? packageId,
    PerforceTransportMode transport = PerforceTransportMode.auto,
    bool skipFetch = false,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'perforce.preview_package',
      <String, Object?>{
        'source_id': sourceId.trim(),
        'mode': mode.wire,
        if (depotPath != null && depotPath.trim().isNotEmpty)
          'depot_path': depotPath.trim(),
        if (artifactPath != null && artifactPath.trim().isNotEmpty)
          'artifact_path': artifactPath.trim(),
        if (versionFile != null && versionFile.trim().isNotEmpty)
          'version_file': versionFile.trim(),
        if (labelPattern != null && labelPattern.trim().isNotEmpty)
          'label_pattern': labelPattern.trim(),
        if (archiveZip) 'archive_zip': true,
        'limit': limit,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (packageId != null && packageId.trim().isNotEmpty)
          'package_id': packageId.trim(),
        if (transport != PerforceTransportMode.auto)
          'transport': transport.wire,
        if (skipFetch) 'skip_fetch': true,
      },
    );
    return PerforcePackagePreviewModel.fromJson(result);
  }

  Future<PerforceSavedPackageModel> savePackage({
    required String sourceId,
    required PerforceTrackMode mode,
    String? depotPath,
    String? artifactPath,
    String? versionFile,
    String? labelPattern,
    bool archiveZip = false,
    int limit = 20,
    String? name,
    String? packageId,
    PerforceTransportMode transport = PerforceTransportMode.auto,
    bool addToWorld = true,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'perforce.save_package',
      <String, Object?>{
        'source_id': sourceId.trim(),
        'mode': mode.wire,
        if (depotPath != null && depotPath.trim().isNotEmpty)
          'depot_path': depotPath.trim(),
        if (artifactPath != null && artifactPath.trim().isNotEmpty)
          'artifact_path': artifactPath.trim(),
        if (versionFile != null && versionFile.trim().isNotEmpty)
          'version_file': versionFile.trim(),
        if (labelPattern != null && labelPattern.trim().isNotEmpty)
          'label_pattern': labelPattern.trim(),
        if (archiveZip) 'archive_zip': true,
        'limit': limit,
        if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
        if (packageId != null && packageId.trim().isNotEmpty)
          'package_id': packageId.trim(),
        if (transport != PerforceTransportMode.auto)
          'transport': transport.wire,
        'add_to_world': addToWorld,
      },
    );
    return PerforceSavedPackageModel.fromJson(result);
  }
}

/// Resolves a [PerforceRpcClient] when [adapter] implements [GetterRpcClient].
PerforceRpcClient? perforceRpcClientFor(Object adapter) {
  if (adapter is GetterRpcClient) {
    return PerforceRpcClient(adapter);
  }
  return null;
}

String? _optStr(Map<String, Object?> json, String key) {
  final v = json[key];
  return v is String && v.isNotEmpty ? v : null;
}

int? _optInt(Map<String, Object?> json, String key) {
  final v = json[key];
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v);
  return null;
}
