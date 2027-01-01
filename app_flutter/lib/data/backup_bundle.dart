/// Local / WebDAV backup bundles for getter user data.
///
/// A bundle is a JSON document listing getter configuration, text-state files
/// (`etc/portage/**`, `etc/permissions`, `var/lib/portage/world`,
/// `var/lib/portage/world_sets`, user hooks), and user-owned local/generated
/// repository recipes (`repo/autogen/**`, `repo/local/**`, etc.).
///
/// The native adapter uses `local.settings` exclusively, including the
/// separate node ID. Remote adapters only handle portable configuration.
///
/// Credentials and secrets live in the platform secret store, which is never
/// part of getter's config roots. When talking to a getter that supports
/// `backup.export` / `backup.restore` JSON-RPC, UpgradeAll delegates export
/// and atomic restore to getter directly (including portable `repos.conf`
/// location normalization, URL credential redaction, and ADR-0015 explicit
/// permission opt-in). Against an older remote getter (`-32601`), it falls
/// back to `config.classify`, `file.read`, and `file.write`.
library;

import 'dart:convert';

import '../l10n/app_locales.dart';

import 'getter_config_rpc.dart';
import 'getter_rpc.dart';

const String kBackupFormat = 'upgradeall-getter-backup';
const int kBackupVersion = 2;

/// Upper bound for an imported bundle (bytes of UTF-8 JSON).
const int kMaxBackupBytes = 8 * 1024 * 1024;

/// Read-only built-in defaults are never exported or restored.
const String kMakeGlobalsPath = 'usr/share/getter/make.globals.lua';

const String kPermissionsPath = 'etc/permissions';

final RegExp _repoAliasPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9._-]*$');

class BackupFile {
  const BackupFile({required this.path, required this.content});

  final String path;
  final String content;

  Map<String, Object?> toJson() => <String, Object?>{
    'path': path,
    'content': content,
  };
}

class BackupWarning {
  const BackupWarning({
    required this.code,
    required this.path,
    required this.message,
  });

  final String code;
  final String path;
  final String message;

  /// Keeps unrecognized warning shapes so a future getter's warning is not
  /// silently lost.
  static BackupWarning? fromJson(Object? raw) {
    if (raw is String) {
      return BackupWarning(code: '', path: '', message: raw);
    }
    if (raw is Map) {
      final code = raw['code'];
      final path = raw['path'];
      final message = raw['message'];
      return BackupWarning(
        code: code is String ? code : '',
        path: path is String ? path : '',
        message: message is String ? message : '',
      );
    }
    return const BackupWarning(code: '', path: '', message: '');
  }
}

/// Whitelists ONLY non-secret app UI preferences for backup/restore.
///
/// Secrets, passwords, and auth tokens are never permitted here.
Map<String, Object?> sanitizeBackupAppPreferences(Object? raw) {
  if (raw is! Map) return const <String, Object?>{};
  final out = <String, Object?>{};
  final themeMode = raw['theme_mode'];
  if (themeMode is String &&
      (themeMode == 'system' || themeMode == 'light' || themeMode == 'dark')) {
    out['theme_mode'] = themeMode;
  }
  final dynamicColor = raw['use_dynamic_color'];
  if (dynamicColor is bool) {
    out['use_dynamic_color'] = dynamicColor;
  }
  final locale = raw['locale'];
  if (locale is String) {
    if (locale.trim().toLowerCase() == 'system') {
      out['locale'] = 'system';
    } else {
      // Accept canonical codes and legacy aliases such as zh-TW, pt-BR, in.
      final parsed = parseLocalePreference(locale);
      if (parsed != null) {
        out['locale'] = encodeLocalePreference(parsed);
      }
    }
  }
  for (final key in const <String>['sidebar_width', 'library_list_width']) {
    final width = raw[key];
    if (width is num && width.isFinite && width >= 0 && width <= 10000) {
      out[key] = width.toDouble();
    }
  }
  final timeout = raw['http_timeout_seconds'];
  if (timeout is num && timeout == timeout.toInt() && timeout.toInt() >= 1) {
    out['http_timeout_seconds'] = timeout.toInt();
  }
  return Map<String, Object?>.unmodifiable(out);
}

