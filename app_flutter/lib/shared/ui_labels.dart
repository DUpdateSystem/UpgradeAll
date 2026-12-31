import '../getter_adapter.dart';
import 'package_display.dart';
import 'permission_required.dart';
import 'user_facing_error.dart';
import '../data/backup_bundle.dart';
import '../l10n/gen/app_localizations.dart';

/// Plain-language labels for internal identifiers shown in the UI.
///
/// Every helper falls back to readable text (never a raw dotted/underscored
/// id) when an identifier is unknown or user-defined.

final RegExp _idLike = RegExp(r'^[A-Za-z0-9_.:\-/]+$');

/// Turns `config.some_thing` / `pkg_setup` into `some thing` / `pkg setup`.
String humanizeIdentifier(String id) {
  var text = id.trim();
  final dot = text.indexOf('.');
  if (dot > 0 && !text.contains(' ')) {
    text = text.substring(dot + 1);
  }
  text = text
      .replaceAll(RegExp(r'[._\-/:]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return text.isEmpty ? id : text;
}

bool looksLikeIdentifier(String text) =>
    text.isNotEmpty && _idLike.hasMatch(text) && !text.contains(' ');

/// Human title for a configuration file, based on its kind and path.
String configFileTitle(
  AppLocalizations l10n, {
  required String path,
  String kind = '',
}) {
  final k = _configKindOf(path, kind);
  if (k == 'set') {
    final name = path.contains('sets/')
        ? path.substring(path.indexOf('sets/') + 'sets/'.length)
        : path;
    return l10n.configFileSet(name);
  }
  return switch (k) {
    'make.conf' => l10n.configFileMakeConf,
    'make.globals' => l10n.configFileMakeGlobals,
    'make.defaults' => l10n.configFileMakeDefaults,
    'env' => l10n.configFileEnv,
    'bashrc' => l10n.configFileBashrc,
    'env_hook' => l10n.configFileEnvHook,
    'postsync' => l10n.configFilePostsync,
    'repo.postsync' => l10n.configFileRepoPostsync,
    'patch' => l10n.configFilePatch,
    'package.mask' => l10n.configFilePackageMask,
    'package.unmask' => l10n.configFilePackageUnmask,
    'package.accept_keywords' => l10n.configFileAcceptKeywords,
    'package.use' => l10n.configFilePackageUse,
    'package.env' => l10n.configFilePackageEnv,
    'package.license' => l10n.configFilePackageLicense,
    'mirrors' => l10n.configFileMirrors,
    'world' => l10n.configWorld,
    'world_sets' => l10n.configWorldSets,
    'repos.conf' => l10n.configFileReposConf,
    'permissions' => l10n.configFilePermissions,
    _ => _fallbackFileTitle(l10n, path),
  };
}

/// Short description of what a configuration file controls.
String? configFileDescription(
  AppLocalizations l10n, {
  required String path,
  String kind = '',
}) {
  final k = _configKindOf(path, kind);
  return switch (k) {
    'make.conf' => l10n.configFileMakeConfBody,
    'make.globals' => l10n.configFileMakeGlobalsBody,
    'make.defaults' => l10n.configFileMakeDefaultsBody,
    'env' => l10n.configFileEnvBody,
    'bashrc' => l10n.configFileBashrcBody,
    'env_hook' => l10n.configFileEnvHookBody,
    'postsync' => l10n.configFilePostsyncBody,
    'repo.postsync' => l10n.configFileRepoPostsyncBody,
    'patch' => l10n.configFilePatchBody,
    'package.mask' => l10n.configFilePackageMaskBody,
    'package.unmask' => l10n.configFilePackageUnmaskBody,
    'package.accept_keywords' => l10n.configFileAcceptKeywordsBody,
    'package.use' => l10n.configFilePackageUseBody,
    'package.env' => l10n.configFilePackageEnvBody,
    'package.license' => l10n.configFilePackageLicenseBody,
    'mirrors' => l10n.configFileMirrorsBody,
    'world' => l10n.configFileWorldBody,
    'world_sets' => l10n.configFileWorldSetsBody,
    'set' => l10n.configFileSetBody,
    'repos.conf' => l10n.configFileReposConfBody,
    'permissions' => l10n.configFilePermissionsBody,
    _ => null,
  };
}

String _fallbackFileTitle(AppLocalizations l10n, String path) {
  final segments = path.split('/').where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return l10n.configFileOther;
  final last = segments.last.replaceFirst(RegExp(r'^\.'), '');
  final readable = humanizeIdentifier(last);
  return readable.isEmpty ? l10n.configFileOther : readable;
}

String _configKindOf(String path, String kind) {
  if (kind.isNotEmpty && kind != 'unknown') return kind;
  var p = path;
  if (p.startsWith('etc/portage/')) p = p.substring('etc/portage/'.length);
  if (p == 'var/lib/portage/world') return 'world';
  if (p == 'var/lib/portage/world_sets') return 'world_sets';
  if (p == 'etc/permissions') return 'permissions';
  if (p == 'make.conf.lua' || p == 'make.conf') return 'make.conf';
  if (p.startsWith('sets/')) return 'set';
  if (p.startsWith('package.mask')) return 'package.mask';
  if (p.startsWith('package.unmask')) return 'package.unmask';
  if (p.startsWith('package.accept_keywords')) return 'package.accept_keywords';
  if (p.startsWith('package.use')) return 'package.use';
  if (p.startsWith('package.env')) return 'package.env';
  if (p.startsWith('package.license')) return 'package.license';
  if (p.startsWith('bashrc')) return 'bashrc';
  if (p.startsWith('env.d') || p.startsWith('env/')) return 'env_hook';
  if (p.startsWith('postsync.d')) return 'postsync';
  if (p.startsWith('repo.postsync.d')) return 'repo.postsync';
  if (p.startsWith('patches')) return 'patch';
  if (p.startsWith('repos.conf')) return 'repos.conf';
  return kind;
}

/// Label for an update channel token (`stable`, `~beta`, ...).
String configKeywordLabel(AppLocalizations l10n, String token) =>
    switch (token) {
      'stable' => l10n.configKeywordStable,
      '~beta' || 'beta' => l10n.configKeywordBeta,
      '~prerelease' || 'prerelease' => l10n.configKeywordPrerelease,
      '**' => l10n.configKeywordAll,
      _ => token.startsWith('~') ? token.substring(1) : token,
    };

/// Label for a FEATURES token.
String configFeatureLabel(AppLocalizations l10n, String token) =>
    switch (token) {
      'userpriv' => l10n.configFeatureUserpriv,
      'test' => l10n.configFeatureTest,
      'unknown-features-warn' => l10n.configFeatureUnknownWarn,
      _ => humanizeIdentifier(token),
    };

/// Label for a hook phase (`pkg_pretend`, `postsync`, ...).
String hookPhaseLabel(AppLocalizations l10n, String phase) {
  var p = phase;
  for (final prefix in const <String>['pre_', 'post_']) {
    if (p.startsWith(prefix)) p = p.substring(prefix.length);
  }
  return switch (p) {
    'pkg_pretend' => l10n.hookPhasePkgPretend,
    'pkg_setup' => l10n.hookPhasePkgSetup,
    'pkg_nofetch' => l10n.hookPhasePkgNofetch,
    'src_unpack' => l10n.hookPhaseSrcUnpack,
    'src_prepare' => l10n.hookPhaseSrcPrepare,
    'src_install' => l10n.hookPhaseSrcInstall,
    'pkg_preinst' => l10n.hookPhasePkgPreinst,
    'pkg_postinst' => l10n.hookPhasePkgPostinst,
    'postsync' => l10n.hookPhasePostsync,
    'repo_postsync' => l10n.hookPhaseRepoPostsync,
    _ => humanizeIdentifier(phase),
  };
}

/// Translates getter's configuration message/description keys
/// (`config.syntax_error`, ...) into plain language. Text that is already a
/// sentence is returned unchanged; unknown ids become a generic explanation.
String configMessageLabel(AppLocalizations l10n, String message) {
  final key = message.trim();
  final mapped = switch (key) {
    'config.accept_keywords.description' =>
      l10n.cfgMsgConfigAcceptKeywordsDescription,
    'config.accept_license.description' =>
      l10n.cfgMsgConfigAcceptLicenseDescription,
    'config.distdir.description' => l10n.cfgMsgConfigDistdirDescription,
    'config.emerge_default_opts.description' =>
      l10n.cfgMsgConfigEmergeDefaultOptsDescription,
    'config.features.description' => l10n.cfgMsgConfigFeaturesDescription,
    'config.features.test.description' =>
      l10n.cfgMsgConfigFeaturesTestDescription,
    'config.features.unknown_features_warn.description' =>
      l10n.cfgMsgConfigFeaturesUnknownFeaturesWarnDescription,
    'config.features.userpriv.description' =>
      l10n.cfgMsgConfigFeaturesUserprivDescription,
    'config.gentoo_mirrors.description' =>
      l10n.cfgMsgConfigGentooMirrorsDescription,
    'config.makeopts.description' => l10n.cfgMsgConfigMakeoptsDescription,
    'config.notes.description' => l10n.cfgMsgConfigNotesDescription,
    'config.portage_logdir.description' =>
      l10n.cfgMsgConfigPortageLogdirDescription,
    'config.portage_tmpdir.description' =>
      l10n.cfgMsgConfigPortageTmpdirDescription,
    'config.repos_conf.priority.description' =>
      l10n.cfgMsgConfigReposConfPriorityDescription,
    'config.repos_conf.sync_hooks_only_on_change.description' =>
      l10n.cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription,
    'config.tags.description' => l10n.cfgMsgConfigTagsDescription,
    'config.use.description' => l10n.cfgMsgConfigUseDescription,
    'config.use_order.description' => l10n.cfgMsgConfigUseOrderDescription,
    'hook.api.eapply_user.description' =>
      l10n.cfgMsgHookApiEapplyUserDescription,
    'hook.api.getter_builtin.description' =>
      l10n.cfgMsgHookApiGetterBuiltinDescription,
    'hook.ctx.abort.description' => l10n.cfgMsgHookCtxAbortDescription,
    'hook.ctx.host_http_get.description' =>
      l10n.cfgMsgHookCtxHostHttpGetDescription,
    'hook.ctx.log.description' => l10n.cfgMsgHookCtxLogDescription,
    'hook.ctx.work_dir.description' => l10n.cfgMsgHookCtxWorkDirDescription,
    'hook.disabled_marker.description' =>
      l10n.cfgMsgHookDisabledMarkerDescription,
    'world.pin_version.description' => l10n.cfgMsgWorldPinVersionDescription,
    'config.download_auto_retry_max_attempts.description' =>
      l10n.cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription,
    'config.download_resume.description' =>
      l10n.cfgMsgConfigDownloadResumeDescription,
    'config.download_retry_backoff_ms.description' =>
      l10n.cfgMsgConfigDownloadRetryBackoffMsDescription,
    'config.fetchcommand.description' =>
      l10n.cfgMsgConfigFetchcommandDescription,
    'config.resumecommand.description' =>
      l10n.cfgMsgConfigResumecommandDescription,
    'config.http_proxy.description' => l10n.cfgMsgConfigHttpProxyDescription,
    'config.https_proxy.description' => l10n.cfgMsgConfigHttpsProxyDescription,
    'config.mirrors.description' => l10n.cfgMsgConfigMirrorsDescription,
    'config.package_accept_keywords.description' =>
      l10n.cfgMsgConfigPackageAcceptKeywordsDescription,
    'config.package_env.description' => l10n.cfgMsgConfigPackageEnvDescription,
    'config.package_license.description' =>
      l10n.cfgMsgConfigPackageLicenseDescription,
    'config.package_mask.description' =>
      l10n.cfgMsgConfigPackageMaskDescription,
    'config.package_unmask.description' =>
      l10n.cfgMsgConfigPackageUnmaskDescription,
    'config.package_use.description' => l10n.cfgMsgConfigPackageUseDescription,
    'config.permissions.description' => l10n.cfgMsgConfigPermissionsDescription,
    'config.repos_conf.description' => l10n.cfgMsgConfigReposConfDescription,
    'config.repos_conf.advanced_attributes_note' =>
      l10n.cfgMsgConfigReposConfAdvancedAttributesNote,
    'config.repos_conf.boolean.description' =>
      l10n.cfgMsgConfigReposConfBooleanDescription,
    'config.sets.description' => l10n.cfgMsgConfigSetsDescription,
    'config.world.description' => l10n.cfgMsgConfigWorldDescription,
    'config.world_sets.description' => l10n.cfgMsgConfigWorldSetsDescription,
    'config.advanced' => l10n.cfgMsgConfigAdvanced,
    'config.advanced_member' => l10n.cfgMsgConfigAdvancedMember,
    'config.always_advanced_hook' => l10n.cfgMsgConfigAlwaysAdvancedHook,
    'config.always_advanced_patch' => l10n.cfgMsgConfigAlwaysAdvancedPatch,
    'config.conflict' => l10n.cfgMsgConfigConflict,
    'config.feature_unknown' => l10n.cfgMsgConfigFeatureUnknown,
    'config.feature_userpriv_forced' => l10n.cfgMsgConfigFeatureUserprivForced,
    'config.features.userpriv_locked' =>
      l10n.cfgMsgConfigFeaturesUserprivLocked,
    'config.format_verification_failed' =>
      l10n.cfgMsgConfigFormatVerificationFailed,
    'config.invalid' => l10n.cfgMsgConfigInvalid,
    'config.invalid_makeopts' => l10n.cfgMsgConfigInvalidMakeopts,
    'config.invalid_params' => l10n.cfgMsgConfigInvalidParams,
    'config.invalid_path' => l10n.cfgMsgConfigInvalidPath,
    'config.invalid_value_type' => l10n.cfgMsgConfigInvalidValueType,
    'config.io_error' => l10n.cfgMsgConfigIoError,
    'config.lua_disabled' => l10n.cfgMsgConfigLuaDisabled,
    'config.makeopts.no_truncate' => l10n.cfgMsgConfigMakeoptsNoTruncate,
    'config.missing_package_env' => l10n.cfgMsgConfigMissingPackageEnv,
    'config.package_env_unreadable' => l10n.cfgMsgConfigPackageEnvUnreadable,
    'config.parse_error' => l10n.cfgMsgConfigParseError,
    'config.readonly_file' => l10n.cfgMsgConfigReadonlyFile,
    'config.readonly_variable' => l10n.cfgMsgConfigReadonlyVariable,
    'config.symlink_rejected' => l10n.cfgMsgConfigSymlinkRejected,
    'config.syntax_error' => l10n.cfgMsgConfigSyntaxError,
    'config.text_state_invalid' => l10n.cfgMsgConfigTextStateInvalid,
    'config.unexpected_assignment' => l10n.cfgMsgConfigUnexpectedAssignment,
    'config.unexpected_expression' => l10n.cfgMsgConfigUnexpectedExpression,
    'config.unexpected_file_kind' => l10n.cfgMsgConfigUnexpectedFileKind,
    'config.unexpected_semicolon' => l10n.cfgMsgConfigUnexpectedSemicolon,
    'config.unexpected_statement' => l10n.cfgMsgConfigUnexpectedStatement,
    'config.unexpected_target' => l10n.cfgMsgConfigUnexpectedTarget,
    'config.unknown_repos_conf_attribute' =>
      l10n.cfgMsgConfigUnknownReposConfAttribute,
    'config.unknown_variable' => l10n.cfgMsgConfigUnknownVariable,
    'config.unsupported_path' => l10n.cfgMsgConfigUnsupportedPath,
    _ => null,
  };
  if (mapped != null) return mapped;
  if (looksLikeIdentifier(key) && key.contains('.')) {
    return l10n.configMessageUnknown;
  }
  return message;
}

String diagnosticSeverityLabel(AppLocalizations l10n, String severity) =>
    switch (severity.toLowerCase()) {
      'error' => l10n.diagSeverityError,
      'warning' || 'warn' => l10n.diagSeverityWarning,
      _ => l10n.diagSeverityInfo,
    };

/// The part of a diagnostic before any Lua or Dart stack trace.
String diagnosticWithoutTraceback(String message) {
  final match = RegExp(
    r'(?:^|\s)stack traceback:|(?:^|\n)\s*(?:stack trace:|#0\s+\S)',
    caseSensitive: false,
  ).firstMatch(message);
  return (match == null ? message : message.substring(0, match.start)).trim();
}

final RegExp _luaError = RegExp(
  r'^(?:(?:provider-backed )?package evaluation failed:\s*)?'
  r'Lua (?:runtime|syntax) error in .+?\.lua(?::\d+)?:\s*(.*)$',
  caseSensitive: false,
);

/// True when the diagnostic text itself is an internal dump. Ordinary
/// explanations that merely mention a file path or the word "exception" are
/// still useful and stay visible.
bool looksLikeInternalError(String message) {
  final summary = diagnosticWithoutTraceback(message);
  if (summary.isEmpty) return message.trim().isNotEmpty;
  if (_luaError.hasMatch(summary)) return true;
  if (RegExp(
    r'^package evaluation failed:',
    caseSensitive: false,
  ).hasMatch(summary)) {
    return true;
  }
  if (RegExp(
    r'''^(?:[A-Za-z_][\w.]*Exception(?:\([^)]*\))?|Exception|thread '[^']*' panicked at)''',
  ).hasMatch(summary)) {
    return true;
  }
  return RegExp(r'^builtin/.+\.lua:\d+').hasMatch(summary);
}

/// Plain summary of a diagnostic, with stack traces removed. Lua errors keep
/// their underlying cause when that cause is itself readable.
String diagnosticPlainSummary(AppLocalizations l10n, String message) {
  final summary = diagnosticWithoutTraceback(message);
  final lua = _luaError.firstMatch(summary);
  if (lua != null) {
    final cause = lua.group(1)!.trim();
    if (cause.isEmpty ||
        cause.toLowerCase().contains('provider cache') ||
        looksLikeIdentifier(cause) ||
        RegExp(r'(^|\s)/(data|storage|home|var|tmp)/').hasMatch(cause)) {
      return l10n.diagGeneric;
    }
    final english = l10n.localeName.startsWith('en');
    final chinese = l10n.localeName.startsWith('zh');
    final hasHan = RegExp(r'[\u4e00-\u9fff]').hasMatch(cause);
    if (english || (chinese && hasHan)) return cause;
    return l10n.diagGeneric;
  }
  if (looksLikeInternalError(message)) return l10n.diagGeneric;
  return summary;
}

/// A cache-only miss before the first online check is a normal state.
bool isNotCheckedDiagnostic(GetterDiagnostic d) =>
    d.code == 'startup.provider_cache_miss';

/// Diagnostics that indicate a problem with [app]. A cache-only miss is
/// informational. Older getter versions also reported a missing inventory
/// item for apps that are simply not installed.
List<GetterDiagnostic> appProblemDiagnostics(AppSummary app) => app.diagnostics
    .where(
      (d) =>
          !isNotCheckedDiagnostic(d) &&
          !(app.updateStatus == 'not_installed' &&
              d.code == 'startup.installed_inventory_missing'),
    )
    .toList(growable: false);

/// True when every diagnostic is informational and the app has not been
/// checked yet.
bool isAppNotCheckedYet(AppSummary app) =>
    app.diagnostics.any(isNotCheckedDiagnostic) &&
    appProblemDiagnostics(app).isEmpty;

/// Plain explanation for an app diagnostic shown on the detail page.
String appDiagnosticText(
  AppLocalizations l10n, {
  required String code,
  required String message,
}) {
  final c = code.toLowerCase();
  if (c.startsWith('getter.permission_required') ||
      c.startsWith('permission_required')) {
    if (c.contains('network')) return l10n.diagPermissionNetwork;
    return l10n.diagPermissionGeneric;
  }
  if (c == 'download.integrity_failed') {
    return l10n.diagDownloadIntegrityFailed;
  }
  if (c == 'startup.provider_cache_miss' ||
      message.toLowerCase().contains('cache-only miss')) {
    // Nothing cached yet because the app has not been checked online.
    return l10n.diagNotCheckedYet;
  }
  if (c.contains('not_found') || c.contains('404')) {
    return l10n.diagSourceNotFound;
  }
  if (c.contains('http')) return l10n.diagSourceHttpError;
  final lowerMessage = message.toLowerCase();
  if (lowerMessage.contains('free_network') ||
      lowerMessage.contains('network access') ||
      lowerMessage.contains('permission_required')) {
    return l10n.diagPermissionNetwork;
  }
  if (looksLikeInternalError(message)) {
    return diagnosticPlainSummary(l10n, message);
  }
  final summary = diagnosticWithoutTraceback(message);
  if (summary.isNotEmpty && !looksLikeIdentifier(summary)) {
    final english = l10n.localeName.startsWith('en');
    final chinese = l10n.localeName.startsWith('zh');
    final hasHan = RegExp(r'[\u4e00-\u9fff]').hasMatch(message);
    if (english || (chinese && hasHan)) return summary;
  }
  return l10n.diagGeneric;
}

/// Release channel badge label.
String releaseChannelLabel(AppLocalizations l10n, String channel) =>
    switch (channel.toLowerCase()) {
      'stable' => l10n.channelStable,
      'beta' || '~beta' => l10n.channelBeta,
      'prerelease' || '~prerelease' || 'preview' => l10n.channelPrerelease,
      _ => channel,
    };

String advisorySeverityLabel(AppLocalizations l10n, String severity) =>
    switch (severity.toLowerCase()) {
      'critical' => l10n.severityCritical,
      'high' => l10n.severityHigh,
      'medium' || 'moderate' => l10n.severityMedium,
      'low' => l10n.severityLow,
      _ => severity,
    };

/// Localized reason for an invalid backup file.
String backupValidationText(
  AppLocalizations l10n,
  BackupValidationException error,
) => switch (error.code) {
  BackupValidationCode.empty => l10n.backupInvalidEmpty,
  BackupValidationCode.tooLarge => l10n.backupInvalidTooLarge,
  BackupValidationCode.invalidJson => l10n.backupInvalidJson,
  BackupValidationCode.notBackup => l10n.backupInvalidFormat,
  BackupValidationCode.wrongFormat => l10n.backupInvalidNotBackup,
  BackupValidationCode.unsupportedVersion => l10n.backupInvalidVersion(
    error.detail ?? '',
  ),
  BackupValidationCode.noFileList => l10n.backupInvalidNoFiles,
  BackupValidationCode.badEntry => l10n.backupInvalidBadEntry,
  BackupValidationCode.missingFields => l10n.backupInvalidEntryFields,
  BackupValidationCode.pathNotAllowed => l10n.backupInvalidPath(
    error.detail ?? '',
  ),
  BackupValidationCode.duplicatePath => l10n.backupInvalidDuplicate(
    error.detail ?? '',
  ),
  BackupValidationCode.noFiles => l10n.backupInvalidEmptyFiles,
};

/// Plain label for a runtime task status or phase category.
String taskStatusLabel(AppLocalizations l10n, String status) =>
    switch (status) {
      'queued' || 'pending' => l10n.queued,
      'running' || 'downloading' || 'download' => l10n.downloading,
      'checking' => l10n.checking,
      'installing' || 'install' => l10n.installing,
      'waiting_user' || 'waiting_for_user' => l10n.waitingUser,
      'done' || 'succeeded' || 'success' || 'completed' => l10n.done,
      'failed' || 'error' => l10n.failed,
      'cancelled' || 'canceled' => l10n.cancelled,
      'paused' => l10n.pause,
      _ => humanizeIdentifier(status),
    };

/// Browser / transport failures that surface as raw JS or client errors, for
/// example `Cannot reach server: TypeError: Failed to fetch` when the Web UI
/// reloads while offline.
bool _looksLikeNetworkFailure(String text) {
  final lower = text.toLowerCase();
  const needles = <String>[
    'failed to fetch',
    'clientexception',
    'networkerror',
    'network error',
    'err_internet_disconnected',
    'err_network',
    'err_connection',
    'xmlhttprequest error',
    'socketexception',
    'connection refused',
    'connection closed',
    'cannot reach server',
  ];
  return needles.any(lower.contains);
}

String? _knownProviderOrTransportFailure(AppLocalizations l10n, String text) {
  final permissionIds = permissionRequiredIdsFromText(text);
  if (permissionIds != null && permissionIds.isNotEmpty) {
    return permissionRequiredSummary(permissionIds, l10n);
  }
  final lower = text.toLowerCase();
  if (lower.contains('provider.github.rate_limited') ||
      lower.contains('rate limit exceeded') ||
      lower.contains('rate limit') ||
      lower.contains('http 429') ||
      lower.contains('status 429') ||
      lower.contains('too many requests')) {
    return l10n.errorGithubRateLimited;
  }
  if (lower.contains('invalid proxy configuration') ||
      lower.contains('invalid proxy url')) {
    return l10n.errorInvalidProxy;
  }
  if (lower.contains('http 401') ||
      lower.contains('status 401') ||
      lower.contains('authentication is required') ||
      lower.contains('unauthorized')) {
    return l10n.errorSourceAuthRequired;
  }
  if (lower.contains('http 404') ||
      lower.contains('status 404') ||
      lower.contains('was not found')) {
    return l10n.diagSourceNotFound;
  }
  if (lower.contains('tls_extra_ca_certs') ||
      lower.contains('certificate') ||
      lower.contains('close_notify') ||
      lower.contains('platform verifier') ||
      lower.contains('rustls') ||
      RegExp(r'\btls\b').hasMatch(lower)) {
    return l10n.errorTlsFailed;
  }
  const transportNeedles = <String>[
    'timeout',
    'timed out',
    'host not found',
    'dns',
    'connection failed',
    'connection reset',
    'connection abort',
    'broken pipe',
    'unexpected eof',
    'unexpected end of file',
    'peer disconnected',
    'transport failed',
    'provider refresh failed',
  ];
  if (transportNeedles.any(lower.contains)) {
    return l10n.errorNetworkFailed;
  }
  return null;
}

/// Error detail safe to show to ordinary users.
///
/// Strips exception class prefixes and raw error codes, translates known
/// network/provider/transport failures into localized messages, and in
/// non-English locales hides remaining English-only internal text behind a
/// short fallback hint.
String userFacingDetail(AppLocalizations l10n, String raw) {
  var text = raw.trim();
  text = text.replaceFirst(RegExp(r'^GetterRpcException\([^)]*\):\s*'), '');
  text = text.replaceFirst(
    RegExp(
      r'^(Bad state|Exception|Invalid argument\(s\)|StateError|FormatException):\s*',
    ),
    '',
  );
  text = stripInternalErrorPrefixes(text);
  if (text.isEmpty) return l10n.errorDetailHidden;
  if (_looksLikeNetworkFailure(text)) return l10n.serverUnreachable;
  final known = _knownProviderOrTransportFailure(l10n, text);
  if (known != null) return known;
  final hasHan = RegExp(r'[\u4e00-\u9fff]').hasMatch(text);
  final english = l10n.localeName.startsWith('en');
  final chinese = l10n.localeName.startsWith('zh');
  if (!english && !(chinese && hasHan)) return l10n.errorDetailHidden;
  if (looksLikeIdentifier(text)) return l10n.errorDetailHidden;
  if (text.contains('Exception') || text.contains('JSON-RPC')) {
    return l10n.errorDetailHidden;
  }
  return text;
}

/// Reason an installed app was skipped during automatic generation.
String autogenSkipReason(
  AppLocalizations l10n,
  String reason,
  String? coveringRepoId,
) => switch (reason) {
  'duplicate_inventory_item' => l10n.autogenSkipDuplicate,
  'covered_by_higher_priority_repo' =>
    coveringRepoId == null || coveringRepoId.isEmpty
        ? l10n.autogenSkipCoveredUnknown
        : l10n.autogenSkipCovered(repositoryDisplayName(coveringRepoId, l10n)),
  _ => l10n.autogenSkipOther,
};

/// Capability chip on a source setup step.
String setupCapabilityLabel(AppLocalizations l10n, String capability) =>
    switch (capability) {
      'check_updates' => l10n.setupCapCheckUpdates,
      'download' => l10n.setupCapDownload,
      'download_free' => l10n.setupCapDownloadFree,
      'download_paid' => l10n.setupCapDownloadPaid,
      'version_history' => l10n.setupCapVersionHistory,
      'higher_rate_limit' => l10n.setupCapHigherRateLimit,
      'private_projects' => l10n.setupCapPrivateProjects,
      'installed_version' => l10n.setupCapInstalledVersion,
      'install_module' => l10n.setupCapInstallModule,
      _ => humanizeIdentifier(capability),
    };

/// Sign-in method badge on a source setup step.
String setupModeLabel(AppLocalizations l10n, String mode) => switch (mode) {
  'anonymous' => l10n.setupModeAnonymous,
  'account' => l10n.setupModeAccount,
  'token' => l10n.setupModeToken,
  'cookie' => l10n.setupModeCookie,
  'web_login' => l10n.setupModeWebLogin,
  'dispenser' => l10n.setupModeDispenser,
  'root' => l10n.setupModeRoot,
  'fallback' => l10n.setupModeFallback,
  _ => humanizeIdentifier(mode),
};

/// Preference name shown on a finished source setup step.
String setupPreferenceLabel(AppLocalizations l10n, String key) => switch (key) {
  'dispenser_url' => l10n.setupPrefDispenserUrl,
  _ => humanizeIdentifier(key),
};

/// Startup diagnostics that only record routine work getter did on launch,
/// such as schema migrations. They are not problems.
const Set<String> routineStartupDiagnosticCodes = <String>{
  'storage.main_migrations_applied',
  'storage.cache_migrations_applied',
  'storage.text_state_migrated',
  'storage.distdir_migrated',
};

/// Startup diagnostics worth showing under "Startup problems".
List<GetterDiagnostic> startupProblemDiagnostics(
  List<GetterDiagnostic> diagnostics,
) => diagnostics
    .where((d) => !routineStartupDiagnosticCodes.contains(d.code))
    .toList(growable: false);

/// Plain text for one startup diagnostic.
String startupDiagnosticText(AppLocalizations l10n, GetterDiagnostic d) {
  if (isNotCheckedDiagnostic(d)) return l10n.diagNotCheckedYet;
  return diagnosticPlainSummary(l10n, d.message);
}

/// The summary card subtitle carries getter's lifecycle text
/// ("Getter initialized" / "Getter already initialized"), which is an
/// internal detail. Hide it and keep real statuses such as loading or errors.
String getterLifecycleStatusText(AppLocalizations l10n, String status) {
  final s = status.trim();
  if (s == 'Getter initialized' || s == 'Getter already initialized') {
    return '';
  }
  return status;
}
