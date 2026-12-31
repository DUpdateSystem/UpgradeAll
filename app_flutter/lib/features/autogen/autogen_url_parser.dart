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
