// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import 'data/getter_rpc.dart';
import 'data/task_install.dart';
import 'data/source_remediation.dart';
import 'getter_adapter.dart';
import 'telemetry/error_telemetry.dart';

int _nextJsonRpcId = 1;

/// Android production getter bridge.
///
/// The bridge returns getter-owned JSON envelopes; Dart parses and renders them
/// but does not scan PackageManager, resolve repositories, evaluate Lua, or make
/// autogen/update/runtime decisions.
class MethodChannelGetterAdapter extends NativeGetterAdapter {
  // Keep public parameter names stable for tests and injected bridges.
  const MethodChannelGetterAdapter({
    MethodChannel channel = const MethodChannel(
      'net.xzos.upgradeall/getter_bridge',
    ),
    EventChannel runtimeNotificationChannel = const EventChannel(
      'net.xzos.upgradeall/runtime_notifications',
    ),
  }) : _channel = channel,
       _runtimeNotificationChannel = runtimeNotificationChannel;

  final MethodChannel _channel;
  final EventChannel _runtimeNotificationChannel;

  @override
  bool get supportsLegacyRoomImport => true;

  @override
  bool get supportsInstalledAutogen => true;

  @override
  bool get supportsPlatformInstallPreparation => true;

  @override
  Future<String?> invokeNative(String method, Map<String, Object?> arguments) =>
      _channel.invokeMethod<String>(method, arguments);

  @override
  Stream<Map<String, Object?>> runtimeNotifications() {
    return _runtimeNotificationChannel.receiveBroadcastStream().map((event) {
      return _asMap(
        event is String ? jsonDecode(event) : event,
        'runtime notification',
      );
    });
  }
}

