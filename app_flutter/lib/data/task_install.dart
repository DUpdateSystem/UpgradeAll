/// M2 install loop: getter task install handoffs and platform install results.
///
/// Getter verifies the staged artifact for a runtime task waiting at the
/// install handoff (task_prepare_install) and records the platform outcome
/// (task_install_result). The Android host bridge performs the actual
/// PackageInstaller session, root Magisk module install, SAF export or
/// external open.
library;

import '../getter_adapter.dart';
import 'host_bridge_client.dart';

enum TaskInstallKind { androidApk, magiskModule }

/// Verified install handoff for one runtime task.
class TaskInstallHandoff {
  const TaskInstallHandoff({
    required this.kind,
    required this.taskId,
    required this.packageId,
    required this.packageVersion,
    required this.artifactPath,
    required this.artifactFileName,
    this.targetName,
  });

  factory TaskInstallHandoff.fromJson(
    Map<String, Object?> json, {
    String? fallbackTaskId,
  }) {
    final request = json['request'];
    if (request is! Map) {
      throw const FormatException('task install handoff has no request');
    }
    final kindName = request['kind'];
    final kind = switch (kindName) {
      'android_apk' => TaskInstallKind.androidApk,
      'magisk_module' => TaskInstallKind.magiskModule,
      _ => throw FormatException('unsupported task install kind "$kindName"'),
    };
    final artifact = request['artifact'];
    if (artifact is! Map || artifact['path'] is! String) {
      throw const FormatException('task install handoff has no artifact path');
    }
    final target = request['target'];
    String? targetName;
    if (target is Map) {
      final name = target['package_name'] ?? target['module_id'];
      if (name is String) targetName = name;
    }
    final path = artifact['path']! as String;
    final taskId = json['task_id'];
    return TaskInstallHandoff(
      kind: kind,
      taskId: taskId is String ? taskId : (fallbackTaskId ?? ''),
      packageId: json['package_id'] is String
          ? json['package_id']! as String
          : '',
      packageVersion: json['package_version'] is String
          ? json['package_version']! as String
          : '',
      artifactPath: path,
      artifactFileName: path.split('/').last,
      targetName: targetName,
    );
  }

  final TaskInstallKind kind;
  final String taskId;
  final String packageId;
  final String packageVersion;
  final String artifactPath;
  final String artifactFileName;
  final String? targetName;
}

/// Getter runtime operations for the install loop.
abstract interface class TaskInstallGateway {
  Future<TaskInstallHandoff> prepareTaskInstall(
    String taskId, {
    bool confirmUnverifiedNonHttps = false,
  });

  /// [status] is succeeded, failed or canceled.
  Future<RuntimeTaskSnapshot> recordTaskInstallResult(
    String taskId,
    String status, {
    String? message,
  });
}

/// Runtime operations exposed by the native getter adapter.
abstract interface class RuntimeOperationInvoker {
  Future<Map<String, Object?>> invokeRuntimeOperation(
    String operation, {
    Map<String, Object?> payload,
  });
}

class AdapterTaskInstallGateway implements TaskInstallGateway {
  const AdapterTaskInstallGateway(this.invoker);

  final RuntimeOperationInvoker invoker;

  @override
  Future<TaskInstallHandoff> prepareTaskInstall(
    String taskId, {
    bool confirmUnverifiedNonHttps = false,
  }) async {
    final data = await invoker.invokeRuntimeOperation(
      'task_prepare_install',
      payload: <String, Object?>{
        'task_id': taskId,
        if (confirmUnverifiedNonHttps) 'confirm_unverified_non_https': true,
      },
    );
    return TaskInstallHandoff.fromJson(data, fallbackTaskId: taskId);
  }

  @override
  Future<RuntimeTaskSnapshot> recordTaskInstallResult(
    String taskId,
    String status, {
    String? message,
  }) async {
    final data = await invoker.invokeRuntimeOperation(
      'task_install_result',
      payload: <String, Object?>{
        'task_id': taskId,
        'status': status,
        'message': ?message,
      },
    );
    return RuntimeTaskSnapshot.fromJson(data);
  }
}

