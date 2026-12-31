/// URL parsing for Autogen quick-fill.
///
/// Legacy UPA matched a pasted URL against each hub's app_url_templates
/// (AutoTemplate.urlToAppId). The official GitHub and GitLab hubs used
/// https://github.com/%owner/%repo/ and https://gitlab.com/%owner/%repo/.
/// This parser keeps those rules (host must match, trailing path segments such
/// as /releases are ignored) and extends them for Codeberg, Gitea/Forgejo,
/// arbitrary Git remotes (.git, git://, ssh://, and SCP-style git@host:path),
/// optional www., http, missing scheme, and GitLab nested groups.
library;

enum AutogenForge { github, gitlab, codeberg, gitea, git }

class AutogenUrlParseResult {
  const AutogenUrlParseResult({
    required this.forge,
    required this.owner,
    required this.repository,
    this.host,
    this.gitUrl,
  });

  final AutogenForge forge;
  final String owner;
  final String repository;

  /// Custom host (for self-hosted GitLab / Gitea / Forgejo), null for default host.
  final String? host;

  /// Original remote URL for arbitrary Git tag/zip repositories.
  final String? gitUrl;

  @override
  String toString() =>
      'AutogenUrlParseResult(${forge.name}, $owner/$repository, host: $host, gitUrl: $gitUrl)';
}

const Set<String> _githubHosts = <String>{'github.com', 'www.github.com'};
const Set<String> _codebergHosts = <String>{'codeberg.org', 'www.codeberg.org'};
const Set<String> _knownGiteaForgejoHosts = <String>{
  'code.forgejo.org',
  'git.disroot.org',
  'gitea.com',
  'www.gitea.com',
};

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

bool _isGiteaOrForgejoHost(String host) =>
    _knownGiteaForgejoHosts.contains(host) ||
    host.startsWith('gitea.') ||
    host.contains('.gitea.') ||
    host.startsWith('forgejo.') ||
    host.contains('.forgejo.');

/// Parses a GitHub, GitLab, Codeberg, Gitea/Forgejo, or arbitrary Git project URL.
/// Returns null when the text does not identify a project.
AutogenUrlParseResult? parseAutogenUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  var input = trimmed;
  var isExplicitSshOrGitScheme = false;

  // SCP-style SSH remotes: git@host:owner/repo.git
  final scp = RegExp(r'^([^/:@\s]+)@([^:/\s]+):(.+)$').firstMatch(input);
  if (scp != null && !input.contains('://')) {
    isExplicitSshOrGitScheme = true;
    input = 'https://${scp.group(2)}/${scp.group(3)}';
  } else if (input.toLowerCase().startsWith('ssh://') ||
      input.toLowerCase().startsWith('git://')) {
    isExplicitSshOrGitScheme = true;
    input = input.replaceFirst(RegExp(r'^(ssh|git)://', caseSensitive: false), 'https://');
  } else if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(input)) {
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

  // If user pasted an explicit ssh:// or git:// URL for a non-known-forge host,
  // or any URL ending in .git on a non-known-forge host, route to arbitrary Git!
  if (_githubHosts.contains(host) && !isExplicitSshOrGitScheme) {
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

  // SSH remote targeting GitHub still maps cleanly to GitHub when using git@github.com:owner/repo.git
  if (_githubHosts.contains(host) && isExplicitSshOrGitScheme && !trimmed.toLowerCase().startsWith('git://')) {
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

  if (_codebergHosts.contains(host)) {
    if (segments.length < 2) return null;
    final owner = segments[0];
    final repo = _stripGitSuffix(segments[1]);
    if (!_validSegment(owner) || !_validSegment(repo)) return null;
    return AutogenUrlParseResult(
      forge: AutogenForge.codeberg,
      owner: owner,
      repository: repo,
    );
  }

  if (_isGiteaOrForgejoHost(host)) {
    if (segments.length < 2) return null;
    final owner = segments[0];
    final repo = _stripGitSuffix(segments[1]);
    if (!_validSegment(owner) || !_validSegment(repo)) return null;
    final normalizedHost = host.startsWith('www.') ? host.substring(4) : host;
    return AutogenUrlParseResult(
      forge: AutogenForge.gitea,
      owner: owner,
      repository: repo,
      host: normalizedHost,
    );
  }

  final isGitlabHost =
      host == 'gitlab.com' ||
      host == 'www.gitlab.com' ||
      host.startsWith('gitlab.') ||
      host.contains('.gitlab.');
  if (isGitlabHost) {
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

  // Arbitrary Git repository: ssh://, git://, SCP-style git@host:path, or .git suffix.
  final endsWithDotGit =
      segments.isNotEmpty && segments.last.toLowerCase().endsWith('.git');
  if (isExplicitSshOrGitScheme || endsWithDotGit) {
    if (segments.isEmpty) return null;
    final repo = _stripGitSuffix(segments.last);
    final owner = segments.length >= 2
        ? segments.sublist(0, segments.length - 1).join('/')
        : host;
    if (!_validSegment(repo)) return null;
    final gitUrl =
        (isExplicitSshOrGitScheme ||
            RegExp(r'^https?://', caseSensitive: false).hasMatch(trimmed))
        ? trimmed
        : 'https://$trimmed';
    return AutogenUrlParseResult(
      forge: AutogenForge.git,
      owner: owner,
      repository: repo,
      host: host,
      gitUrl: gitUrl,
    );
  }

  return null;
}