/// Shared getter wire contract. Each host supplies a transport, not package policy.
abstract class NativeGetterAdapter
    implements GetterAdapter, LocalGetterRpcClient, RuntimeOperationInvoker {
  const NativeGetterAdapter();

  Future<String?> invokeNative(String method, Map<String, Object?> arguments);
  Stream<Map<String, Object?>> runtimeNotifications();

  // The synchronous CLI inspection methods have no native equivalent.
  @override
  List<RepositorySummary> listRepositories() =>
      throw UnsupportedError('Use loadSnapshot');
  @override
  List<TrackedPackageSummary> listTrackedPackages() =>
      throw UnsupportedError('Use loadSnapshot');
  @override
  PackageEvaluation evaluatePackage(String packageId, {String? repositoryId}) =>
      throw UnsupportedError('Use invokeReadOperation');

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final id = _nextJsonRpcId++;
    final request = jsonEncode(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    });
    final String? response;
    try {
      response = await invokeNative('jsonRpc', <String, Object?>{
        'request': request,
      });
    } on PlatformException catch (error) {
      unawaited(
        ErrorTelemetry.instance.record(
          error.message ?? 'Getter JSON-RPC bridge call failed',
          error.stacktrace == null
              ? null
              : StackTrace.fromString(error.stacktrace!),
          code: error.code,
          detail: error.details?.toString(),
          source: 'getter_rpc',
          keys: <String, String>{'rpc_method': method},
        ),
      );
      throw GetterRpcException(
        code: -32603,
        message: error.message ?? 'Getter JSON-RPC bridge call failed',
        data: error.details ?? error.code,
      );
    }
    if (response == null || response.isEmpty) {
      throw const GetterRpcException(
        code: -32603,
        message: 'Getter JSON-RPC returned an empty response',
      );
    }
    final Map<String, Object?> envelope;
    try {
      envelope = _asMap(jsonDecode(response), 'getter JSON-RPC response');
    } on FormatException catch (error) {
      throw GetterRpcException(code: -32700, message: error.message);
    }
    final rawError = envelope['error'];
    if (rawError != null) {
      if (rawError is Map) {
        final error = rawError.cast<String, Object?>();
        final rawCode = error['code'];
        final code = rawCode is num ? rawCode.toInt() : -32603;
        final rawMessage = error['message'];
        final message = rawMessage is String
            ? rawMessage
            : 'Getter JSON-RPC error';
        unawaited(
          ErrorTelemetry.instance.record(
            message,
            null,
            code: 'rpc.$code',
            detail: error['data']?.toString(),
            source: 'getter_rpc',
            keys: <String, String>{'rpc_method': method},
          ),
        );
        throw GetterRpcException(
          code: code,
          message: message,
          data: error['data'],
        );
      }
      throw GetterRpcException(
        code: -32603,
        message: 'Getter JSON-RPC returned a malformed error',
        data: rawError,
      );
    }
    return envelope['result'];
  }

  @override
  Future<PlatformInstallHandoff> prepareInstall(String packageId) async {
    final data = await _invokeGetterData('prepareInstall', <String, Object?>{
      'package_id': packageId,
    });
    return PlatformInstallHandoff.fromJson(data);
  }

  @override
  void initialize() {
    // The installed-autogen bridge initializes lazily when preview is called.
  }

  @override
  Future<List<MigrationReportSummary>> readMigrationReports() async {
    final data = await _invokeGetterData(
      'legacyReportList',
      const <String, Object?>{},
    );
    final reports = _asList(data['reports'], 'legacy reports');
    return reports
        .map(
          (report) =>
              MigrationReportSummary.fromJson(_asMap(report, 'legacy report')),
        )
        .toList(growable: false);
  }

  @override
  Future<LegacyMigrationImportResult> importLegacyRoomDatabase(
    String databasePath,
  ) async {
    final data = await _invokeGetterData(
      'importLegacyRoomDatabase',
      <String, Object?>{'database_path': databasePath},
    );
    return LegacyMigrationImportResult.fromJson(data);
  }

  @override
  Future<InstalledAutogenPreview> previewInstalledAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    final data = await _invokeGetterData(
      'previewInstalledAutogen',
      <String, Object?>{'scan_options': options.toJson()},
    );
    return InstalledAutogenPreview.fromJson(data);
  }

  @override
  Future<InstalledAutogenApplyResult> applyInstalledAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    final data = await _invokeGetterData(
      'applyInstalledAutogen',
      _autogenApplyArguments(preview, acceptedPackageIds),
    );
    return InstalledAutogenApplyResult.fromJson(data);
  }

  @override
  Future<FreshInstallSetupPreview> previewFreshInstallSetup({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    final data = await _invokeGetterData(
      'previewFreshInstallSetup',
      <String, Object?>{'scan_options': options.toJson()},
    );
    return FreshInstallSetupPreview.fromJson(data);
  }

  @override
  Future<FreshInstallSetupApplyResult> applyFreshInstallSetup(
    FreshInstallSetupPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    final data =
        await _invokeGetterData('applyFreshInstallSetup', <String, Object?>{
          'preview_id': preview.opaquePreview,
          if (acceptedPackageIds == null)
            'accept_all': true
          else
            'accepted_package_ids': acceptedPackageIds,
        });
    return FreshInstallSetupApplyResult.fromJson(data);
  }

  @override
  Future<InstalledAutogenPreview> previewInstalledFdroidAutogen({
    InstalledAutogenScanOptions options = const InstalledAutogenScanOptions(),
  }) async {
    final data = await _invokeGetterData(
      'previewInstalledFdroidAutogen',
      <String, Object?>{'scan_options': options.toJson()},
    );
    return InstalledAutogenPreview.fromJson(data);
  }

  @override
  Future<InstalledAutogenPreview> previewGithubAutogen(
    GithubAutogenPreviewInput input,
  ) async {
    final data = await _invokeGetterData(
      'previewGithubAutogen',
      input.toJson(),
    );
    return InstalledAutogenPreview.fromJson(data);
  }

  @override
  Future<InstalledAutogenApplyResult> applyGithubAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    final data = await _invokeGetterData(
      'applyGithubAutogen',
      _autogenApplyArguments(preview, acceptedPackageIds),
    );
    return InstalledAutogenApplyResult.fromJson(data);
  }

  @override
  Future<FdroidCatalogCacheRefreshResult>
  refreshDefaultFdroidCatalogCache() async {
    final data = await _invokeGetterData(
      'refreshDefaultFdroidCatalogCache',
      const <String, Object?>{},
    );
    return FdroidCatalogCacheRefreshResult.fromJson(data);
  }

  @override
  Future<InstalledAutogenPreview> previewFdroidAutogen(
    Map<String, Object?> payload,
  ) async {
    final data = await _invokeGetterData(
      'previewFdroidAutogen',
      <String, Object?>{'payload': payload},
    );
    return InstalledAutogenPreview.fromJson(data);
  }

  @override
  Future<InstalledAutogenApplyResult> applyFdroidAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    final data = await _invokeGetterData(
      'applyFdroidAutogen',
      _autogenApplyArguments(preview, acceptedPackageIds),
    );
    return InstalledAutogenApplyResult.fromJson(data);
  }

  @override
  Future<InstalledAutogenApplyResult> applyInstalledFdroidAutogen(
    InstalledAutogenPreview preview, {
    List<String>? acceptedPackageIds,
  }) async {
    final data = await _invokeGetterData(
      'applyInstalledFdroidAutogen',
      _autogenApplyArguments(preview, acceptedPackageIds),
    );
    return InstalledAutogenApplyResult.fromJson(data);
  }

  Future<Map<String, Object?>> invokeReadOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) {
    return _invokeGetterData('readOperation', <String, Object?>{
      'operation': operation,
      'payload': payload,
    });
  }

  @override
  Stream<RuntimeNotificationEnvelope> runtimeNotificationEnvelopes() {
    return runtimeNotifications().map(RuntimeNotificationEnvelope.fromJson);
  }

  @override
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload = const <String, Object?>{},
  }) {
    return _invokeGetterData('runtimeOperation', <String, Object?>{
      'operation': operation,
      'payload': payload,
    });
  }

  @override
  Future<GetterSnapshot> loadSnapshot() async {
    final data = await _invokeGetterData('startup', <String, Object?>{
      'scan_options': <String, Object?>{
        'include_system_apps': false,
        'include_self': false,
      },
    });
    final snapshot = GetterSnapshot.fromStartupJson(data);
    reportSnapshotDiagnostics(snapshot);
    return snapshot;
  }

  @override
  Future<RuntimeUpdateCheckResult> checkPackageForUpdate(
    String packageId, {
    String? repositoryId,
    String? installedVersion,
    String? pinVersion,
    String? version,
    String? artifactName,
  }) async {
    final payload = <String, Object?>{
      'package_id': packageId,
      'repository_id': ?repositoryId,
      'installed_version': ?installedVersion,
      'pin_version': ?pinVersion,
      'version': ?version,
      'artifact_name': ?artifactName,
    };
    final data = await invokeRuntimeOperation(
      'update_check_package_issue_action',
      payload: payload,
    );
    final result = RuntimeUpdateCheckResult.fromJson(data);
    for (final diagnostic in result.diagnostics) {
      unawaited(
        ErrorTelemetry.instance.record(
          diagnostic.message,
          null,
          code: diagnostic.code,
          detail: diagnostic.details ?? diagnostic.originalError,
          source: 'update_check',
          keys: <String, String>{
            'package_id': packageId,
            'repository_id': ?repositoryId,
          },
        ),
      );
    }
    return result;
  }

  @override
  Future<RuntimeTaskSnapshot> submitRuntimeAction(String actionId) {
    return _runtimeTaskOperation('task_submit', <String, Object?>{
      'action_id': actionId,
    });
  }

  @override
  Future<List<RuntimeTaskSnapshot>> listRuntimeTasks({
    bool active = false,
    String? packageId,
  }) async {
    final data = await invokeRuntimeOperation(
      'task_list',
      payload: <String, Object?>{'active': active, 'package_id': ?packageId},
    );
    return _runtimeTasksFromData(data);
  }

  @override
  Future<RuntimeTaskSnapshot> getRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_get', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> startRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_start', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> pauseRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_pause', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> resumeRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_resume', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> cancelRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_cancel', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> retryRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_retry', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> removeRuntimeTask(String taskId) {
    return _runtimeTaskOperation('task_remove', _taskIdPayload(taskId));
  }

  @override
  Future<RuntimeTaskSnapshot> sendRuntimeUserResult(
    String taskId,
    RuntimeUserResult result, {
    String? reason,
  }) {
    return _runtimeTaskOperation('task_user_result', <String, Object?>{
      'task_id': taskId,
      'result': result.wireName,
      'reason': ?reason,
    });
  }

  @override
  Future<List<RuntimeTaskSnapshot>> cleanRuntimeTasks({
    RuntimeTaskCleanMode mode = RuntimeTaskCleanMode.defaultMode,
  }) async {
    final data = await invokeRuntimeOperation(
      'task_clean',
      payload: <String, Object?>{'mode': mode.wireName},
    );
    return _runtimeTasksFromData(data);
  }

  Future<RuntimeTaskSnapshot> _runtimeTaskOperation(
    String operation,
    Map<String, Object?> payload,
  ) async {
    final data = await invokeRuntimeOperation(operation, payload: payload);
    return RuntimeTaskSnapshot.fromJson(data);
  }

  List<RuntimeTaskSnapshot> _runtimeTasksFromData(Map<String, Object?> data) {
    return _asList(data['tasks'], 'runtime tasks')
        .map((task) => RuntimeTaskSnapshot.fromJson(_asMap(task, 'task')))
        .toList(growable: false);
  }

  Map<String, Object?> _taskIdPayload(String taskId) {
    return <String, Object?>{'task_id': taskId};
  }

  Map<String, Object?> _autogenApplyArguments(
    InstalledAutogenPreview preview,
    List<String>? acceptedPackageIds,
  ) {
    return <String, Object?>{
      'preview_json': jsonEncode(preview.rawJson),
      'acceptance': acceptedPackageIds == null
          ? const <String, Object?>{'mode': 'all'}
          : <String, Object?>{
              'mode': 'packages',
              'package_ids': acceptedPackageIds,
            },
    };
  }

  Future<Map<String, Object?>> _invokeGetterData(
    String method,
    Map<String, Object?> arguments,
  ) async {
    try {
      final response = await invokeNative(method, arguments);
      if (response == null || response.isEmpty) {
        throw const GetterBridgeException(
          GetterError(
            code: 'bridge.empty_response',
            message: 'Getter native bridge returned an empty response',
          ),
        );
      }
      final envelope = _asMap(jsonDecode(response), 'getter bridge response');
      if (envelope['ok'] != true) {
        final bridgeError = _errorFromEnvelope(envelope);
        unawaited(
          ErrorTelemetry.instance.record(
            bridgeError.message,
            null,
            code: bridgeError.code,
            detail: bridgeError.detail,
            source: 'getter_bridge',
            keys: <String, String>{
              'bridge_method': method,
              if (arguments['operation'] is String)
                'operation': arguments['operation']! as String,
              if (arguments['package_id'] is String)
                'package_id': arguments['package_id']! as String,
              if (arguments['payload'] is Map &&
                  (arguments['payload']! as Map)['package_id'] is String)
                'package_id':
                    (arguments['payload']! as Map)['package_id']! as String,
            },
          ),
        );
        throw GetterBridgeException(bridgeError);
      }
      return _asMap(envelope['data'], 'getter bridge data');
    } on PlatformException catch (error) {
      unawaited(
        ErrorTelemetry.instance.record(
          error.message ?? 'Getter native bridge call failed',
          null,
          code: error.code,
          detail: error.details?.toString(),
          source: 'getter_bridge',
          keys: <String, String>{'bridge_method': method},
        ),
      );
      throw GetterBridgeException(
        GetterError(
          code: error.code,
          message: error.message ?? 'Getter native bridge call failed',
          detail: error.details is Map || error.details is List
              ? jsonEncode(error.details)
              : error.details?.toString(),
        ),
      );
    }
  }
}