/// Returns a gateway for [getter], or null when it cannot run runtime operations.
TaskInstallGateway? taskInstallGatewayFor(GetterAdapter getter) {
  if (getter is RuntimeOperationInvoker) {
    return AdapterTaskInstallGateway(getter as RuntimeOperationInvoker);
  }
  return null;
}

/// Platform install result returned by the Android host bridge.
class PlatformInstallResult {
  const PlatformInstallResult({
    required this.status,
    required this.installer,
    this.message,
    this.errorCode,
    this.raw = const <String, Object?>{},
  });

  factory PlatformInstallResult.fromJson(Map<String, Object?> json) {
    return PlatformInstallResult(
      status: json['status'] is String ? json['status']! as String : 'failure',
      installer: json['installer'] is String
          ? json['installer']! as String
          : 'unknown',
      message: json['message'] is String ? json['message']! as String : null,
      errorCode: json['error_code'] is String
          ? json['error_code']! as String
          : null,
      raw: json,
    );
  }

  final String status;
  final String installer;
  final String? message;
  final String? errorCode;
  final Map<String, Object?> raw;

  bool get succeeded => status == 'success';

  /// True when getter blocked install preparation because the APK has no
  /// expected checksum and was not verified as downloaded over HTTPS.
  bool get requiresUnverifiedNonHttpsConfirmation =>
      errorCode == 'installer.unverified_non_https_confirmation_required';

  /// True when "Open with another app" needs confirmation because UpgradeAll
  /// has no install plan for this file.
  bool get requiresOpenWithoutPlanConfirmation =>
      errorCode == openWithoutPlanConfirmationCode;

  /// Getter task_install_result status, or null when getter should not change
  /// (cancelled export, external hand-off, pending confirmation).
  String? get getterStatus => switch (status) {
    'success' => 'succeeded',
    'aborted' || 'cancelled' || 'canceled' => 'canceled',
    'failure' || 'failed' => 'failed',
    _ => null,
  };
}

const String openWithoutPlanConfirmationCode =
    'installer.open_without_plan_confirmation_required';

/// True when [code] means the downloaded file failed a checksum or package check.
bool isRejectedArtifactCode(String? code) => switch (code) {
  'artifact.sha256_mismatch' ||
  'installer.task_artifact_mismatch' ||
  'package_name_mismatch' => true,
  _ => false,
};

/// What the user chose to do with a downloaded artifact.
enum InstallAction { install, exportSaf, openExternal }

/// APK installer selected in Settings (legacy `install_apk_api`).
enum InstallerMethod {
  system,
  shizuku,
  root;

  String get wireName => name;

  String get label => switch (this) {
    InstallerMethod.system => 'System',
    InstallerMethod.shizuku => 'Shizuku',
    InstallerMethod.root => 'Root',
  };

  /// Accepts current and legacy persisted values; unknown values use system.
  static InstallerMethod parse(Object? value) {
    final normalized = value is String ? value.trim().toLowerCase() : '';
    return switch (normalized) {
      'shizuku' => InstallerMethod.shizuku,
      'root' => InstallerMethod.root,
      _ => InstallerMethod.system,
    };
  }
}

/// Installer preferences persisted by the Android host.
class InstallPreferences {
  const InstallPreferences({
    this.installerMethod = InstallerMethod.system,
    this.autoDeleteStagedArtifact = false,
  });

  factory InstallPreferences.fromJson(Map<String, Object?> json) {
    return InstallPreferences(
      installerMethod: InstallerMethod.parse(json['installer_method']),
      autoDeleteStagedArtifact: json['auto_delete_staged_artifact'] == true,
    );
  }

  final InstallerMethod installerMethod;
  final bool autoDeleteStagedArtifact;
}

/// Coordinates getter handoff, Android installer and getter install result.
class TaskInstallCoordinator {
  const TaskInstallCoordinator({
    required this.gateway,
    required this.hostBridge,
  });

  final TaskInstallGateway gateway;
  final HostBridgeClient hostBridge;


  PlatformInstallResult _rejected(String code, [String? message]) =>
      PlatformInstallResult(
        status: 'failure',
        installer: 'getter',
        message: message,
        errorCode: code,
      );

