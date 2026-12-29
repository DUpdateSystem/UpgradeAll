/// Local / WebDAV backup bundles for getter user data.
///
/// A bundle is a JSON document listing getter configuration and text-state
/// files (`etc/portage/**`, `etc/permissions`, `var/lib/portage/world`,
/// `var/lib/portage/world_sets`, user hooks). Credentials and secrets live in
/// the Android Keystore secret store, which is never part of getter's config
/// roots, so they are excluded by construction. Files are read and written
/// only through getter's `config.classify`, `file.read` and `file.write`
/// JSON-RPC methods, so getter keeps validating paths and contents.
library;

import 'dart:convert';

import 'getter_config_rpc.dart';
import 'getter_rpc.dart';

const String kBackupFormat = 'upgradeall-getter-backup';
const int kBackupVersion = 1;

/// Upper bound for an imported bundle (bytes of UTF-8 JSON).
const int kMaxBackupBytes = 8 * 1024 * 1024;

/// Read-only built-in defaults are never exported or restored.
const String kMakeGlobalsPath = 'usr/share/getter/make.globals.lua';

class BackupFile {
  const BackupFile({required this.path, required this.content});

  final String path;
  final String content;

  Map<String, Object?> toJson() => <String, Object?>{
    'path': path,
    'content': content,
  };
}

class BackupBundle {
  const BackupBundle({required this.files, this.createdAt});

  final List<BackupFile> files;
  final String? createdAt;

  String encode() =>
      const JsonEncoder.withIndent('  ').convert(<String, Object?>{
        'format': kBackupFormat,
        'version': kBackupVersion,
        'created_at': createdAt ?? DateTime.now().toUtc().toIso8601String(),
        'secrets_excluded': true,
        'files': <Object?>[for (final f in files) f.toJson()],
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

/// Mirrors getter's `validate_relative_path` roots for user data.
bool isBackupPathAllowed(String path) {
  if (path.isEmpty || path.contains('\x00') || path.contains('\\')) {
    return false;
  }
  if (path.startsWith('/') || path.endsWith('/')) return false;
  if (path.length > 1 && path[1] == ':') return false;
  for (final segment in path.split('/')) {
    if (segment.isEmpty || segment == '.' || segment == '..') return false;
  }
  if (path == kMakeGlobalsPath) return false;
  return path.startsWith('etc/portage/') ||
      path == 'etc/portage/make.conf' ||
      path == 'etc/permissions' ||
      path.startsWith('var/lib/portage/');
}

/// Parses and validates a backup document. Throws
/// [BackupValidationException] with a user-facing reason.
BackupBundle parseBackupBundle(String text) {
  if (text.trim().isEmpty) {
    throw const BackupValidationException(
      'The file is empty.',
      code: BackupValidationCode.empty,
    );
  }
  if (utf8.encode(text).length > kMaxBackupBytes) {
    throw const BackupValidationException(
      'The backup file is too large.',
      code: BackupValidationCode.tooLarge,
    );
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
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
  if (files.isEmpty) {
    throw const BackupValidationException(
      'The backup contains no files.',
      code: BackupValidationCode.noFiles,
    );
  }
  final created = decoded['created_at'];
  return BackupBundle(
    files: files,
    createdAt: created is String ? created : null,
  );
}

class RestoreReport {
  const RestoreReport({required this.restored, required this.failed});

  final List<String> restored;

  /// path → error message.
  final Map<String, String> failed;

  bool get ok => failed.isEmpty;
}

/// Builds and restores backup bundles through getter JSON-RPC.
class GetterBackupService {
  const GetterBackupService(this.rpc);

  final GetterRpcClient rpc;

  GetterConfigRpcClient get _config => GetterConfigRpcClient(rpc);

  /// Exports existing, non-symlink, user-owned config files.
  Future<BackupBundle> exportBundle() async {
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
    return BackupBundle(files: files);
  }

  /// Writes every file in [bundle] with getter's optimistic `base_hash`.
  /// Files are independent: one rejected file does not stop the others.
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

  Future<RestoreReport> restoreBundle(BackupBundle bundle) async {
    final restored = <String>[];
    final failed = <String, String>{};
    final ordered = List<BackupFile>.of(bundle.files)
      ..sort((a, b) {
        final rankDiff = _restoreOrderRank(
          a.path,
        ).compareTo(_restoreOrderRank(b.path));
        return rankDiff != 0 ? rankDiff : a.path.compareTo(b.path);
      });
    for (final file in ordered) {
      try {
        final current = await _config.fileRead(file.path);
        if (current.readonly) {
          failed[file.path] = 'read-only file';
          continue;
        }
        if (current.exists && current.bytes == file.content) {
          restored.add(file.path);
          continue;
        }
        await _config.fileWrite(
          path: file.path,
          bytes: file.content,
          baseHash: current.baseHash,
        );
        restored.add(file.path);
      } on GetterRpcException catch (error) {
        failed[file.path] = error.message;
      } catch (error) {
        failed[file.path] = error.toString();
      }
    }
    return RestoreReport(restored: restored, failed: failed);
  }
}

String backupSuggestedName([DateTime? now]) {
  final t = (now ?? DateTime.now()).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return 'UpgradeAll_${t.year}-${two(t.month)}-${two(t.day)}_'
      '${two(t.hour)}-${two(t.minute)}.json';
}
