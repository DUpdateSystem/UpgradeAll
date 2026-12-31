/// URL parsing for Autogen quick-fill.
///
/// Legacy UPA matched a pasted URL against each hub's app_url_templates
/// (AutoTemplate.urlToAppId). The official GitHub and GitLab hubs used
/// https://github.com/%owner/%repo/ and https://gitlab.com/%owner/%repo/.
/// This parser keeps those rules (host must match, trailing path segments such
/// as /releases are ignored) and extends them for Codeberg, Gitea/Forgejo,
/// arbitrary Git remotes (.git, git://, ssh://, and SCP-style git@host:path),
/// optional www., http, missing scheme, and GitLab nested groups.
/// Additional forges: Gitee, Bitbucket, Azure DevOps & self-hosted Azure DevOps
/// Server, SourceForge, GNU Savannah (gnu & nongnu), Launchpad, and Ourproject.org.
library;

enum AutogenForge {
  github,
  gitlab,
  codeberg,
  gitea,
  git,
  gitee,
  bitbucket,
  azureDevops,
  sourceforge,
  savannah,
  launchpad,
  ourproject,
}

class AutogenUrlParseResult {
  const AutogenUrlParseResult({
    required this.forge,
    required this.owner,
    required this.repository,
    this.host,
    this.gitUrl,
    this.project,
  });

  final AutogenForge forge;
  final String owner;
  final String repository;

  /// Custom host (for self-hosted GitLab / Gitea / Forgejo), null for default host.
  final String? host;

  /// Optional Azure DevOps project segment (org/project/_git/repo).
  final String? project;

  /// Original remote URL for arbitrary Git tag/zip repositories.
  final String? gitUrl;

  @override
  String toString() =>
      'AutogenUrlParseResult(${forge.name}, $owner/$repository, host: $host, gitUrl: $gitUrl, project: $project)';
}

const Set<String> _githubHosts = <String>{'github.com', 'www.github.com'};
const Set<String> _codebergHosts = <String>{'codeberg.org', 'www.codeberg.org'};
const Set<String> _knownGiteaForgejoHosts = <String>{
  'code.forgejo.org',
  'git.disroot.org',
  'gitea.com',
  'www.gitea.com',
};