  /// Checks the file itself on Android before saving or opening it elsewhere.
  Future<PlatformInstallResult?> _verifyFileForSharing(
    RuntimeDownloadedFile downloaded,
    TaskInstallHandoff? handoff,
  ) async {
    final HostBridgeClient host = hostBridge;
    if (host is! ArtifactVerificationHost) return null;
    final verifier = host as ArtifactVerificationHost;
    final packageName =
        handoff != null && handoff.kind == TaskInstallKind.androidApk
        ? handoff.targetName
        : null;
    final checkHash = downloaded.sha256.length == 64;
    if (!checkHash && (packageName == null || packageName.isEmpty)) {
      return null;
    }
    final response = await verifier.verifyArtifactForExport(
      path: downloaded.localPath,
      sha256: checkHash ? downloaded.sha256 : null,
      packageName: packageName,
    );
    final code = response['error_code'];
    if (isRejectedArtifactCode(code is String ? code : null)) {
      return PlatformInstallResult.fromJson(response);
    }
    // An unexpected host error must not let an unchecked APK through.
    if (response['status'] != 'success') {
      return PlatformInstallResult(
        status: 'failure',
        installer: 'host',
        message: response['message'] is String
            ? response['message']! as String
            : null,
        errorCode: code is String ? code : 'install.verify_export_failed',
      );
    }
    return null;
  }

  /// Returns a failure result when this task's file must not be handed to
  /// another app, or null when opening may proceed.
  Future<PlatformInstallResult?> _checkBeforeOpenExternal(
    RuntimeTaskSnapshot task, {
    required bool confirmUnverifiedNonHttps,
  }) async {
    final diagnostic = task.currentDiagnostic?.code;
    if (isRejectedArtifactCode(diagnostic)) return _rejected(diagnostic!);
    try {
      final handoff = await gateway.prepareTaskInstall(
        task.taskId,
        confirmUnverifiedNonHttps: confirmUnverifiedNonHttps,
      );
      final downloaded = task.downloadedFile;
      if (downloaded != null && downloaded.localPath.trim().isNotEmpty) {
        return await _verifyFileForSharing(downloaded, handoff);
      }
      return null;
    } on GetterBridgeException catch (error) {
      final code = error.error.code;
      // No sealed plan means getter cannot install this file directly; opening
      // it elsewhere stays available, but only after the user confirms.
      if (code == 'installer.task_plan_missing') {
        final downloaded = task.downloadedFile;
        if (downloaded != null && downloaded.localPath.trim().isNotEmpty) {
          final rejected = await _verifyFileForSharing(downloaded, null);
          if (rejected != null) return rejected;
        }
        return confirmUnverifiedNonHttps
            ? null
            : _rejected(openWithoutPlanConfirmationCode);
      }
      return _rejected(code, error.error.message);
    } catch (error) {
      return _rejected('handoff_failed', '$error');
    }
  }

  /// Saving a file does not need the install confirmation, but a file that
  /// failed a checksum or package check must not be saved.
  Future<PlatformInstallResult?> _checkBeforeExport(
    RuntimeTaskSnapshot task,
    RuntimeDownloadedFile downloaded,
  ) async {
    final diagnostic = task.currentDiagnostic?.code;
    if (isRejectedArtifactCode(diagnostic)) return _rejected(diagnostic!);
    TaskInstallHandoff? handoff;
    try {
      handoff = await gateway.prepareTaskInstall(task.taskId);
    } on GetterBridgeException catch (error) {
      final code = error.error.code;
      if (isRejectedArtifactCode(code)) {
        return _rejected(code, error.error.message);
      }
      // No checksum plus non-HTTPS: getter asks for confirmation before it
      // verifies the file on disk. Read the verified handoff metadata so the
      // APK package name can still be checked. This only verifies the file;
      // it does not install or open it.
      if (code == 'installer.unverified_non_https_confirmation_required') {
        try {
          handoff = await gateway.prepareTaskInstall(
            task.taskId,
            confirmUnverifiedNonHttps: true,
          );
        } on GetterBridgeException catch (verifyError) {
          if (isRejectedArtifactCode(verifyError.error.code)) {
            return _rejected(
              verifyError.error.code,
              verifyError.error.message,
            );
          }
        } catch (_) {
          // Fall through to the host-side checksum check below.
        }
      }
    } catch (_) {
      // Saving remains available for files getter cannot prepare for install;
      // the host still checks the recorded checksum below.
    }
    return _verifyFileForSharing(downloaded, handoff);
  }

