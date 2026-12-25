import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/download_speed_estimator.dart';
import '../../shared/expressive_progress.dart';
import '../../shared/package_display.dart';
import '../../shared/widgets.dart';

/// Getter runtime tasks: downloads, installs and user confirmations.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  Map<String, String> _names = const <String, String>{};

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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('$error')));
      }
    }
    await store.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final getter = AppServices.of(context).getter;
    final store = AppServices.of(context).tasks;
    return Scaffold(
      key: AppKeys.downloadsRoute,
      appBar: AppBar(
        title: Text(l10n.navTasks),
        actions: shellAppBarActions(
          context,
          leading: <Widget>[
            IconButton(
              key: AppKeys.cleanTasks,
              tooltip: l10n.clearFinished,
              icon: const Icon(Icons.clear_all),
              onPressed: () async {
                await getter.cleanRuntimeTasks();
                await store.refresh();
              },
            ),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (!store.loaded) return const StateView.loading();
          if (store.error != null) {
            return StateView(
              icon: Icons.cloud_off,
              textKey: AppKeys.downloadsEmpty,
              title: l10n.tasksUnavailable,
              body: '${store.error}',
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
          final active = tasks.where((t) => !isTaskFinished(t.status)).toList();
          final finished = tasks
              .where((t) => isTaskFinished(t.status))
              .toList();
          return ReadableWidth(
            child: ListView(
              key: AppKeys.downloadsList,
              padding: const EdgeInsets.only(bottom: 32),
              children: <Widget>[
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
  });

  final RuntimeTaskSnapshot task;
  final String name;
  final DownloadSpeedSample? speed;
  final VoidCallback onCancel;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRetry;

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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        key: AppKeys.downloadTaskRow(task.taskId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  PlayStoreAvatarProgress(
                    size: 48,
                    phase: isActive ? visualPhase : null,
                    progress: fraction,
                    child: PackageAvatar(name: name, size: 48),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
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
                              ? '${task.status} • ${task.phase.category}'
                              : runtimeTaskSubtitle(task, l10n),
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
                  diagnostic.message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: diagnostic.severity == 'error'
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ],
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

class _TaskStatusReadout extends StatelessWidget {
  const _TaskStatusReadout({
    required this.visualPhase,
    required this.percent,
    required this.bytesPerSecond,
    required this.isStalled,
  });

  final TaskVisualPhase visualPhase;
  final int? percent;
  final double? bytesPerSecond;
  final bool isStalled;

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
        taskVisualPhaseLabel(visualPhase, l10n),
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
