import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_shell.dart';
import '../../app/runtime_tasks_store.dart';
import '../../app/services.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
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
    required this.onCancel,
    required this.onPause,
    required this.onResume,
    required this.onRetry,
  });

  final RuntimeTaskSnapshot task;
  final String name;
  final VoidCallback onCancel;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final progress = task.progress;
    final total = progress?.total;
    final value = progress != null && total != null && total > 0
        ? (progress.current / total).clamp(0.0, 1.0)
        : null;
    final running = !isTaskFinished(task.status) && task.status != 'queued';
    final failed = task.status == 'failed';
    final caps = task.capabilities;
    final diagnostic = task.currentDiagnostic;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        key: AppKeys.downloadTaskRow(task.taskId),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  PackageAvatar(name: name),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(name, style: theme.textTheme.titleMedium),
                        Text(
                          runtimeTaskSubtitle(task, l10n),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: failed
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (running || value != null) ...<Widget>[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: LinearProgressIndicator(
                    value: value,
                    borderRadius: BorderRadius.circular(4),
                  ),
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
