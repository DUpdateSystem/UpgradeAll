import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

/// Getter runtime tasks: downloads, installs and user confirmations.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  Map<String, String> _names = const <String, String>{};
  final Map<String, String> _installStatus = <String, String>{};
  final Set<String> _installing = <String>{};

  /// Tasks whose install is waiting for the user to allow installing apps.
  final Map<String, bool> _permissionNeeded = <String, bool>{};

  /// The task to continue when the user returns from Android settings.
  RuntimeTaskSnapshot? _awaitingPermissionSettings;

  Future<void> _install(
    RuntimeTaskSnapshot task,
    InstallAction action, {
    bool continueAfterPermission = false,
  }) async {
    final getter = AppServices.of(context).getter;
    final store = AppServices.of(context).tasks;
    final gateway = taskInstallGatewayFor(getter);
    final host = AppServices.of(context).hostBridge;
    if (gateway == null || host == null) {
      setState(() {
        _installStatus[task.taskId] = AppLocalizations.of(
          context,
        ).taskInstallAndroidOnly;
      });
      return;
    }
    setState(() {
      _installing.add(task.taskId);
      _installStatus[task.taskId] = switch (action) {
        InstallAction.install => AppLocalizations.of(context).taskInstalling,
        InstallAction.exportSaf => AppLocalizations.of(
          context,
        ).taskChooseSaveLocation,
        InstallAction.openExternal => AppLocalizations.of(context).taskOpening,
      };
    });
    final coordinator = TaskInstallCoordinator(
      gateway: gateway,
      hostBridge: host,
    );
    PlatformInstallResult result;
    var confirmedForThisAttempt =
        continueAfterPermission && (_permissionNeeded[task.taskId] ?? false);
    try {
      result = await coordinator.run(
        task,
        action,
        confirmUnverifiedNonHttps: confirmedForThisAttempt,
      );
      final withoutPlan = result.requiresOpenWithoutPlanConfirmation;
      if ((result.requiresUnverifiedNonHttpsConfirmation || withoutPlan) &&
          mounted) {
        final confirmed = await _confirmUnverifiedNonHttpsInstall(
          context,
          withoutPlan: withoutPlan,
        );
        if (!mounted) return;
        if (!confirmed) {
          result = const PlatformInstallResult(
            status: 'cancelled',
            installer: 'getter',
          );
        } else {
          confirmedForThisAttempt = true;
          result = await coordinator.run(
            task,
            action,
            confirmUnverifiedNonHttps: true,
          );
        }
      }
    } catch (error) {
      result = PlatformInstallResult(
        status: 'failure',
        installer: 'host',
        message: '$error',
      );
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    var summary = describeInstallResult(result, action, l10n: l10n);
    final needsPermission =
        action == InstallAction.install &&
        result.errorCode == 'install_permission_required';
    if (action == InstallAction.install) {
      if (needsPermission) {
        _permissionNeeded[task.taskId] = confirmedForThisAttempt;
      } else {
        _permissionNeeded.remove(task.taskId);
      }
    }
    setState(() {
      _installing.remove(task.taskId);
      _installStatus[task.taskId] = summary;
    });
    if (needsPermission && host is InstallPermissionHost) {
      if (continueAfterPermission) {
        summary = l10n.taskInstallPermissionStillDenied;
        setState(() => _installStatus[task.taskId] = summary);
      } else {
        final open = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.taskInstallPermissionTitle),
            content: Text(l10n.taskInstallPermissionBody),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: AppKeys.taskAction(
                  task.taskId,
                  'permission-dialog-settings',
                ),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.taskInstallOpenPermissionSettings),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (open == true) {
          await _openPermissionSettings(task);
          if (!mounted) return;
        }
      }
      await store.refresh();
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(summary)));
    await store.refresh();
    if (result.status == 'success' && action == InstallAction.install) {
      // The installed version changed; reload Updates, Library and detail.
      _reloadInstalledState();
    } else if (result.status == 'handed_off') {
      // Another app (often the system installer) now has the file. Refresh
      // the installed state when the user comes back to UpgradeAll.
      _refreshInstalledStateOnResume = true;
    }
  }

  Future<void> _openPermissionSettings(RuntimeTaskSnapshot task) async {
    final HostBridgeClient? host = AppServices.of(context).hostBridge;
    if (host is! InstallPermissionHost) return;
    _awaitingPermissionSettings = task;
    var opened = false;
    try {
      opened = await (host as InstallPermissionHost)
          .openInstallPermissionSettings();
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    if (!opened) {
      _awaitingPermissionSettings = null;
      final message = AppLocalizations.of(
        context,
      ).taskInstallPermissionSettingsFailed;
      setState(() => _installStatus[task.taskId] = message);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _resumeAfterPermissionSettings(RuntimeTaskSnapshot task) async {
    final HostBridgeClient? host = AppServices.of(context).hostBridge;
    if (host is! InstallPermissionHost) return;
    var allowed = false;
    try {
      allowed = await (host as InstallPermissionHost).canInstallPackages();
    } catch (_) {
      allowed = false;
    }
    if (!mounted) return;
    if (allowed) {
      await _install(
        task,
        InstallAction.install,
        continueAfterPermission: true,
      );
    } else {
      setState(() {
        _installStatus[task.taskId] = AppLocalizations.of(
          context,
        ).taskInstallPermissionStillDenied;
      });
    }
  }

  bool _refreshInstalledStateOnResume = false;
  late final AppLifecycleListener _lifecycleListener;

  void _reloadInstalledState() {
    if (!mounted) return;
    ShellScope.maybeRead(context)?.reloadSnapshot();
  }

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        final pending = _awaitingPermissionSettings;
        if (pending != null) {
          _awaitingPermissionSettings = null;
          _resumeAfterPermissionSettings(pending);
        }
        if (!_refreshInstalledStateOnResume) return;
        _refreshInstalledStateOnResume = false;
        _reloadInstalledState();
        AppServices.of(context).tasks.refresh();
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  Future<bool> _confirmUnverifiedNonHttpsInstall(
    BuildContext context, {
    bool withoutPlan = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          withoutPlan
              ? l10n.taskOpenWithoutPlanTitle
              : l10n.taskInstallUnverifiedTitle,
        ),
        content: Text(
          withoutPlan
              ? l10n.taskOpenWithoutPlanBody
              : l10n.taskInstallUnverifiedBody,
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              withoutPlan
                  ? l10n.taskOpenWithoutPlanConfirm
                  : l10n.taskInstallUnverifiedConfirm,
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ShellScope.read(context).snapshot.then((snapshot) {
      if (!mounted) return;
      setState(() {
        _names = <String, String>{
          for (final app in snapshot.apps) app.id: app.name,
        };
      });
    }, onError: (_) {});
  }

  Future<void> _run(Future<RuntimeTaskSnapshot> Function() action) async {
    final store = AppServices.of(context).tasks;
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              userFacingDetail(AppLocalizations.of(context), '$error'),
            ),
          ),
        );
      }
    }
    await store.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final getter = AppServices.of(context).getter;
    final store = AppServices.of(context).tasks;
    final menu = usesNavigationMenu(context);
    final clean = IconButton(
      key: AppKeys.cleanTasks,
      tooltip: l10n.clearFinished,
      icon: const Icon(Icons.clear_all),
      onPressed: () async {
        await getter.cleanRuntimeTasks();
        await store.refresh();
      },
    );
    return Scaffold(
      key: AppKeys.downloadsRoute,
      appBar: menu
          ? null
          : PageAppBar(
              topLevel: true,
              title: Text(l10n.navTasks),
              actions: shellAppBarActions(context, leading: [clean]),
            ),
      body: SafeSystemInsets(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            if (!store.loaded) return const StateView.loading();
            if (store.error != null) {
              return StateView(
                icon: Icons.cloud_off,
                textKey: AppKeys.downloadsEmpty,
                title: l10n.tasksUnavailable,
                body: userFacingDetail(l10n, '${store.error}'),
              );
            }
            final tasks = store.tasks;
            if (tasks.isEmpty) {
              return StateView(
                icon: Icons.download_done_outlined,
                textKey: AppKeys.downloadsEmpty,
                title: l10n.tasksEmpty,
                body: l10n.tasksEmptyBody,
              );
            }
            final active = tasks
                .where((t) => !isTaskFinished(t.status))
                .toList();
            final finished = tasks
                .where((t) => isTaskFinished(t.status))
                .toList();
            return ReadableWidth(
              child: ListView(
                key: AppKeys.downloadsList,
                padding: const EdgeInsets.only(bottom: 32),
                children: <Widget>[
                  if (menu)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: clean,
                    ),
                  if (active.isNotEmpty) ...<Widget>[
                    SectionHeader(l10n.tasksActive),
                    for (final task in active) _taskCard(task, getter, store),
                  ],
                  if (finished.isNotEmpty) ...<Widget>[
                    SectionHeader(l10n.tasksFinished),
                    for (final task in finished) _taskCard(task, getter, store),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _taskCard(
    RuntimeTaskSnapshot task,
    GetterAdapter getter,
    RuntimeTasksStore store,
  ) {
    return _TaskCard(
      task: task,
      name: _names[task.packageId] ?? task.packageId.split('/').last,
      speed: store.speedForTask(task.taskId),
      onCancel: () => _run(() => getter.cancelRuntimeTask(task.taskId)),
      onPause: () => _run(() => getter.pauseRuntimeTask(task.taskId)),
      onResume: () => _run(() => getter.resumeRuntimeTask(task.taskId)),
      onRetry: () => _run(() => getter.retryRuntimeTask(task.taskId)),
      installStatus: _installStatus[task.taskId],
      installBusy: _installing.contains(task.taskId),
      onOpenPermissionSettings:
          isTaskWaitingForInstall(task) &&
              _permissionNeeded.containsKey(task.taskId) &&
              AppServices.of(context).hostBridge is InstallPermissionHost
          ? () => _openPermissionSettings(task)
          : null,
      onInstall:
          AppServices.of(context).hostBridge != null &&
              isTaskWaitingForInstall(task)
          ? (action) => _install(task, action)
          : null,
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.name,
    this.speed,
    required this.onCancel,
    required this.onPause,
    required this.onResume,
    required this.onRetry,
    this.installStatus,
    this.installBusy = false,
    this.onInstall,
    this.onOpenPermissionSettings,
  });

  final RuntimeTaskSnapshot task;
  final String name;
  final DownloadSpeedSample? speed;
  final VoidCallback onCancel;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRetry;
  final String? installStatus;
  final bool installBusy;
  final void Function(InstallAction action)? onInstall;
  final VoidCallback? onOpenPermissionSettings;

  /// While this page is installing the downloaded file, getter still reports
  /// the task as waiting for install confirmation.
  bool get _installInProgress =>
      installBusy &&
      resolveTaskVisualPhase(task) == TaskVisualPhase.waitingUser;

  List<String> _stateLabels(AppLocalizations l10n, RuntimeTaskSnapshot task) =>
      _installInProgress
      ? <String>[l10n.taskInstalling]
      : taskStateLabels(l10n, task);

  String _subtitle(RuntimeTaskSnapshot task, AppLocalizations l10n) {
    final subtitle = runtimeTaskSubtitle(task, l10n);
    if (!_installInProgress) return subtitle;
    final labels = taskStateLabels(l10n, task).join(' • ');
    if (labels.isEmpty) return subtitle;
    return subtitle.replaceFirst(labels, l10n.taskInstalling);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final normalized = normalizeTaskProgress(task.progress);
    final fraction = normalized?.fraction;
    final percent = normalized?.percent;
    final visualPhase = resolveTaskVisualPhase(task);
    final isActive = isTaskVisualPhaseActive(visualPhase);
    final isIndeterminate = isTaskVisualPhaseIndeterminate(visualPhase);
    final isPaused = visualPhase == TaskVisualPhase.paused;
    final failed = task.status == 'failed';
    final caps = task.capabilities;
    final diagnostic = task.currentDiagnostic;
    final bps = speed?.bytesPerSecond;
    final metricsLine = (visualPhase == TaskVisualPhase.downloading)
        ? formatTransferMetrics(
            normalized: normalized,
            l10n: l10n,
            bytesPerSecond: bps,
            eta: speed?.eta,
          )
        : null;

    final narrow = narrowWindow(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 0 : 16, vertical: 4),
      child: Card(
        key: AppKeys.downloadTaskRow(task.taskId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Flex(
                direction: narrow ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: narrow
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: <Widget>[
                  if (!narrow) ...[
                    PlayStoreAvatarProgress(
                      size: 48,
                      // Waiting for install confirmation is not progress.
                      phase:
                          isActive && visualPhase != TaskVisualPhase.waitingUser
                          ? visualPhase
                          : null,
                      progress: fraction,
                      child: PackageAvatar(name: name, size: 48),
                    ),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    flex: narrow ? 0 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metricsLine != null
                              ? _stateLabels(l10n, task).join(' • ')
                              : _subtitle(task, l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: failed
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (isActive) ...<Widget>[
                    const SizedBox(width: 8),
                    _TaskStatusReadout(
                      visualPhase: visualPhase,
                      installBusy: installBusy,
                      percent: percent,
                      bytesPerSecond: bps,
                      isStalled: speed?.isStalled ?? false,
                    ),
                  ],
                ],
              ),
              if (metricsLine != null ||
                  (visualPhase == TaskVisualPhase.downloading &&
                      speed?.isStalled == true)) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  [
                    ?metricsLine,
                    if (speed?.isStalled == true) l10n.speedStalled,
                  ].join(' • '),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              if ((isActive && visualPhase != TaskVisualPhase.queued) ||
                  fraction != null) ...<Widget>[
                const SizedBox(height: 10),
                ExpressiveLinearProgress(
                  value: isIndeterminate ? null : fraction,
                  animate:
                      !isPaused && visualPhase != TaskVisualPhase.waitingUser,
                  color: isPaused
                      ? scheme.outline
                      : visualPhase == TaskVisualPhase.waitingUser
                      ? scheme.tertiary
                      : scheme.primary,
                ),
              ],
              if (diagnostic != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  appDiagnosticText(
                    l10n,
                    code: diagnostic.code,
                    message: diagnostic.message,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: diagnostic.severity == 'error'
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (installStatus != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  installStatus!,
                  key: AppKeys.taskInstallStatus(task.taskId),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (task.downloadedFile case final file?)
                SelectableText(
                  file.localPath,
                  style: theme.textTheme.bodySmall,
                ),
              if (onInstall != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      PopupMenuButton<InstallAction>(
                        key: AppKeys.taskAction(task.taskId, 'install-more'),
                        enabled: !installBusy,
                        tooltip: l10n.taskMoreInstallOptions,
                        onSelected: onInstall,
                        itemBuilder: (context) =>
                            <PopupMenuEntry<InstallAction>>[
                              PopupMenuItem<InstallAction>(
                                value: InstallAction.exportSaf,
                                child: Text(l10n.taskSaveTo),
                              ),
                              PopupMenuItem<InstallAction>(
                                value: InstallAction.openExternal,
                                child: Text(l10n.taskOpenWith),
                              ),
                            ],
                      ),
                      if (onOpenPermissionSettings != null)
                        TextButton(
                          key: AppKeys.taskAction(
                            task.taskId,
                            'permission-settings',
                          ),
                          onPressed: installBusy
                              ? null
                              : onOpenPermissionSettings,
                          child: Text(l10n.taskInstallOpenPermissionSettings),
                        ),
                      FilledButton.tonal(
                        key: AppKeys.taskAction(task.taskId, 'install'),
                        onPressed: installBusy
                            ? null
                            : () => onInstall!(InstallAction.install),
                        child: Text(
                          installBusy ? l10n.taskWorking : l10n.taskInstall,
                        ),
                      ),
                    ],
                  ),
                ),
              if (caps.cancel || caps.pause || caps.resume || caps.retry)
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: 4,
                    children: <Widget>[
                      if (caps.pause)
                        TextButton(
                          key: AppKeys.taskAction(task.taskId, 'pause'),
                          onPressed: onPause,
                          child: Text(l10n.pause),
                        ),
                      if (caps.resume)
                        TextButton(
                          key: AppKeys.taskAction(task.taskId, 'resume'),
                          onPressed: onResume,
                          child: Text(l10n.resume),
                        ),
                      if (caps.retry)
                        TextButton(
                          key: AppKeys.taskAction(task.taskId, 'retry'),
                          onPressed: onRetry,
                          child: Text(l10n.retry),
                        ),
                      if (caps.cancel)
                        TextButton(
                          key: AppKeys.taskAction(task.taskId, 'cancel'),
                          onPressed: onCancel,
                          child: Text(l10n.cancel),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Maps known getter and Android installer error codes to plain localized text.
String? describeInstallErrorCode(String? errorCode, {AppLocalizations? l10n}) {
  return switch (errorCode) {
    'installer.unverified_non_https_confirmation_required' =>
      l10n?.taskInstallErrorUnverifiedConfirmationRequired ??
          'Confirmation is required because this APK has no checksum and was not verified over HTTPS.',
    'installer.task_plan_missing' =>
      l10n?.taskInstallErrorPlanMissing ??
          'This download cannot be installed directly. Use “Open with another app” or “Save to…”.',
    'download.integrity_failed' =>
      l10n?.diagDownloadIntegrityFailed ??
          'Downloaded file failed integrity verification and was discarded. Please retry the download.',
    'artifact.sha256_mismatch' =>
      l10n?.taskInstallErrorSha256Mismatch ??
          'The downloaded file failed verification. Please download it again.',
    'installer.task_artifact_missing' || 'artifact_missing' =>
      l10n?.taskInstallErrorArtifactMissing ??
          'The downloaded file is no longer available. Please download it again.',
    'installer.task_artifact_mismatch' =>
      l10n?.taskInstallErrorArtifactChanged ??
          'The downloaded file changed after download. Please download it again.',
    'runtime.task_not_waiting_for_user' =>
      l10n?.taskInstallErrorTaskNotReady ??
          'This download is no longer waiting for installation.',
    'install_permission_required' =>
      l10n?.taskInstallErrorPermissionRequired ??
          'Allow UpgradeAll to install unknown apps in system settings, then try again.',
    'package_name_mismatch' =>
      l10n?.taskInstallErrorPackageMismatch ??
          'This APK does not match the tracked app’s package name and was blocked.',
    'invalid_artifact' =>
      l10n?.taskInstallErrorInvalidArtifact ??
          'The downloaded file is not a valid APK package.',
    'no_handler' =>
      l10n?.taskInstallErrorNoHandler ??
          'No app on this device can open this file.',
    'root_unavailable' =>
      l10n?.taskInstallErrorRootUnavailable ??
          'Root access is unavailable. Choose another installer in Settings.',
    'shizuku_unavailable' || 'shizuku_permission_required' =>
      l10n?.taskInstallErrorShizukuUnavailable ??
          'Shizuku is unavailable or not authorized. Open Shizuku or choose another installer in Settings.',
    _ => null,
  };
}

/// Human-readable status line for a platform install result.
String describeInstallResult(
  PlatformInstallResult result,
  InstallAction action, {
  AppLocalizations? l10n,
}) {
  switch (result.status) {
    case 'success':
      if (action == InstallAction.exportSaf) {
        return l10n?.taskSaved ?? 'Saved to the chosen location.';
      }
      if (result.installer == 'magisk_module') {
        return l10n?.taskModuleInstalled ??
            'Module installed. Reboot to activate it.';
      }
      return l10n?.taskInstalled ?? 'Installed successfully.';
    case 'handed_off':
      return l10n?.taskOpened ?? 'Opened with another app.';
    case 'aborted':
    case 'cancelled':
    case 'canceled':
      if (action == InstallAction.openExternal && l10n != null) {
        return l10n.taskOpenCancelled;
      }
      return action == InstallAction.exportSaf
          ? l10n?.taskSaveCancelled ?? 'Save cancelled.'
          : l10n?.taskInstallCancelled ?? 'Install cancelled.';
    default:
      final mapped = describeInstallErrorCode(result.errorCode, l10n: l10n);
      if (mapped != null) {
        return mapped;
      }
      final prefix = action == InstallAction.exportSaf
          ? l10n?.taskSaveFailed ?? 'Save failed'
          : action == InstallAction.openExternal
          ? l10n?.taskOpenFailed ?? 'Open failed'
          : l10n?.taskInstallFailed ?? 'Install failed';
      final detail = result.message?.trim();
      if (detail == null ||
          detail.isEmpty ||
          detail.startsWith('GetterBridgeException')) {
        return '$prefix.';
      }
      return l10n == null
          ? '$prefix: $detail'
          : l10n.taskFailureDetail(prefix, detail);
  }
}

class _TaskStatusReadout extends StatelessWidget {
  const _TaskStatusReadout({
    required this.visualPhase,
    this.installBusy = false,
    required this.percent,
    required this.bytesPerSecond,
    required this.isStalled,
  });

  final TaskVisualPhase visualPhase;
  final int? percent;
  final double? bytesPerSecond;
  final bool isStalled;
  final bool installBusy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasSpeed =
        bytesPerSecond != null &&
        bytesPerSecond!.isFinite &&
        bytesPerSecond! > 0;

    if (percent != null && visualPhase == TaskVisualPhase.downloading) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Text(
            l10n.percent(percent!),
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          if (hasSpeed)
            Text(
              formatSpeed(bytesPerSecond!),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            )
          else if (isStalled)
            Text(
              l10n.speedStalled,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        installBusy && visualPhase == TaskVisualPhase.waitingUser
            ? l10n.taskInstalling
            : taskVisualPhaseLabel(visualPhase, l10n),
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
