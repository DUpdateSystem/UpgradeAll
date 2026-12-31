/// Typed JSON-RPC client for getter's SSH remote operations (`remote.*`).
library;

import 'credentials_rpc.dart';
import 'getter_rpc.dart';

class RemoteHostModel {
  const RemoteHostModel({
    required this.id,
    required this.label,
    required this.host,
    this.port,
    this.user,
    this.credentialId,
    this.remoteCacheDir,
    this.remoteDataDir,
    this.shellCommand,
  });

  final String id;
  final String label;
  final String host;
  final int? port;
  final String? user;
  final String? credentialId;
  final String? remoteCacheDir;
  final String? remoteDataDir;

  /// Optional custom remote shell command argv (for example `et user@host --`).
  final List<String>? shellCommand;

  factory RemoteHostModel.fromJson(Map<String, Object?> json) {
    final shell = json['shell_command'];
    return RemoteHostModel(
      id: _str(json['id']) ?? '',
      label: _str(json['label']) ?? '',
      host: _str(json['host']) ?? '',
      port: json['port'] is int ? json['port'] as int : null,
      user: _str(json['user']),
      credentialId: _str(json['credential_id']),
      remoteCacheDir: _str(json['remote_cache_dir']),
      remoteDataDir: _str(json['remote_data_dir']),
      shellCommand: shell is List ? shell.whereType<String>().toList() : null,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    if (id.isNotEmpty) 'id': id,
    if (label.isNotEmpty) 'label': label,
    'host': host,
    if (port != null) 'port': port,
    if (user != null && user!.isNotEmpty) 'user': user,
    if (credentialId != null && credentialId!.isNotEmpty)
      'credential_id': credentialId,
    if (remoteCacheDir != null && remoteCacheDir!.isNotEmpty)
      'remote_cache_dir': remoteCacheDir,
    if (remoteDataDir != null && remoteDataDir!.isNotEmpty)
      'remote_data_dir': remoteDataDir,
    if (shellCommand != null && shellCommand!.isNotEmpty)
      'shell_command': shellCommand,
  };
}

class RemoteOperationResult {
  const RemoteOperationResult({
    required this.os,
    required this.arch,
    required this.stagedPath,
    required this.reusedStaged,
    required this.output,
    this.exitCode,
    this.stderr,
  });

  final String os;
  final String arch;
  final String stagedPath;
  final bool reusedStaged;
  final int? exitCode;
  final Object? output;
  final String? stderr;

  factory RemoteOperationResult.fromJson(Map<String, Object?> json) {
    final platform = json['platform'];
    final target = platform is Map ? platform['target'] : null;
    return RemoteOperationResult(
      os: target is Map ? (_str(target['os']) ?? '') : '',
      arch: target is Map ? (_str(target['arch']) ?? '') : '',
      stagedPath: _str(json['staged_path']) ?? '',
      reusedStaged: json['reused_staged'] == true,
      exitCode: json['remote_exit_code'] is int
          ? json['remote_exit_code'] as int
          : null,
      output: json['output'],
      stderr: _str(json['stderr']),
    );
  }
}

/// Remote getter operations exposed in the UI.
enum RemoteOperation {
  check(<String>['app', 'list']),
  deps(<String>['deps']),
  depclean(<String>['depclean']),
  download(<String>['app', 'download']),
  install(<String>['app', 'install']);

  const RemoteOperation(this.prefix);
  final List<String> prefix;

  bool get needsPackage =>
      this == RemoteOperation.deps ||
      this == RemoteOperation.download ||
      this == RemoteOperation.install;

  List<String> args(String packageId) => <String>[
    ...prefix,
    if (needsPackage && packageId.trim().isNotEmpty) packageId.trim(),
  ];
}

class RemoteHostsRpcClient {
  const RemoteHostsRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<List<RemoteHostModel>> listHosts() async {
    final result = await _rpc.jsonRpcMap('remote.hosts.list');
    final hosts = result['hosts'];
    if (hosts is! List) return const <RemoteHostModel>[];
    return hosts
        .whereType<Map>()
        .map((h) => RemoteHostModel.fromJson(Map<String, Object?>.from(h)))
        .toList(growable: false);
  }

  Future<RemoteHostModel> saveHost(RemoteHostModel host) async {
    final result = await _rpc.jsonRpcMap('remote.hosts.upsert', host.toJson());
    final saved = result['host'];
    if (saved is Map) {
      return RemoteHostModel.fromJson(Map<String, Object?>.from(saved));
    }
    return host;
  }

  Future<bool> deleteHost(String id) async {
    final result = await _rpc.jsonRpcMap('remote.hosts.delete', <String, Object?>{
      'id': id,
    });
    return result['removed'] == true;
  }

  Future<List<CredentialEntryModel>> listSshCredentials() async {
    final list = await CredentialsRpcClient(_rpc).listCredentials();
    return list.credentials
        .where((c) => c.kind == CredentialKind.sshKey)
        .toList(growable: false);
  }

  /// Runs a getter command on the saved remote host and returns its JSON output.
  Future<RemoteOperationResult> run(
    String hostId,
    List<String> args, {
    bool ephemeral = false,
  }) async {
    final result = await _rpc.jsonRpcMap('remote.ssh.check', <String, Object?>{
      'host_id': hostId,
      'args': args,
      if (ephemeral) 'ephemeral': true,
    });
    return RemoteOperationResult.fromJson(result);
  }
}

RemoteHostsRpcClient? remoteHostsRpcClientFor(Object adapter) {
  if (adapter is GetterRpcClient) {
    return RemoteHostsRpcClient(adapter);
  }
  return null;
}

String? _str(Object? value) =>
    value is String && value.isNotEmpty ? value : null;
