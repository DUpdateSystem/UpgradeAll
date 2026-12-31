import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import 'tasks_page.dart';

/// Unified inline `进行中` (In progress) + recent/failed tasks section
/// rendered at the top of the unified Library view.
///
/// Preserves Google Play style [PlayStoreAvatarProgress] circular progress ring,
/// Material 3 [ExpressiveLinearProgress], live EMA download speed & byte
/// metrics, resumable HTTP Range download controls (Pause/Resume keeping
/// `.part` files), Retry, Cancel, and Android install handoff.
class InlineTasksSection extends StatefulWidget {
  const InlineTasksSection({
    super.key,
    required this.namesByPackageId,
  });

  final Map<String, String> namesByPackageId;

  @override
  State<InlineTasksSection> createState() => _InlineTasksSectionState();
}

class _InlineTasksSectionState extends State<InlineTasksSection> {
  final Map<String, String> _installStatus = <String, String>{};
  final Set<String> _installing = <String>{};
  final Map<String, bool> _permissionNeeded = <String, bool>{};
  RuntimeTaskSnapshot? _awaitingPermissionSettings;
  bool _refreshInstalledStateOnResume = false;
  bool _recentExpanded = false;
  late final AppLifecycleListener _lifecycleListener;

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
        ShellScope.maybeRead(context)?.reloadSnapshot();
        AppServices.of(context).tasks.refresh();
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(summary)),
    );
    await store.refresh();
    if (!mounted) return;
    if (result.status == 'success' && action == InstallAction.install) {
      ShellScope.maybeRead(context)?.reloadSnapshot();
    } else if (result.status == 'handed_off' || result.status == 'launched') {
      _refreshInstalledStateOnResume = true;
    }
  }

  Future<void> _openPermissionSettings(RuntimeTaskSnapshot task) async {
    final host = AppServices.of(context).hostBridge;
    if (host is! InstallPermissionHost) return;
    _awaitingPermissionSettings = task;
    try {
      final opened = await (host as InstallPermissionHost)
          .openInstallPermissionSettings();
      if (!opened && mounted) {
        _awaitingPermissionSettings = null;
      }
    } catch (_) {
      _awaitingPermissionSettings = null;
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
  Widget build(BuildContext context) {
    final store = AppServices.of(context).tasks;
    final getter = AppServices.of(context).getter;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final tasks = store.tasks;
        if (tasks.isEmpty) return const SizedBox.shrink();

        final active = tasks
            .where((t) => !isTaskFinished(t.status) || t.status == 'failed')
            .toList(growable: false);
        final finished = tasks
            .where((t) => isTaskFinished(t.status) && t.status != 'failed')
            .toList(growable: false);

        return Column(
          key: AppKeys.libraryInProgressSection,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (active.isNotEmpty) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.libraryInProgressHeader(active.length),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (tasks.any((t) => isTaskFinished(t.status)))
                      TextButton.icon(
                        key: AppKeys.cleanTasks,
                        onPressed: () async {
                          await getter.cleanRuntimeTasks();
                          await store.refresh();
                        },
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: Text(l10n.clearFinished),
                      ),
                  ],
                ),
              ),
              for (final task in active)
                _buildTaskCard(context, getter, store, task),
            ],
            if (finished.isNotEmpty) ...<Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 12, 4),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () =>
                            setState(() => _recentExpanded = !_recentExpanded),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: <Widget>[
                              Flexible(
                                child: Text(
                                  l10n.libraryRecentTasksHeader(finished.length),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _recentExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 18,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (active.isEmpty)
                      TextButton.icon(
                        key: AppKeys.cleanTasks,
                        onPressed: () async {
                          await getter.cleanRuntimeTasks();
                          await store.refresh();
                        },
                        icon: const Icon(Icons.clear_all, size: 18),
                        label: Text(l10n.clearFinished),
                      ),
                  ],
                ),
              ),
              if (_recentExpanded)
                for (final task in finished)
                  _buildTaskCard(context, getter, store, task),
            ],
          ],
        );
      },
    );
  }

  Widget _buildTaskCard(
    BuildContext context,
    GetterAdapter getter,
    RuntimeTasksStore store,
    RuntimeTaskSnapshot task,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name =
        widget.namesByPackageId[task.packageId] ??
        task.packageId;
    final speed = store.speedForTask(task.taskId);
    final normalized = normalizeTaskProgress(task.progress);
    final fraction = normalized?.fraction;
    final visualPhase = resolveTaskVisualPhase(task);
    final isActive = isTaskVisualPhaseActive(visualPhase);
    final isIndeterminate = isTaskVisualPhaseIndeterminate(visualPhase);
    final isPaused = visualPhase == TaskVisualPhase.paused;
    final failed = task.status == 'failed';
    final caps = task.capabilities;
    final installBusy = _installing.contains(task.taskId);
    final installStatus = _installStatus[task.taskId];
    final installInProgress =
        installBusy && visualPhase == TaskVisualPhase.waitingUser;
    final metricsLine = visualPhase == TaskVisualPhase.downloading
        ? formatTransferMetrics(
            normalized: normalized,
            l10n: l10n,
            bytesPerSecond: speed?.bytesPerSecond,
            eta: speed?.eta,
          )
        : null;
    final subtitle = runtimeTaskSubtitle(task, l10n);
    final narrow = narrowWindow(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrow ? 8 : 16, vertical: 4),
      child: Card(
        key: AppKeys.downloadTaskRow(task.taskId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  if (!narrow) ...<Widget>[
                    PlayStoreAvatarProgress(
                      size: 40,
                      phase: visualPhase,
                      progress: fraction,
                      child: PackageAvatar(name: name),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metricsLine ?? subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: failed
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: installInProgress
                        ? l10n.taskInstalling
                        : (visualPhase == TaskVisualPhase.downloading &&
                              fraction != null)
                        ? '${(fraction * 100).round()}%'
                        : taskVisualPhaseLabel(visualPhase, l10n),
                    tone: failed
                        ? StatusTone.error
                        : isPaused
                        ? StatusTone.tertiary
                        : visualPhase == TaskVisualPhase.completed
                        ? StatusTone.primary
                        : StatusTone.neutral,
                  ),
                ],
              ),
              if ((isActive && visualPhase != TaskVisualPhase.queued) ||
                  fraction != null) ...<Widget>[
                const SizedBox(height: 10),
                ExpressiveLinearProgress(
                  value: isIndeterminate ? null : fraction,
                  animate:
                      !isPaused &&
                      visualPhase != TaskVisualPhase.waitingUser &&
                      visualPhase != TaskVisualPhase.queued,
                  color: isPaused
                      ? scheme.outline
                      : visualPhase == TaskVisualPhase.waitingUser
                      ? scheme.tertiary
                      : null,
                ),
              ],
              if (installStatus != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  installStatus,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: <Widget>[
                  if (AppServices.of(context).hostBridge != null &&
                      isTaskWaitingForInstall(task)) ...<Widget>[
                    PopupMenuButton<InstallAction>(
                      key: AppKeys.taskAction(task.taskId, 'install-more'),
                      enabled: !installBusy,
                      tooltip: l10n.taskMoreInstallOptions,
                      onSelected: (action) => _install(task, action),
                      itemBuilder: (context) => <PopupMenuEntry<InstallAction>>[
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
                    if (_permissionNeeded.containsKey(task.taskId) &&
                        AppServices.of(context).hostBridge
                            is InstallPermissionHost)
                      TextButton(
                        key: AppKeys.taskAction(
                          task.taskId,
                          'permission-settings',
                        ),
                        onPressed: installBusy
                            ? null
                            : () => _openPermissionSettings(task),
                        child: Text(l10n.taskInstallOpenPermissionSettings),
                      ),
                    FilledButton.tonalIcon(
                      key: AppKeys.taskAction(task.taskId, 'install'),
                      onPressed: installBusy
                          ? null
                          : () => _install(task, InstallAction.install),
                      icon: const Icon(Icons.install_mobile, size: 18),
                      label: Text(
                        installBusy ? l10n.taskWorking : l10n.taskInstall,
                      ),
                    ),
                  ],
                  if (caps.pause)
                    OutlinedButton.icon(
                      key: AppKeys.taskAction(task.taskId, 'pause'),
                      onPressed: () =>
                          _run(() => getter.pauseRuntimeTask(task.taskId)),
                      icon: const Icon(Icons.pause, size: 18),
                      label: Text(l10n.pause),
                    ),
                  if (caps.resume)
                    FilledButton.tonalIcon(
                      key: AppKeys.taskAction(task.taskId, 'resume'),
                      onPressed: () =>
                          _run(() => getter.resumeRuntimeTask(task.taskId)),
                      icon: const Icon(Icons.play_arrow, size: 18),
                      label: Text(l10n.resume),
                    ),
                  if (caps.retry)
                    FilledButton.tonalIcon(
                      key: AppKeys.taskAction(task.taskId, 'retry'),
                      onPressed: () =>
                          _run(() => getter.retryRuntimeTask(task.taskId)),
                      icon: const Icon(Icons.refresh, size: 18),
                      label: Text(l10n.retry),
                    ),
                  if (caps.cancel)
                    TextButton(
                      key: AppKeys.taskAction(task.taskId, 'cancel'),
                      onPressed: () =>
                          _run(() => getter.cancelRuntimeTask(task.taskId)),
                      child: Text(l10n.cancel),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