GetterError _errorFromEnvelope(Map<String, Object?> envelope) {
  final error = _asMap(envelope['error'], 'getter bridge error');
  return GetterError(
    code: _asString(error['code'], 'getter bridge error.code'),
    message: _asString(error['message'], 'getter bridge error.message'),
    detail: error['detail']?.toString(),
    remediation: SourceRemediation.tryParse(error['remediation']),
  );
}

Map<String, Object?> _asMap(Object? value, String name) {
  if (value is Map<String, Object?>) return value;
  if (value is Map) return value.cast<String, Object?>();
  throw FormatException('$name should be a JSON object');
}

List<Object?> _asList(Object? value, String name) {
  if (value is List<Object?>) return value;
  if (value is List) return value.cast<Object?>();
  throw FormatException('$name should be a JSON array');
}

String _asString(Object? value, String name) {
  if (value is String) return value;
  throw FormatException('$name should be a string');
}

/// Reports getter diagnostics carried by a successful startup snapshot.
///
/// Package evaluation failures (including Lua runtime and builtin/host
/// failures) are returned as diagnostics instead of being thrown, so they
/// would otherwise never reach telemetry.
void reportSnapshotDiagnostics(GetterSnapshot snapshot) {
  void report(GetterDiagnostic diagnostic, {String? packageId}) {
    unawaited(
      ErrorTelemetry.instance.record(
        diagnostic.message,
        null,
        code: diagnostic.code,
        detail: diagnostic.details,
        source: 'getter_diagnostic',
        keys: <String, String>{'package_id': ?packageId},
      ),
    );
  }

  for (final diagnostic in snapshot.diagnostics) {
    report(diagnostic);
  }
  for (final app in snapshot.apps) {
    for (final diagnostic in app.diagnostics) {
      report(diagnostic, packageId: app.id);
    }
  }
}
