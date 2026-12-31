/// Typed JSON-RPC 2.0 client for getter's `provider.discover.*` endpoints
/// (PAT-authenticated starred repositories and token scope inspection).
library;

import 'getter_rpc.dart';

/// Pre-filled minimal read-only GitHub Fine-Grained PAT creation URL.
const String kGithubPrefilledPatUrl =
    'https://github.com/settings/personal-access-tokens/new'
    '?name=UpgradeAll'
    '&description=Read-only+releases+and+starred+repositories'
    '&starring=read';

/// Pre-filled minimal read-only GitLab PAT creation URL (respecting custom host).
String gitlabPrefilledPatUrl({String? host}) {
  final raw = (host ?? '').trim().replaceAll(RegExp(r'/+$'), '');
  final base = raw.isEmpty
      ? 'https://gitlab.com'
      : (raw.contains('://') ? raw : 'https://$raw');
  return '$base/-/user_settings/personal_access_tokens'
      '?name=UpgradeAll'
      '&description=Read-only+releases+and+starred+projects'
      '&scopes=read_api';
}

class StarredRepoItem {
  const StarredRepoItem({
    required this.name,
    required this.fullName,
    required this.owner,
    required this.repo,
    this.description,
    required this.htmlUrl,
    required this.stars,
    this.language,
    this.updatedAt,
    required this.isPrivate,
    required this.coordinate,
    required this.sourceUrl,
  });

  final String name;
  final String fullName;
  final String owner;
  final String repo;
  final String? description;
  final String htmlUrl;
  final int stars;
  final String? language;
  final String? updatedAt;
  final bool isPrivate;
  final String coordinate;
  final String sourceUrl;

  factory StarredRepoItem.fromJson(Map<String, Object?> json) {
    return StarredRepoItem(
      name: (json['name'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      owner: (json['owner'] as String?) ?? '',
      repo: (json['repo'] as String?) ?? '',
      description: json['description'] as String?,
      htmlUrl: (json['html_url'] as String?) ?? '',
      stars: (json['stars'] as num?)?.toInt() ?? 0,
      language: json['language'] as String?,
      updatedAt: json['updated_at'] as String?,
      isPrivate: json['is_private'] == true,
      coordinate: (json['coordinate'] as String?) ?? '',
      sourceUrl: (json['source_url'] as String?) ?? '',
    );
  }
}

class StarredReposResult {
  const StarredReposResult({
    required this.providerId,
    required this.status,
    this.authReason,
    this.httpStatus,
    required this.secretRef,
    required this.page,
    required this.perPage,
    required this.hasMore,
    required this.items,
  });

  final String providerId;
  final String status;
  final String? authReason;
  final int? httpStatus;
  final String secretRef;
  final int page;
  final int perPage;
  final bool hasMore;
  final List<StarredRepoItem> items;

  bool get needsAuth => status == 'needs_auth';
  bool get isOk => status == 'ok';

  factory StarredReposResult.fromJson(Map<String, Object?> json) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map<Object?, Object?>>()
              .map(
                (e) => StarredRepoItem.fromJson(
                  e.map((k, v) => MapEntry('$k', v)),
                ),
              )
              .toList(growable: false)
        : const <StarredRepoItem>[];
    return StarredReposResult(
      providerId: (json['provider_id'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'needs_auth',
      authReason: json['auth_reason'] as String?,
      httpStatus: (json['http_status'] as num?)?.toInt(),
      secretRef: (json['secret_ref'] as String?) ?? '',
      page: (json['page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 30,
      hasMore: json['has_more'] == true,
      items: items,
    );
  }
}

class TokenInspectionResult {
  const TokenInspectionResult({
    required this.providerId,
    required this.status,
    this.authReason,
    this.httpStatus,
    required this.secretRef,
    this.tokenKind,
    this.accountLabel,
    this.tokenName,
    required this.scopes,
    this.starredReposAccess,
    this.rateLimit,
    this.rateLimitRemaining,
    this.active,
    this.revoked,
    this.expiresAt,
  });

  final String providerId;
  final String status;
  final String? authReason;
  final int? httpStatus;
  final String secretRef;
  final String? tokenKind;
  final String? accountLabel;
  final String? tokenName;
  final List<String> scopes;
  final bool? starredReposAccess;
  final int? rateLimit;
  final int? rateLimitRemaining;
  final bool? active;
  final bool? revoked;
  final String? expiresAt;

  bool get needsAuth => status == 'needs_auth';
  bool get isOk => status == 'ok';

  factory TokenInspectionResult.fromJson(Map<String, Object?> json) {
    final rawScopes = json['scopes'];
    final scopes = rawScopes is List
        ? rawScopes.whereType<String>().toList(growable: false)
        : const <String>[];
    return TokenInspectionResult(
      providerId: (json['provider_id'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'needs_auth',
      authReason: json['auth_reason'] as String?,
      httpStatus: (json['http_status'] as num?)?.toInt(),
      secretRef: (json['secret_ref'] as String?) ?? '',
      tokenKind: json['token_kind'] as String?,
      accountLabel: json['account_label'] as String?,
      tokenName: json['token_name'] as String?,
      scopes: scopes,
      starredReposAccess: json['starred_repos_access'] as bool?,
      rateLimit: (json['rate_limit'] as num?)?.toInt(),
      rateLimitRemaining: (json['rate_limit_remaining'] as num?)?.toInt(),
      active: json['active'] as bool?,
      revoked: json['revoked'] as bool?,
      expiresAt: json['expires_at'] as String?,
    );
  }
}

class ProviderDiscoverRpcClient {
  const ProviderDiscoverRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<StarredReposResult> listStarred({
    required String providerId,
    int page = 1,
    int perPage = 30,
    String? host,
  }) async {
    final params = <String, Object?>{
      'provider_id': providerId,
      'page': page,
      'per_page': perPage,
      if (host != null && host.trim().isNotEmpty) 'host': host.trim(),
    };
    final raw = await _rpc.jsonRpcMap('provider.discover.starred', params);
    return StarredReposResult.fromJson(raw);
  }

  Future<TokenInspectionResult> inspectToken({
    required String providerId,
    String? host,
  }) async {
    final params = <String, Object?>{
      'provider_id': providerId,
      if (host != null && host.trim().isNotEmpty) 'host': host.trim(),
    };
    final raw = await _rpc.jsonRpcMap('provider.discover.inspect_token', params);
    return TokenInspectionResult.fromJson(raw);
  }
}

ProviderDiscoverRpcClient? providerDiscoverRpcClientFor(Object adapter) {
  if (adapter is GetterRpcClient) {
    return ProviderDiscoverRpcClient(adapter);
  }
  return null;
}