class BackupBundle {
  const BackupBundle({
    required this.files,
    this.createdAt,
    this.version = kBackupVersion,
    this.warnings = const <BackupWarning>[],
    this.appPreferences = const <String, Object?>{},
    this.nodeIdFile,
    this.localPreview,
  });

  final BackupFile? nodeIdFile;
  // Keep the exact input Getter previewed, including CLI wrappers and whitespace.
  final ({String content, String? nodeId, int fileCount})? localPreview;
  int get fileCount =>
      localPreview?.fileCount ?? files.length + (nodeIdFile == null ? 0 : 1);

  final List<BackupFile> files;
  final String? createdAt;
  final int version;
  final List<BackupWarning> warnings;

  /// Optional non-secret app UI preferences (theme, dynamic color, language,
  /// HTTP timeout). Never contains secrets, passwords, or auth tokens.
  final Map<String, Object?> appPreferences;

  BackupBundle withAppPreferences(Map<String, Object?> prefs) => BackupBundle(
    files: files,
    createdAt: createdAt,
    version: version,
    warnings: warnings,
    nodeIdFile: nodeIdFile,
    localPreview: localPreview,
    appPreferences: sanitizeBackupAppPreferences(prefs),
  );

  Map<String, Object?> toJson() {
    final safePrefs = sanitizeBackupAppPreferences(appPreferences);
    return <String, Object?>{
      'format': kBackupFormat,
      'version': version,
      'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
      'secrets_excluded': true,
      if (safePrefs.isNotEmpty) 'app_preferences': safePrefs,
      'files': <Object?>[for (final f in files) f.toJson()],
    };
  }

  // Only the saved document includes the ID. The portable RPC uses toJson().
  String encode() => const JsonEncoder.withIndent('  ').convert({
    ...toJson(),
    if (nodeIdFile != null) 'node_id_file': nodeIdFile!.toJson(),
  });
}

/// Machine-readable reason a backup file was rejected, so the UI can show a
/// localized explanation instead of the English [BackupValidationException.message].
enum BackupValidationCode {
  empty,
  tooLarge,
  invalidJson,
  notBackup,
  wrongFormat,
  unsupportedVersion,
  noFileList,
  badEntry,
  missingFields,
  pathNotAllowed,
  duplicatePath,
  noFiles,
}

class BackupValidationException implements Exception {
  const BackupValidationException(
    this.message, {
    this.code = BackupValidationCode.notBackup,
    this.detail,
  });

  final String message;
  final BackupValidationCode code;

  /// Extra value for the message (a path or version), when relevant.
  final String? detail;

  @override
  String toString() => message;
}

/// Summary of security-relevant contents inside a [BackupBundle], used to
/// render an explicit ADR-0015 confirmation dialog before restoring.
class BackupInspection {
  const BackupInspection({
    required this.permissions,
    required this.hooksAndScripts,
    required this.localRepoFiles,
  });

  /// Permission IDs listed in `etc/permissions`.
  final List<String> permissions;

  /// Hook files and Lua scripts that can execute code in getter.
  final List<String> hooksAndScripts;

  /// User-owned repository files under `repo/**`.
  final List<String> localRepoFiles;

  bool get hasPermissions => permissions.isNotEmpty;
  bool get hasHooksOrScripts => hooksAndScripts.isNotEmpty;
  bool get hasLocalRepoFiles => localRepoFiles.isNotEmpty;
}

