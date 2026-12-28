import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';

/// Turns getter / bridge failures into plain-language text for end users.
///
/// Raw bridge strings look like `repository.error: Getter repository operation
/// failed` followed by a technical detail and an absolute path. Users should
/// never see the internal `*.error` code prefixes, so this helper drops them
/// and rewrites known failures (an unsynced repository, a missing system
/// `git`, network/TLS trouble) into localized sentences.
String describeUserFacingError(Object error, AppLocalizations l10n) {
  if (error is GetterBridgeException) {
    return describeGetterError(error.error, l10n);
  }
  if (error is GetterError) {
    return describeGetterError(error, l10n);
  }
  return describeRawErrorText(error.toString(), l10n);
}

String describeGetterError(GetterError error, AppLocalizations l10n) {
  final detail = error.detail?.trim() ?? '';
  final combined = <String>[
    error.code,
    error.message,
    if (detail.isNotEmpty) detail,
  ].join('\n');
  final known = _knownFailure(combined, l10n);
  if (known != null) return known;
  final body = detail.isNotEmpty ? detail : error.message;
  final cleaned = stripInternalErrorPrefixes(body);
  if (cleaned.isEmpty) return l10n.errorGeneric;
  return cleaned;
}

/// Cleans a free-form error string (for example `'$error'` from a catch).
String describeRawErrorText(String raw, AppLocalizations l10n) {
  final known = _knownFailure(raw, l10n);
  if (known != null) return known;
  final cleaned = stripInternalErrorPrefixes(raw);
  return cleaned.isEmpty ? l10n.errorGeneric : cleaned;
}

final RegExp _bridgePrefix = RegExp(
  r'^GetterBridgeException(?: \(exit \d+\))?:\s*',
);
final RegExp _codePrefix = RegExp(r'^[a-z][a-z0-9_]*(?:\.[a-z0-9_]+)+\s*:\s*');
final RegExp _operationFailed = RegExp(
  r'^Getter [A-Za-z0-9 _-]+ (?:operation|check) failed\s*(?:\||:)?\s*',
);

/// Removes internal prefixes such as `autogen.error:`, `repository.error:` and
/// `GetterBridgeException: ...` from [text], including at the start of later
/// lines.
String stripInternalErrorPrefixes(String text) {
  final lines = text.trim().split('\n');
  final out = <String>[];
  for (var line in lines) {
    line = line.trim();
    var previous = '';
    while (previous != line) {
      previous = line;
      line = line.replaceFirst(_bridgePrefix, '');
      line = line.replaceFirst(_codePrefix, '');
      line = line.replaceFirst(_operationFailed, '');
    }
    if (line.isNotEmpty) out.add(line);
  }
  return out.join('\n');
}

final RegExp _missingPackagesDir = RegExp(
  r'failed to read packages directory\s+(\S+)',
);
final RegExp _repoFromPath = RegExp(r'/repo/([^/\s]+)/');

String? _knownFailure(String text, AppLocalizations l10n) {
  final missing = _missingPackagesDir.firstMatch(text);
  if (missing != null &&
      (text.contains('No such file or directory') ||
          text.contains('os error 2') ||
          text.contains('not found'))) {
    final repo = _repoFromPath.firstMatch(missing.group(1)!)?.group(1);
    return repo == null
        ? l10n.errorRepositoryNotSyncedUnknown
        : l10n.errorRepositoryNotSynced(repo);
  }
  if (text.contains('failed to spawn git')) {
    return l10n.errorRepoSyncGitUnavailable;
  }
  final lower = text.toLowerCase();
  if (lower.contains('tls') ||
      lower.contains('close_notify') ||
      lower.contains('certificate') ||
      lower.contains('timeout') ||
      lower.contains('connection refused') ||
      lower.contains('transport failed')) {
    return l10n.errorNetworkFailed;
  }
  return null;
}