  /// Reads persisted installer preferences, defaulting to the system installer.
  Future<InstallPreferences> loadPreferences() async {
    try {
      return InstallPreferences.fromJson(await hostBridge.installPreferences());
    } catch (_) {
      return const InstallPreferences();
    }
  }

  Future<PlatformInstallResult> run(
    RuntimeTaskSnapshot task,
    InstallAction action, {
    bool confirmUnverifiedNonHttps = false,
  }) async {
    if (action == InstallAction.openExternal) {
      // "Open with another app" can hand an APK straight to the system
      // package installer, so it goes through the same getter check as
      // Install (ADR-0016): an APK with no checksum that was not downloaded
      // over HTTPS needs the user's confirmation for this task.
      final blocked = await _checkBeforeOpenExternal(
        task,
        confirmUnverifiedNonHttps: confirmUnverifiedNonHttps,
      );
      if (blocked != null) return blocked;
    }
    if (action == InstallAction.exportSaf ||
        action == InstallAction.openExternal) {
      final downloaded = task.downloadedFile;
      if (downloaded == null || downloaded.localPath.trim().isEmpty) {
        return const PlatformInstallResult(
          status: 'failure',
          installer: 'getter',
          errorCode: 'installer.task_artifact_missing',
        );
      }
      if (action == InstallAction.exportSaf) {
        final blocked = await _checkBeforeExport(task, downloaded);
        if (blocked != null) return blocked;
      }
      final response = action == InstallAction.exportSaf
          ? await hostBridge.installExportSaf(
              path: downloaded.localPath,
              suggestedName: downloaded.fileName,
            )
          : await hostBridge.installOpenExternal(path: downloaded.localPath);
      return PlatformInstallResult.fromJson(response);
    }
    final TaskInstallHandoff handoff;
    try {
      handoff = await gateway.prepareTaskInstall(
        task.taskId,
        confirmUnverifiedNonHttps: confirmUnverifiedNonHttps,
      );
    } on GetterBridgeException catch (error) {
      return PlatformInstallResult(
        status: 'failure',
        installer: 'getter',
        message: error.error.message,
        errorCode: error.error.code,
      );
    } catch (error) {
      return PlatformInstallResult(
        status: 'failure',
        installer: 'getter',
        message: '$error',
        errorCode: 'handoff_failed',
      );
    }
    final Map<String, Object?> response;
    switch (action) {
      case InstallAction.exportSaf:
      case InstallAction.openExternal:
        throw StateError('Handled above');
      case InstallAction.install:
        if (handoff.kind == TaskInstallKind.magiskModule) {
          response = await hostBridge.installMagiskModule(
            zipPath: handoff.artifactPath,
            taskId: task.taskId,
          );
        } else {
          final preferences = await loadPreferences();
          final apkPaths = <String>[handoff.artifactPath];
          response = switch (preferences.installerMethod) {
            InstallerMethod.system => await hostBridge.installApkSession(
              apkPaths: apkPaths,
              taskId: task.taskId,
              packageName: handoff.targetName,
            ),
            InstallerMethod.shizuku => await hostBridge.installShizukuApk(
              apkPaths: apkPaths,
              taskId: task.taskId,
              packageName: handoff.targetName,
            ),
            InstallerMethod.root => await hostBridge.installRootApk(
              apkPaths: apkPaths,
              taskId: task.taskId,
              packageName: handoff.targetName,
            ),
          };
        }
    }
    final result = PlatformInstallResult.fromJson(response);
    // Missing install permission is recoverable: leave the task waiting so
    // the user can install after allowing it in Android settings.
    final getterStatus =
        action == InstallAction.install &&
            result.errorCode != 'install_permission_required'
        ? result.getterStatus
        : null;
    if (getterStatus != null) {
      try {
        await gateway.recordTaskInstallResult(
          task.taskId,
          getterStatus,
          message: result.message,
        );
      } catch (_) {
        // Still show the platform result if getter rejected the record.
      }
    }
    return result;
  }
}

/// True when [task] is waiting for the install handoff confirmation.
bool isTaskWaitingForInstall(RuntimeTaskSnapshot task) =>
    task.status == 'running' &&
    task.phase.category == 'waiting_user' &&
    task.downloadedFile != null;