/// Parses `etc/permissions` lines (ignoring blank lines and `#` comments) and
/// identifies hooks / executable Lua scripts and local repo files in [bundle].
BackupInspection inspectBackupBundle(BackupBundle bundle) {
  final permissions = <String>[];
  final hooksAndScripts = <String>[];
  final localRepoFiles = <String>[];

  // Parse package.env so env/*.lua files referenced as per-package config are
  // still surfaced if they are unreferenced late hooks.
  final referencedEnvs = <String>{};
  for (final file in bundle.files) {
    if (file.path == 'etc/portage/package.env') {
      for (final rawLine in file.content.split('\n')) {
        final line = rawLine.split('#').first.trim();
        if (line.isEmpty) continue;
        final parts = line.split(RegExp(r'\s+'));
        if (parts.length > 1) {
          for (final envName in parts.skip(1)) {
            if (envName.isNotEmpty) referencedEnvs.add(envName);
          }
        }
      }
    }
  }

  for (final file in bundle.files) {
    final p = file.path;
    if (p == kPermissionsPath) {
      for (final rawLine in file.content.split('\n')) {
        final line = rawLine.split('#').first.trim();
        if (line.isNotEmpty) permissions.add(line);
      }
    }
    if (p.startsWith('repo/')) {
      localRepoFiles.add(p);
    }
    final isHookOrScript =
        p.startsWith('etc/portage/hooks/') ||
        p.startsWith('etc/portage/postsync.d/') ||
        p.startsWith('etc/portage/repo.postsync.d/') ||
        p == 'etc/portage/make.conf.lua' ||
        p.startsWith('etc/portage/make.conf.d/') ||
        (p.startsWith('repo/') && p.endsWith('.lua')) ||
        (p.startsWith('etc/portage/env/') &&
            p.endsWith('.lua') &&
            !referencedEnvs.contains(
              p.substring('etc/portage/env/'.length, p.length - 4),
            ));
    if (isHookOrScript) {
      hooksAndScripts.add(p);
    }
  }

  return BackupInspection(
    permissions: permissions,
    hooksAndScripts: hooksAndScripts,
    localRepoFiles: localRepoFiles,
  );
}

/// Mirrors getter's `validate_backup_path` roots for user data.
bool isBackupPathAllowed(String path) {
  if (path.isEmpty || path.contains('\x00') || path.contains('\\')) {
    return false;
  }
  if (path.startsWith('/') || path.endsWith('/')) return false;
  if (path.length > 1 && path[1] == ':') return false;
  final segments = path.split('/');
  for (final segment in segments) {
    if (segment.isEmpty || segment == '.' || segment == '..') return false;
  }
  if (path == kMakeGlobalsPath) return false;
  if (path.startsWith('repo/')) {
    if (segments.length < 3) return false;
    final alias = segments[1];
    if (!_repoAliasPattern.hasMatch(alias)) return false;
    for (final seg in segments.skip(2)) {
      if (seg == '.git' || seg.startsWith('.autogen-transaction-')) {
        return false;
      }
      if (seg.startsWith('.') && seg.endsWith('.tmp')) return false;
    }
    return true;
  }
  return path.startsWith('etc/portage/') ||
      path == 'etc/portage/make.conf' ||
      path == kPermissionsPath ||
      path.startsWith('var/lib/portage/');
}

/// Parses and validates a backup document. Throws
/// [BackupValidationException] with a user-facing reason.
BackupBundle parseBackupBundle(String text) => _parseBackupBundle(text, null);

void _checkSize(String text) {
  if (utf8.encode(text).length > kMaxBackupBytes) {
    throw const BackupValidationException(
      'The backup file is too large.',
      code: BackupValidationCode.tooLarge,
    );
  }
}

