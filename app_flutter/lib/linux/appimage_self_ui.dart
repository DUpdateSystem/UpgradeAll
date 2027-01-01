import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app/app_settings.dart';
import '../app/services.dart';
import '../app/runtime_tasks_store.dart';
import '../data/task_install.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import '../maintenance/linux_user_data.dart';
import '../shared/self_install_policy.dart';
import '../shared/uninstall_dialog.dart';
import 'appimage_self.dart';

/// Whether the startup install prompt should be shown for [running].
bool shouldPromptAppImageInstall(
  RunningAppImage? running, {
  required bool dismissed,
  bool selfInstallDisabled = false,
}) =>
    running != null &&
    !running.isInstalledCopy &&
    !dismissed &&
    !selfInstallDisabled;

enum _InstallChoice { install, notNow, never }

/// Startup prompt and self-update handling for Linux AppImage builds.
class AppImageSelfHost extends StatefulWidget {
  const AppImageSelfHost({super.key, required this.child, this.detect});

  final Widget child;

  /// Test hook replacing [RunningAppImage.detect].
  final RunningAppImage? Function()? detect;

  @override
  State<AppImageSelfHost> createState() => _AppImageSelfHostState();
}

class _AppImageSelfHostState extends State<AppImageSelfHost> {
  RunningAppImage? _running;
  bool _promptScheduled = false;
  RuntimeTasksStore? _tasks;
  final Set<String> _handledTasks = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_promptScheduled) return;
    _promptScheduled = true;
    _running = (widget.detect ?? RunningAppImage.detect)();
    final running = _running;
    if (running == null) return;
    final tasks = AppServices.maybeOf(context)?.tasks;
    _tasks = tasks;
    tasks?.addListener(_onTasksChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
  }

  @override
  void dispose() {
    _tasks?.removeListener(_onTasksChanged);
    super.dispose();
  }

  Future<void> _maybePrompt() async {
    if (!mounted) return;
    final settings = AppSettingsScope.of(context);
    if (!shouldPromptAppImageInstall(
      _running,
      dismissed: settings.appImageInstallPromptDismissed,
      selfInstallDisabled: selfInstallDisabledByEnvironment,
    )) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<_InstallChoice>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey<String>('appimage-install-prompt'),
        title: Text(l10n.appImageInstallTitle),
        content: Text(l10n.appImageInstallBody),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('appimage-install-never'),
            onPressed: () => Navigator.pop(context, _InstallChoice.never),
            child: Text(l10n.appImageInstallDontAskAgain),
          ),
          TextButton(
            key: const ValueKey<String>('appimage-install-not-now'),
            onPressed: () => Navigator.pop(context, _InstallChoice.notNow),
            child: Text(l10n.appImageInstallNotNow),
          ),
          FilledButton(
            key: const ValueKey<String>('appimage-install-confirm'),
            onPressed: () => Navigator.pop(context, _InstallChoice.install),
            child: Text(l10n.appImageInstallAction),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _InstallChoice.never:
        settings.dismissAppImageInstallPrompt();
      case _InstallChoice.install:
        await _install(_running!);
      case _InstallChoice.notNow || null:
        break;
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _install(RunningAppImage running) async {
    final l10n = AppLocalizations.of(context);
    if (selfInstallDisabledByEnvironment) {
      _message(l10n.selfInstallManagedExternally);
      return;
    }
    try {
      await installRunningAppImage(running);
    } catch (error) {
      _message(l10n.appImageInstallFailed('$error'));
      return;
    }
    if (!mounted) return;
    final launch = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.appImageInstalledTitle),
        content: Text(l10n.appImageInstalledBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.appImageInstalledLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.appImageInstalledLaunch),
          ),
        ],
      ),
    );
    if (launch == true) {
      await launchInstalledAppImage(running.paths);
      exit(0);
    }
  }

  void _onTasksChanged() {
    final running = _running;
    final tasks = _tasks;
    if (running == null || tasks == null) return;
    for (final task in tasks.tasks) {
      if (task.packageId != appImageSelfPackageId) continue;
      final downloaded = task.downloadedFile;
      if (downloaded == null || downloaded.localPath.trim().isEmpty) continue;
      final ready =
          isTaskWaitingForInstall(task) ||
          task.status == 'completed' ||
          task.status == 'succeeded';
      if (!ready || !_handledTasks.add(task.taskId)) continue;
      unawaited(_applyUpdate(running, downloaded));
    }
  }

  Future<void> _applyUpdate(
    RunningAppImage running,
    RuntimeDownloadedFile downloaded,
  ) async {
    final l10n = AppLocalizations.of(context);
    // Self-updates always replace the running AppImage.
    if (selfInstallDisabledByEnvironment &&
        isRunningSelfPath(
          running.updateTarget,
          runningPaths: <String>[running.path],
        )) {
      _message(l10n.selfInstallManagedExternally);
      return;
    }
    final AppImageReplaceOutcome outcome;
    try {
      outcome = await replaceAppImage(
        downloadedPath: downloaded.localPath,
        target: running.updateTarget,
        expectedSha256: downloaded.sha256,
      );
    } on SelfInstallDisabledException {
      _message(l10n.selfInstallManagedExternally);
      return;
    }
    switch (outcome) {
      case AppImageReplaceOutcome.replaced:
        _message(l10n.appImageUpdatedRestart);
      case AppImageReplaceOutcome.notWritable:
        _message(l10n.appImageUpdateNotWritable);
      case AppImageReplaceOutcome.verificationFailed:
        _message(l10n.appImageUpdateVerificationFailed);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Settings entry that removes the installed AppImage, desktop entry and icon.
class AppImageUninstallTile extends StatefulWidget {
  const AppImageUninstallTile({
    super.key,
    this.detect,
    this.deleteUserData,
    this.narrow = false,
  });

  final RunningAppImage? Function()? detect;

  /// Test hook replacing [deleteLinuxUserData].
  final Future<void> Function()? deleteUserData;
  final bool narrow;

  @override
  State<AppImageUninstallTile> createState() => _AppImageUninstallTileState();
}

class _AppImageUninstallTileState extends State<AppImageUninstallTile> {
  RunningAppImage? _running;

  @override
  void initState() {
    super.initState();
    _running = (widget.detect ?? RunningAppImage.detect)();
  }

  Future<void> _uninstall() async {
    final running = _running;
    if (running == null) return;
    final l10n = AppLocalizations.of(context);
    final choice = await showUninstallConfirmDialog(
      context,
      body: l10n.uninstallSelfLinuxBody,
    );
    if (choice == null) return;
    try {
      await uninstallInstalledAppImage(running.paths);
      if (choice.deleteUserData) {
        await (widget.deleteUserData ?? deleteLinuxUserData)();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l10n.uninstallSelfFailed('$error'))),
      );
      return;
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(l10n.appImageUninstalled)));
  }

  @override
  Widget build(BuildContext context) {
    final running = _running;
    if (running == null || !running.paths.isInstalled) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const ValueKey<String>('appimage-uninstall'),
      leading: widget.narrow ? null : const Icon(Icons.delete_outline),
      title: Text(l10n.uninstallSelf),
      subtitle: Text(l10n.uninstallSelfSubtitle),
      onTap: _uninstall,
    );
  }
}