const Set<String> _giteeHosts = <String>{'gitee.com', 'www.gitee.com'};
const Set<String> _bitbucketHosts = <String>{
  'bitbucket.org',
  'www.bitbucket.org',
};
const Set<String> _sourceforgeHosts = <String>{
  'sourceforge.net',
  'www.sourceforge.net',
};
const Set<String> _launchpadHosts = <String>{
  'launchpad.net',
  'www.launchpad.net',
};
const Set<String> _ourprojectHosts = <String>{
  'ourproject.org',
  'www.ourproject.org',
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
    input = input.replaceFirst(
      RegExp(r'^(ssh|git)://', caseSensitive: false),
      'https://',
    );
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
  if (_githubHosts.contains(host) &&
      isExplicitSshOrGitScheme &&
      !trimmed.toLowerCase().startsWith('git://')) {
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

  if (_giteeHosts.contains(host)) {
    if (segments.length < 2) return null;
    final owner = segments[0];
    final repo = _stripGitSuffix(segments[1]);
    if (!_validSegment(owner) || !_validSegment(repo)) return null;
    return AutogenUrlParseResult(
      forge: AutogenForge.gitee,
      owner: owner,
      repository: repo,
    );
  }

  if (_bitbucketHosts.contains(host)) {
    if (segments.length < 2) return null;
    final owner = segments[0];
    final repo = _stripGitSuffix(segments[1]);
    if (!_validSegment(owner) || !_validSegment(repo)) return null;
    return AutogenUrlParseResult(
      forge: AutogenForge.bitbucket,
      owner: owner,
      repository: repo,
    );
  }

  // Azure DevOps Services & self-hosted Azure DevOps Server:
  //   https://dev.azure.com/{org}/{project}/_git/{repo}
  //   https://{host}/{collection}/{project}/_git/{repo}
  final gitMarker = segments.indexOf('_git');
  if (gitMarker >= 2 && gitMarker + 1 < segments.length) {
    final orgOrCollection = segments[gitMarker - 2];
    final project = segments[gitMarker - 1];
    final repo = _stripGitSuffix(segments[gitMarker + 1]);
    if (_validSegment(orgOrCollection) &&
        _validSegment(project) &&
        _validSegment(repo)) {
      final isCloud =
          host == 'dev.azure.com' || host.endsWith('.visualstudio.com');
      return AutogenUrlParseResult(
        forge: AutogenForge.azureDevops,
        owner: orgOrCollection,
        project: project,
        repository: repo,
        host: isCloud ? null : host,
      );
    }
  }

  if (_sourceforgeHosts.contains(host)) {
    if (segments.length >= 2 &&
        (segments[0] == 'projects' || segments[0] == 'p')) {
      final proj = segments[1];
      if (_validSegment(proj)) {
        return AutogenUrlParseResult(
          forge: AutogenForge.sourceforge,
          owner: proj,
          repository: proj,
        );
      }
    }
    return null;
  }

  if (host == 'savannah.gnu.org' ||
      host == 'savannah.nongnu.org' ||
      host == 'download.savannah.gnu.org' ||
      host == 'download.savannah.nongnu.org') {
    final group = host.contains('nongnu') ? 'nongnu' : 'gnu';
    if (segments.length >= 2 &&
        (segments[0] == 'projects' || segments[0] == 'releases')) {
      final proj = segments[1];
      if (_validSegment(proj)) {
        return AutogenUrlParseResult(
          forge: AutogenForge.savannah,
          owner: group,
          repository: proj,
        );
      }
    }
    return null;
  }

  if (_launchpadHosts.contains(host)) {
    if (segments.isNotEmpty &&
        !segments[0].startsWith('~') &&
        _validSegment(segments[0])) {
      final proj = segments[0];
      return AutogenUrlParseResult(
        forge: AutogenForge.launchpad,
        owner: proj,
        repository: proj,
      );
    }
    return null;
  }

  if (_ourprojectHosts.contains(host)) {
    if (segments.length >= 2 && segments[0] == 'projects') {
      final proj = segments[1];
      if (_validSegment(proj)) {
        return AutogenUrlParseResult(
          forge: AutogenForge.ourproject,
          owner: proj,
          repository: proj,
        );
      }
    }
    return null;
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


enum TelegramChannelKind { publicChannel, privateChannelId, inviteLink }

class TelegramChannelUrlResult {
  const TelegramChannelUrlResult({
    required this.kind,
    required this.normalized,
    required this.displayLabel,
    this.username,
    this.channelId,
    this.inviteHash,
  });

  final TelegramChannelKind kind;
  final String normalized;
  final String displayLabel;
  final String? username;
  final int? channelId;
  final String? inviteHash;

  bool get requiresMtproto => kind != TelegramChannelKind.publicChannel;
}

const Set<String> _telegramHosts = <String>{
  't.me',
  'www.t.me',
  'telegram.me',
  'www.telegram.me',
  'telegram.dog',
};

bool _isValidTelegramUsername(String value) {
  if (value.length < 4 || value.length > 64) return false;
  return RegExp(r'^[a-z0-9_]+$').hasMatch(value);
}

/// Parses Telegram Channel inputs:
/// - `@channel`
/// - `https://t.me/<channel>` / `https://t.me/s/<channel>`
/// - `https://t.me/c/<id>` / `-100<id>`
/// - `https://t.me/+<hash>` / `https://t.me/joinchat/<hash>`
TelegramChannelUrlResult? parseTelegramChannelUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;

  if (trimmed.startsWith('@')) {
    final uname = trimmed.substring(1).trim().toLowerCase();
    if (!_isValidTelegramUsername(uname)) return null;
    return TelegramChannelUrlResult(
      kind: TelegramChannelKind.publicChannel,
      normalized: 'https://t.me/$uname',
      displayLabel: '@$uname',
      username: uname,
    );
  }

  if (RegExp(r'^-100\d{5,}$').hasMatch(trimmed)) {
    final id = int.tryParse(trimmed.substring(4));
    if (id == null || id <= 0) return null;
    return TelegramChannelUrlResult(
      kind: TelegramChannelKind.privateChannelId,
      normalized: 'https://t.me/c/$id',
      displayLabel: 't.me/c/$id',
      channelId: id,
    );
  }

  var candidate = trimmed;
  if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(candidate)) {
    if (candidate.startsWith('t.me/') ||
        candidate.startsWith('telegram.me/') ||
        candidate.startsWith('www.t.me/')) {
      candidate = 'https://$candidate';
    } else {
      return null;
    }
  }
  final uri = Uri.tryParse(candidate);
  if (uri == null || !_telegramHosts.contains(uri.host.toLowerCase())) {
    return null;
  }
  final segments = uri.pathSegments
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (segments.isEmpty) return null;

  if (segments[0].startsWith('+')) {
    final hash = segments[0].substring(1);
    if (hash.isEmpty) return null;
    return TelegramChannelUrlResult(
      kind: TelegramChannelKind.inviteLink,
      normalized: 'https://t.me/+$hash',
      displayLabel: 't.me/+$hash',
      inviteHash: hash,
    );
  }
  if (segments[0] == 'joinchat' && segments.length >= 2) {
    final hash = segments[1];
    if (hash.isEmpty) return null;
    return TelegramChannelUrlResult(
      kind: TelegramChannelKind.inviteLink,
      normalized: 'https://t.me/joinchat/$hash',
      displayLabel: 't.me/joinchat/$hash',
      inviteHash: hash,
    );
  }
  if (segments[0] == 'c' && segments.length >= 2) {
    final id = int.tryParse(segments[1]);
    if (id == null || id <= 0) return null;
    return TelegramChannelUrlResult(
      kind: TelegramChannelKind.privateChannelId,
      normalized: 'https://t.me/c/$id',
      displayLabel: 't.me/c/$id',
      channelId: id,
    );
  }
  final unameRaw =
      (segments[0] == 's' && segments.length >= 2) ? segments[1] : segments[0];
  final uname = unameRaw.toLowerCase();
  if (!_isValidTelegramUsername(uname)) return null;
  return TelegramChannelUrlResult(
    kind: TelegramChannelKind.publicChannel,
    normalized: 'https://t.me/$uname',
    displayLabel: '@$uname',
    username: uname,
  );
}