BackupBundle _parseBackupBundle(String text, Map<String, Object?>? preview) {
  if (text.trim().isEmpty) {
    throw const BackupValidationException(
      'The file is empty.',
      code: BackupValidationCode.empty,
    );
  }
  if (preview == null) _checkSize(text);
  Object? decoded;
  try {
    decoded = jsonDecode(text);
    if (decoded is Map && decoded['ok'] == true) {
      final data = decoded['data'];
      decoded = switch (decoded['command']) {
        'config backup' => data,
        'backup export' when data is Map => data['bundle'],
        _ => decoded,
      };
    }
  } on FormatException {
    throw const BackupValidationException(
      'The file is not a valid UpgradeAll backup (invalid JSON).',
      code: BackupValidationCode.invalidJson,
    );
  }
  if (decoded is! Map) {
    throw const BackupValidationException(
      'The file is not a valid UpgradeAll backup.',
      code: BackupValidationCode.notBackup,
    );
  }
  if (decoded['format'] != kBackupFormat) {
    throw const BackupValidationException(
      'The file is not an UpgradeAll getter backup.',
      code: BackupValidationCode.wrongFormat,
    );
  }
  final version = decoded['version'];
  if (version is! num ||
      version != version.toInt() ||
      version.toInt() < 1 ||
      version.toInt() > kBackupVersion) {
    throw BackupValidationException(
      'Unsupported backup version: $version. Update UpgradeAll and try again.',
      code: BackupValidationCode.unsupportedVersion,
      detail: '$version',
    );
  }
  final rawFiles = decoded['files'];
  if (rawFiles is! List) {
    throw const BackupValidationException(
      'The backup has no file list.',
      code: BackupValidationCode.noFileList,
    );
  }
  final files = <BackupFile>[];
  final seen = <String>{};
  for (final item in rawFiles) {
    if (item is! Map) {
      throw const BackupValidationException(
        'The backup contains a bad entry.',
        code: BackupValidationCode.badEntry,
      );
    }
    final path = item['path'];
    final content = item['content'];
    if (path is! String || content is! String) {
      throw const BackupValidationException(
        'The backup contains an entry without a path or content.',
        code: BackupValidationCode.missingFields,
      );
    }
    if (!isBackupPathAllowed(path)) {
      throw BackupValidationException(
        'The backup contains a path outside getter configuration: $path',
        code: BackupValidationCode.pathNotAllowed,
        detail: path,
      );
    }
    if (!seen.add(path)) {
      throw BackupValidationException(
        'The backup lists $path twice.',
        code: BackupValidationCode.duplicatePath,
        detail: path,
      );
    }
    files.add(BackupFile(path: path, content: content));
  }
  if (files.isEmpty && preview?['node_id'] == null) {
    throw const BackupValidationException(
      'The backup contains no files.',
      code: BackupValidationCode.noFiles,
    );
  }
  final created = preview?['created_at'] ?? decoded['created_at'];
  final prefs = sanitizeBackupAppPreferences(decoded['app_preferences']);
  return BackupBundle(
    files: files,
    createdAt: created is String ? created : null,
    version: version.toInt(),
    appPreferences: prefs,
    localPreview: preview == null
        ? null
        : (
            content: text,
            nodeId: preview['node_id'] as String?,
            fileCount: preview['file_count'] as int,
          ),
  );
}

class RestoreReport {
  const RestoreReport({
    required this.restored,
    required this.failed,
    this.skipped = const <String>[],
    this.removed = const <String>[],
    this.warnings = const <BackupWarning>[],
    this.permissionsRestored = false,
  });

  final List<String> restored;

  /// path → error message.
  final Map<String, String> failed;

  /// Paths intentionally skipped (e.g. `etc/permissions` when not confirmed).
  final List<String> skipped;

  /// Extra config paths removed when explicit Replace mode was enabled.
  final List<String> removed;

  final List<BackupWarning> warnings;

  final bool permissionsRestored;

  bool get ok => failed.isEmpty;
}

/// Builds and restores backup bundles through getter JSON-RPC.
class GetterBackupService {
  const GetterBackupService(this.rpc);

  final GetterRpcClient rpc;

  GetterConfigRpcClient get _config => GetterConfigRpcClient(rpc);

