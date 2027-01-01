/// Typed JSON-RPC 2.0 client and immutable models for getter's unified
/// `credentials.*` registry and `provider.instances.*` multi-instance registry.
library;

import 'getter_rpc.dart';

enum CredentialKind {
  pat('pat'),
  password('password'),
  sshKey('ssh_key');

  const CredentialKind(this.wire);
  final String wire;

  static CredentialKind fromWire(Object? raw) => switch (raw) {
    'pat' => CredentialKind.pat,
    'password' => CredentialKind.password,
    'ssh_key' => CredentialKind.sshKey,
    _ => throw FormatException('Unknown credential kind: $raw'),
  };
}

class ProviderInstanceModel {
  const ProviderInstanceModel({
    required this.id,
    required this.providerId,
    required this.label,
    required this.baseUrl,
    required this.builtin,
    required this.category,
    this.p4port,
    this.swarmUrl,
    this.username,
    this.unicodeServer,
    this.client,
    this.sslFingerprint,
    this.p4Path,
  });

  final String id;
  final String providerId;
  final String label;
  final String baseUrl;
  final bool builtin;
  final String category;
  final String? p4port;
  final String? swarmUrl;
  final String? username;
  final bool? unicodeServer;
  final String? client;
  final String? sslFingerprint;
  final String? p4Path;

  factory ProviderInstanceModel.fromJson(Map<String, Object?> json) {
    return ProviderInstanceModel(
      id: _reqStr(json, 'id'),
      providerId: _reqStr(json, 'provider_id'),
      label: _reqStr(json, 'label'),
      baseUrl: _reqStr(json, 'base_url'),
      builtin: json['builtin'] == true,
      category: _optStr(json, 'category') ?? 'code_hosting',
      p4port: _optStr(json, 'p4port'),
      swarmUrl: _optStr(json, 'swarm_url'),
      username: _optStr(json, 'username'),
      unicodeServer: json['unicode_server'] is bool
          ? json['unicode_server']! as bool
          : null,
      client: _optStr(json, 'client'),
      sslFingerprint: _optStr(json, 'ssl_fingerprint'),
      p4Path: _optStr(json, 'p4_path'),
    );
  }
}

class CredentialEntryModel {
  const CredentialEntryModel({
    required this.id,
    required this.kind,
    required this.label,
    required this.sourceIds,
    required this.secretRefs,
    this.repoRegex,
    this.usernameHint,
    this.legacy = false,
  });

  final String id;
  final CredentialKind kind;
  final String label;
  final List<String> sourceIds;
  final Map<String, String> secretRefs;
  final String? repoRegex;
  final String? usernameHint;
  final bool legacy;

  factory CredentialEntryModel.fromJson(Map<String, Object?> json) {
    final rawSources = json['source_ids'];
    final sourceIds = rawSources is List
        ? rawSources.whereType<String>().toList(growable: false)
        : const <String>[];
    final rawRefs = json['secret_refs'];
    final secretRefs = <String, String>{};
    if (rawRefs is Map) {
      for (final entry in rawRefs.entries) {
        if (entry.key is String && entry.value is String) {
          secretRefs[entry.key as String] = entry.value as String;
        }
      }
    }
    return CredentialEntryModel(
      id: _reqStr(json, 'id'),
      kind: CredentialKind.fromWire(json['kind']),
      label: _reqStr(json, 'label'),
      sourceIds: sourceIds,
      secretRefs: secretRefs,
      repoRegex: _optStr(json, 'repo_regex'),
      usernameHint: _optStr(json, 'username_hint'),
      legacy: json['legacy'] == true,
    );
  }
}

class CredentialsListResult {
  const CredentialsListResult({
    required this.credentials,
    required this.priorities,
  });

  final List<CredentialEntryModel> credentials;
  final Map<String, List<String>> priorities;

