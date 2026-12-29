/// URL parsing for Autogen quick-fill.
///
/// Legacy UPA matched a pasted URL against each hub's app_url_templates
/// (AutoTemplate.urlToAppId). The official GitHub and GitLab hubs used
/// https://github.com/%owner/%repo/ and https://gitlab.com/%owner/%repo/.
/// This parser keeps those rules (host must match, trailing path segments such
/// as /releases are ignored) and extends them for common real-world forms:
/// optional www., http, missing scheme, trailing .git, SSH remotes, and GitLab
/// nested groups (group/subgroup/repo, where GitLab marks the end of the
/// project path with /-/).
library;

enum AutogenForge { github, gitlab }

class AutogenUrlParseResult {
  const AutogenUrlParseResult({
    required this.forge,
    required this.owner,
    required this.repository,
    this.host,
  });

  final AutogenForge forge;
  final String owner;
  final String repository;

  /// Custom GitLab host (for self-hosted instances), null for gitlab.com.
  final String? host;

  @override
  String toString() =>
      'AutogenUrlParseResult(${forge.name}, $owner/$repository, host: $host)';
}

const Set<String> _githubHosts = <String>{'github.com', 'www.github.com'};

const Set<String> _gitlabReservedFirstSegments = <String>{
  'api',
  'users',
  'groups',
  'explore',
  'dashboard',
  'help',
  'admin',
  '-',
};

String _stripGitSuffix(String value) {
  if (value.toLowerCase().endsWith('.git')) {
    return value.substring(0, value.length - 4);
  }
  return value;
}

bool _validSegment(String value) =>
    value.isNotEmpty &&
    value != '.' &&
    value != '..' &&
    !value.contains(RegExp(r'\s'));

/// Parses a GitHub or GitLab project URL. Returns null when the text does not
/// identify a project.
AutogenUrlParseResult? parseAutogenUrl(String raw) {
  var input = raw.trim();
  if (input.isEmpty) return null;

  // SSH remotes: git@github.com:owner/repo.git
  final ssh = RegExp(r'^(?:ssh://)?git@([^:/]+)[:/](.+)$').firstMatch(input);
  if (ssh != null) {
    input = 'https://${ssh.group(1)}/${ssh.group(2)}';
  }
  if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(input)) {
    input = 'https://$input';
  }
  final uri = Uri.tryParse(input);
  if (uri == null || uri.host.isEmpty) return null;
  if (uri.scheme != 'http' && uri.scheme != 'https') return null;
  final host = uri.host.toLowerCase();
  final segments = uri.pathSegments
      .map((segment) => segment.trim())
      .where((segment) => segment.isNotEmpty)
      .toList();

  if (_githubHosts.contains(host)) {
    if (segments.length < 2) return null;
    final owner = segments[0];
    final repo = _stripGitSuffix(segments[1]);
    if (!_validSegment(owner) || !_validSegment(repo)) return null;
    return AutogenUrlParseResult(
      forge: AutogenForge.github,
      owner: owner,
      repository: repo,
    );
  }

  final isGitlabHost =
      host == 'gitlab.com' ||
      host == 'www.gitlab.com' ||
      host.startsWith('gitlab.') ||
      host.contains('.gitlab.');
  if (!isGitlabHost) return null;

  var projectSegments = segments;
  final dash = segments.indexOf('-');
  if (dash >= 0) {
    projectSegments = segments.sublist(0, dash);
  }
  if (projectSegments.length < 2) return null;
  if (_gitlabReservedFirstSegments.contains(projectSegments.first)) {
    return null;
  }
  projectSegments = <String>[
    ...projectSegments.sublist(0, projectSegments.length - 1),
    _stripGitSuffix(projectSegments.last),
  ];
  if (!projectSegments.every(_validSegment)) return null;
  final repo = projectSegments.last;
  final owner = projectSegments
      .sublist(0, projectSegments.length - 1)
      .join('/');
  final normalizedHost = host.startsWith('www.') ? host.substring(4) : host;
  return AutogenUrlParseResult(
    forge: AutogenForge.gitlab,
    owner: owner,
    repository: repo,
    host: normalizedHost == 'gitlab.com' ? null : normalizedHost,
  );
}