  Future<BackupBundle> previewBundle(String content) async {
    final client = rpc;
    if (client is! LocalGetterRpcClient) return parseBackupBundle(content);
    _checkSize(content);
    final preview = await client.localSettings('restore_backup', {
      'content': content,
      'confirm': false,
      'restore_id': false,
    });
    return _parseBackupBundle(content, preview);
  }

  /// Exports existing, non-symlink, user-owned config and local repo files.
  ///
  /// Uses getter's `backup.export` RPC when available, falling back to
  /// `config.classify` + `file.read` against older remote getters.
  Future<BackupBundle> exportBundle() async {
    final client = rpc;
    if (client is LocalGetterRpcClient) {
      final raw = await client.localSettings('backup');
      final id = raw['node_id_file'] as Map;
      return BackupBundle(
        version: raw['version'] as int,
        createdAt: raw['created_at'] as String?,
        files: [
          for (final file in raw['files'] as List)
            BackupFile(
              path: file['path'] as String,
              content: file['content'] as String,
            ),
        ],
        nodeIdFile: BackupFile(
          path: id['path'] as String,
          content: id['content'] as String,
        ),
        warnings: [
          if (raw['warnings'] is List)
            for (final item in raw['warnings'] as List)
              ?BackupWarning.fromJson(item),
        ],
      );
    }
    try {
      final result = await rpc.jsonRpcMap('backup.export');
      final rawBundle = result['bundle'];
      if (rawBundle is Map) {
        final rawFiles = rawBundle['files'];
        final files = <BackupFile>[];
        if (rawFiles is List) {
          for (final item in rawFiles) {
            if (item is Map &&
                item['path'] is String &&
                isBackupPathAllowed(item['path'] as String) &&
                item['content'] is String) {
              files.add(
                BackupFile(
                  path: item['path'] as String,
                  content: item['content'] as String,
                ),
              );
            }
          }
        }
        files.sort((a, b) => a.path.compareTo(b.path));
        final warnings = <BackupWarning>[];
        final rawWarnings = result['warnings'];
        if (rawWarnings is List) {
          for (final item in rawWarnings) {
            final parsed = BackupWarning.fromJson(item);
            if (parsed != null) warnings.add(parsed);
          }
        }
        final rawVersion = rawBundle['version'];
        return BackupBundle(
          files: files,
          createdAt: rawBundle['created_at'] is String
              ? rawBundle['created_at'] as String
              : null,
          version: rawVersion is num ? rawVersion.toInt() : kBackupVersion,
          warnings: warnings,
        );
      }
    } on GetterRpcException catch (error) {
      if (error.code != -32601) rethrow;
    }

    // Legacy fallback for older remote getters without backup.export.
    final classified = await _config.configClassify();
    final files = <BackupFile>[];
    for (final entry in classified.files) {
      if (!entry.exists || entry.isDirectory) continue;
      if (entry.path == kMakeGlobalsPath) continue;
      if (!isBackupPathAllowed(entry.path)) continue;
      if (entry.reasons.any((r) => r.messageI18n.contains('symlink'))) continue;
      final read = await _config.fileRead(entry.path);
      if (!read.exists) continue;
      files.add(BackupFile(path: entry.path, content: read.bytes));
    }
    files.sort((a, b) => a.path.compareTo(b.path));
    return BackupBundle(files: files, version: 1);
  }

  /// Orders files so referenced definitions (such as `package.env` and
  /// `sets/*`) are written before files that depend on them (`env/*.lua` and
  /// `world_sets`).
  static int _restoreOrderRank(String path) {
    if (path == 'etc/portage/package.env') return 0;
    if (path.startsWith('etc/portage/sets/')) return 1;
    if (path.startsWith('etc/portage/env/')) return 3;
    if (path == 'var/lib/portage/world_sets') return 4;
    return 2;
  }

