/// Local and WebDAV use the same Getter backup. Never rebuild a restore from its preview.
library;

import 'dart:convert';

import 'getter_rpc.dart';

typedef BackupBundle = ({String content, int fileCount});
typedef BackupPreview = ({int fileCount, String? createdAt, String? nodeId});
typedef RestoreReport = ({List<String> restored, Map<String, String> failed});

class GetterBackupService {
  const GetterBackupService(this.rpc);

  final LocalGetterRpcClient rpc;

  Future<BackupBundle> exportBundle() async {
    final bundle = await rpc.localSettings('backup');
    final files = bundle['files'] as List;
    return (
      content: jsonEncode(bundle),
      fileCount: files.length + (bundle['node_id_file'] == null ? 0 : 1),
    );
  }

  Future<BackupPreview> previewBundle(String content) async {
    final preview = await rpc.localSettings('restore', {
      'content': content,
      'confirm': false,
      'restore_id': false,
    });
    return (
      fileCount: preview['file_count'] as int,
      createdAt: preview['created_at'] as String?,
      nodeId: preview['node_id'] as String?,
    );
  }

  Future<RestoreReport> restoreBundle(
    String content, {
    required bool restoreId,
  }) async {
    final report = await rpc.localSettings('restore', {
      'content': content,
      'confirm': true,
      'restore_id': restoreId,
    });
    return (
      restored: List<String>.from(report['restored'] as List),
      failed: Map<String, String>.from(report['failed'] as Map),
    );
  }
}

String backupSuggestedName([DateTime? now]) {
  final t = (now ?? DateTime.now()).toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return 'UpgradeAll_${t.year}-${two(t.month)}-${two(t.day)}_'
      '${two(t.hour)}-${two(t.minute)}.json';
}