  factory CredentialsListResult.fromJson(Map<String, Object?> json) {
    final rawList = json['credentials'];
    final creds = rawList is List
        ? rawList
              .whereType<Map>()
              .map(
                (m) => CredentialEntryModel.fromJson(
                  Map<String, Object?>.from(m),
                ),
              )
              .toList(growable: false)
        : const <CredentialEntryModel>[];
    final rawPriorities = json['priorities'];
    final priorities = <String, List<String>>{};
    if (rawPriorities is Map) {
      for (final entry in rawPriorities.entries) {
        if (entry.key is String && entry.value is List) {
          priorities[entry.key as String] = (entry.value as List)
              .whereType<String>()
              .toList(growable: false);
        }
      }
    }
    return CredentialsListResult(credentials: creds, priorities: priorities);
  }
}

class CredentialTestResultModel {
  const CredentialTestResultModel({
    required this.id,
    required this.valid,
    required this.status,
    this.account,
    this.scopes = const <String>[],
    this.starredReposAccess,
    this.tokenKind,
    this.expiresAt,
    this.keyType,
    this.fingerprint,
    this.message,
  });

  final String id;
  final bool valid;
  final String status;
  final String? account;
  final List<String> scopes;
  final bool? starredReposAccess;
  final String? tokenKind;
  final String? expiresAt;
  final String? keyType;
  final String? fingerprint;
  final String? message;

  factory CredentialTestResultModel.fromJson(Map<String, Object?> json) {
    final rawScopes = json['scopes'];
    final scopes = rawScopes is List
        ? rawScopes.whereType<String>().toList(growable: false)
        : const <String>[];
    return CredentialTestResultModel(
      id: _reqStr(json, 'id'),
      valid: json['valid'] == true,
      status: _optStr(json, 'status') ?? 'untested',
      account: _optStr(json, 'account'),
      scopes: scopes,
      starredReposAccess: json['starred_repos_access'] is bool
          ? json['starred_repos_access'] as bool
          : null,
      tokenKind: _optStr(json, 'token_kind'),
      expiresAt: _optStr(json, 'expires_at'),
      keyType: _optStr(json, 'key_type'),
      fingerprint: _optStr(json, 'fingerprint'),
      message: _optStr(json, 'message'),
    );
  }
}

class CredentialsRpcClient {
  const CredentialsRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  GetterRpcClient get rpc => _rpc;

  Future<List<ProviderInstanceModel>> listInstances({
    String? providerId,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'provider.instances.list',
      <String, Object?>{
        if (providerId != null && providerId.isNotEmpty)
          'provider_id': providerId,
      },
    );
    final raw = result['instances'];
    if (raw is! List) return const <ProviderInstanceModel>[];
    return raw
        .whereType<Map>()
        .map(
          (m) => ProviderInstanceModel.fromJson(Map<String, Object?>.from(m)),
        )
        .toList(growable: false);
  }

  Future<ProviderInstanceModel> addInstance({
    required String providerId,
    required String label,
    required String baseUrl,
    String? slug,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'provider.instances.add',
      <String, Object?>{
        'provider_id': providerId,
        'label': label,
        'base_url': baseUrl,
        if (slug != null && slug.trim().isNotEmpty) 'slug': slug.trim(),
      },
    );
    final raw = result['instance'];
    if (raw is! Map) {
      throw const FormatException('Missing instance object in RPC response');
    }
    return ProviderInstanceModel.fromJson(Map<String, Object?>.from(raw));
  }

  Future<ProviderInstanceModel> addPerforceInstance({
    required String label,
    String? slug,
    String? p4port,
    String? swarmUrl,
    String? username,
    bool? unicodeServer,
    String? client,
    String? sslFingerprint,
    String? p4Path,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'provider.instances.add',
      <String, Object?>{
        'provider_id': 'perforce',
        'label': label,
        if (slug != null && slug.trim().isNotEmpty) 'slug': slug.trim(),
        if (p4port != null && p4port.trim().isNotEmpty)
          'p4port': p4port.trim(),
        if (swarmUrl != null && swarmUrl.trim().isNotEmpty)
          'swarm_url': swarmUrl.trim(),
        if (username != null && username.trim().isNotEmpty)
          'username': username.trim(),
        'unicode_server': ?unicodeServer,
        if (client != null && client.trim().isNotEmpty)
          'client': client.trim(),
        if (sslFingerprint != null && sslFingerprint.trim().isNotEmpty)
          'ssl_fingerprint': sslFingerprint.trim(),
        if (p4Path != null && p4Path.trim().isNotEmpty)
          'p4_path': p4Path.trim(),
      },
    );
    final raw = result['instance'];
    if (raw is! Map) {
      throw const FormatException('Missing instance object in RPC response');
    }
    return ProviderInstanceModel.fromJson(Map<String, Object?>.from(raw));
  }

