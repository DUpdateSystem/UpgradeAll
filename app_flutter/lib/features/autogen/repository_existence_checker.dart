import 'dart:async';
import 'dart:io';

import 'autogen_url_parser.dart';

enum RepositoryCheckStatus { exists, notFound, networkError, invalidInput }

class RepositoryCheckResult {
  const RepositoryCheckResult(this.status, {this.detail});

  final RepositoryCheckStatus status;
  final String? detail;
}

/// Minimal HTTP response used by [RepositoryExistenceChecker].
class RepositoryCheckResponse {
  const RepositoryCheckResponse(this.statusCode);

  final int statusCode;
}

typedef RepositoryCheckTransport =
    Future<RepositoryCheckResponse> Function(
      Uri uri,
      Map<String, String> headers,
    );

/// Checks whether a GitHub/GitLab project exists.
///
/// GitHub: GET https://api.github.com/repos/{owner}/{repo}.
/// GitLab: GET https://{host}/api/v4/projects/{urlEncodedPath} where the
/// project path owner/repo is percent-encoded as one segment (%2F).
class RepositoryExistenceChecker {
  RepositoryExistenceChecker({
    RepositoryCheckTransport? transport,
    this.timeout = const Duration(seconds: 10),
  }) : _transport = transport ?? _defaultTransport;

  final RepositoryCheckTransport _transport;
  final Duration timeout;

  static Future<RepositoryCheckResponse> _defaultTransport(
    Uri uri,
    Map<String, String> headers,
  ) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(uri);
      headers.forEach(request.headers.set);
      request.followRedirects = true;
      final response = await request.close();
      await response.drain<void>();
      return RepositoryCheckResponse(response.statusCode);
    } finally {
      client.close(force: true);
    }
  }

  static Uri buildUri({
    required AutogenForge forge,
    required String owner,
    required String repository,
    String? gitlabHost,
  }) {
    if (forge == AutogenForge.github) {
      return Uri.https('api.github.com', '/repos/$owner/$repository');
    }
    if (forge == AutogenForge.codeberg) {
      return Uri.https('codeberg.org', '/api/v1/repos/$owner/$repository');
    }
    if (forge == AutogenForge.gitea) {
      var host = (gitlabHost == null || gitlabHost.trim().isEmpty)
          ? 'codeberg.org'
          : gitlabHost.trim().replaceFirst(RegExp(r'^https?://'), '');
      while (host.endsWith('/')) {
        host = host.substring(0, host.length - 1);
      }
      return Uri.https(host, '/api/v1/repos/$owner/$repository');
    }
    final host = (gitlabHost == null || gitlabHost.trim().isEmpty)
        ? 'gitlab.com'
        : gitlabHost.trim();
    final projectPath = Uri.encodeComponent('$owner/$repository');
    return Uri.parse('https://$host/api/v4/projects/$projectPath');
  }

  Future<RepositoryCheckResult> check({
    required AutogenForge forge,
    required String owner,
    required String repository,
    String? gitlabHost,
  }) async {
    if (forge == AutogenForge.git) {
      return const RepositoryCheckResult(RepositoryCheckStatus.exists);
    }
    final o = owner.trim();
    final r = repository.trim();
    if (o.isEmpty || r.isEmpty) {
      return const RepositoryCheckResult(RepositoryCheckStatus.invalidInput);
    }
    final uri = buildUri(
      forge: forge,
      owner: o,
      repository: r,
      gitlabHost: gitlabHost,
    );
    try {
      final response = await _transport(uri, <String, String>{
        'Accept': forge == AutogenForge.github
            ? 'application/vnd.github+json'
            : 'application/json',
        'User-Agent': 'UpgradeAll-Autogen',
      }).timeout(timeout);
      final code = response.statusCode;
      if (code >= 200 && code < 300) {
        return const RepositoryCheckResult(RepositoryCheckStatus.exists);
      }
      if (code == 404 || code == 410) {
        return const RepositoryCheckResult(RepositoryCheckStatus.notFound);
      }
      return RepositoryCheckResult(
        RepositoryCheckStatus.networkError,
        detail: 'HTTP $code',
      );
    } on TimeoutException {
      return const RepositoryCheckResult(
        RepositoryCheckStatus.networkError,
        detail: 'timeout',
      );
    } catch (error) {
      return RepositoryCheckResult(
        RepositoryCheckStatus.networkError,
        detail: error.toString(),
      );
    }
  }
}