  /// Restores [bundle] into getter.
  ///
  /// Uses getter's atomic `backup.restore` RPC when available. Set
  /// [restorePermissions] to `true` only after the user has explicitly
  /// confirmed the permission grants in `etc/permissions` (ADR-0015).
  /// Falls back to `file.read` / `file.write` against older remote getters.
  Future<RestoreReport> restoreBundle(
    BackupBundle bundle, {
    bool restoreId = false,
    bool restorePermissions = false,
    bool replace = false,
  }) async {
    final client = rpc;
    try {
      final Map<String, Object?> result;
      if (client is LocalGetterRpcClient) {
        final preview = bundle.localPreview;
        if (preview == null) {
          throw StateError('Local restore requires a Getter preview.');
        }
        result = await client.localSettings('restore_backup', {
          'content': preview.content,
          'confirm': true,
          'restore_id': restoreId,
          'restore_permissions': restorePermissions,
          'replace': replace,
        });
      } else {
        result = await client.jsonRpcMap('backup.restore', <String, Object?>{
          'bundle': bundle.toJson(),
          'restore_permissions': restorePermissions,
          if (replace) 'replace': true,
        });
      }
      final restored = <String>[
        if (result['restored'] is List)
          for (final item in result['restored'] as List)
            if (item is String) item,
      ];
      final skipped = <String>[
        if (result['skipped'] is List)
          for (final item in result['skipped'] as List)
            if (item is String) item,
      ];
      final removed = <String>[
        if (result['removed'] is List)
          for (final item in result['removed'] as List)
            if (item is String) item,
      ];
      final warnings = <BackupWarning>[
        if (result['warnings'] is List)
          for (final item in result['warnings'] as List)
            ?BackupWarning.fromJson(item),
      ];
      return RestoreReport(
        restored: restored,
        failed: result['failed'] is Map
            ? Map<String, String>.from(result['failed'] as Map)
            : const <String, String>{},
        skipped: skipped,
        removed: removed,
        warnings: warnings,
        permissionsRestored: result['permissions_restored'] == true,
      );
    } on GetterRpcException catch (error) {
      if (client is LocalGetterRpcClient || error.code != -32601) {
        return RestoreReport(
          restored: const <String>[],
          failed: <String, String>{'backup': error.message},
        );
      }
    }

    // Legacy fallback for older remote getters without backup.restore.
    final restored = <String>[];
    final skipped = <String>[];
    final failed = <String, String>{};
    var permissionsRestored = false;
    final ordered = List<BackupFile>.of(bundle.files)
      ..sort((a, b) {
        final rankDiff = _restoreOrderRank(
          a.path,
        ).compareTo(_restoreOrderRank(b.path));
        return rankDiff != 0 ? rankDiff : a.path.compareTo(b.path);
      });
    for (final file in ordered) {
      if (file.path.startsWith('repo/')) {
        failed[file.path] =
            'remote getter does not support restoring local repository recipes';
        continue;
      }
      if (file.path == kPermissionsPath && !restorePermissions) {
        skipped.add(file.path);
        continue;
      }
      try {
        final current = await _config.fileRead(file.path);
        if (current.readonly) {
          failed[file.path] = 'read-only file';
          continue;
        }
        if (current.exists && current.bytes == file.content) {
          restored.add(file.path);
          if (file.path == kPermissionsPath) permissionsRestored = true;
          continue;
        }
        await _config.fileWrite(
          path: file.path,
          bytes: file.content,
          baseHash: current.baseHash,
        );
        restored.add(file.path);
        if (file.path == kPermissionsPath) permissionsRestored = true;
      } on GetterRpcException catch (error) {
        failed[file.path] = error.message;
      } catch (error) {
        failed[file.path] = error.toString();
      }
    }
    return RestoreReport(
      restored: restored,
      failed: failed,
      skipped: skipped,
      permissionsRestored: permissionsRestored,
    );
  }
}

String backupSuggestedName([DateTime? now]) {
  final t = (now ?? DateTime.now()).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return 'UpgradeAll_${t.year}-${two(t.month)}-${two(t.day)}_'
      '${two(t.hour)}-${two(t.minute)}.json';
}