  Future<bool> removeInstance(String id) async {
    final result = await _rpc.jsonRpcMap(
      'provider.instances.remove',
      <String, Object?>{'id': id},
    );
    return result['removed'] == true;
  }

  Future<CredentialsListResult> listCredentials({String? sourceId}) async {
    final result = await _rpc.jsonRpcMap('credentials.list', <String, Object?>{
      if (sourceId != null && sourceId.isNotEmpty) 'source_id': sourceId,
    });
    return CredentialsListResult.fromJson(result);
  }

  Future<CredentialEntryModel> upsertCredential({
    String? id,
    required CredentialKind kind,
    required String label,
    required List<String> sourceIds,
    String? repoRegex,
    String? usernameHint,
    Map<String, String> secrets = const <String, String>{},
  }) async {
    final result = await _rpc.jsonRpcMap(
      'credentials.upsert',
      <String, Object?>{
        if (id != null && id.isNotEmpty) 'id': id,
        'kind': kind.wire,
        'label': label,
        'source_ids': sourceIds,
        if (repoRegex != null && repoRegex.trim().isNotEmpty)
          'repo_regex': repoRegex.trim(),
        if (usernameHint != null && usernameHint.trim().isNotEmpty)
          'username_hint': usernameHint.trim(),
        'secrets': secrets,
      },
    );
    final raw = result['credential'];
    if (raw is! Map) {
      throw const FormatException('Missing credential object in RPC response');
    }
    return CredentialEntryModel.fromJson(Map<String, Object?>.from(raw));
  }

  Future<bool> deleteCredential(String id) async {
    final result = await _rpc.jsonRpcMap(
      'credentials.delete',
      <String, Object?>{'id': id},
    );
    return result['deleted'] == true;
  }

  Future<List<String>> setPriority({
    required String sourceId,
    required List<String> credentialIds,
  }) async {
    final result = await _rpc.jsonRpcMap(
      'credentials.set_priority',
      <String, Object?>{
        'source_id': sourceId,
        'credential_ids': credentialIds,
      },
    );
    final raw = result['credential_ids'];
    if (raw is! List) return credentialIds;
    return raw.whereType<String>().toList(growable: false);
  }

  Future<CredentialTestResultModel> testCredential(
    String id, {
    String? apiBaseUrl,
  }) async {
    final result = await _rpc.jsonRpcMap('credentials.test', <String, Object?>{
      'id': id,
      if (apiBaseUrl != null && apiBaseUrl.isNotEmpty)
        'api_base_url': apiBaseUrl,
    });
    return CredentialTestResultModel.fromJson(result);
  }

  Future<List<CredentialTestResultModel>> testAllCredentials() async {
    final result = await _rpc.jsonRpcMap(
      'credentials.test_all',
      const <String, Object?>{},
    );
    final raw = result['results'];
    if (raw is! List) return const <CredentialTestResultModel>[];
    return raw
        .whereType<Map>()
        .map(
          (m) =>
              CredentialTestResultModel.fromJson(Map<String, Object?>.from(m)),
        )
        .toList(growable: false);
  }
}

/// Resolves a [CredentialsRpcClient] when [adapter] implements [GetterRpcClient].
CredentialsRpcClient? credentialsRpcClientFor(Object adapter) {
  if (adapter is GetterRpcClient) {
    return CredentialsRpcClient(adapter);
  }
  return null;
}

String _reqStr(Map<String, Object?> json, String key) {
  final v = json[key];
  if (v is String) return v;
  throw FormatException('Expected string for "$key", got $v');
}

String? _optStr(Map<String, Object?> json, String key) {
  final v = json[key];
  return v is String && v.isNotEmpty ? v : null;
}
