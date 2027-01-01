import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app/app_settings.dart';
import '../app/runtime_tasks_store.dart';
import '../app/services.dart';
import '../data/task_install.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/self_install_policy.dart';
import '../shared/uninstall_dialog.dart';
import 'windows_self.dart';
import 'windows_uninstall_backend.dart';

export 'windows_uninstall_backend.dart' show WindowsUninstallBackend;

/// Backend for the current platform, or null where none is implemented yet.
UninstallBackend? defaultUninstallBackend() {
  if (Platform.isWindows) return WindowsUninstallBackend();
  return null;
}

/// Whether the startup install prompt should be shown for [running].
bool shouldPromptWindowsInstall(
  RunningWindowsApp? running, {
  required bool dismissed,
  bool selfInstallDisabled = false,
}) =>
    running != null &&
    !running.isInstalledCopy &&
    !dismissed &&
    !selfInstallDisabled;

enum _InstallChoice { install, notNow, never }

/// Startup prompt and self-update handling for Windows builds.
class WindowsSelfHost extends StatefulWidget {
  const WindowsSelfHost({super.key, required this.child, this.detect});

  final Widget child;

  /// Test hook replacing [RunningWindowsApp.detect].
  final Future<RunningWindowsApp?> Function()? detect;

  @override
  State<WindowsSelfHost> createState() => _WindowsSelfHostState();
}

class _WindowsSelfHostState extends State<WindowsSelfHost> {
  RunningWindowsApp? _running;
  bool _started = false;
  RuntimeTasksStore? _tasks;
  final Set<String> _handledTasks = <String>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_init());
  }

  Future<void> _init() async {
    final running = await (widget.detect ?? RunningWindowsApp.detect)();
    if (running == null || !mounted) return;
    _running = running;
    final tasks = AppServices.maybeOf(context)?.tasks;
    _tasks = tasks;
    tasks?.addListener(_onTasksChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _tasks?.removeListener(_onTasksChanged);
    super.dispose();
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(
      context,
    )?.showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _maybePrompt() async {
    if (!mounted) return;
    final settings = AppSettingsScope.of(context);
    if (!shouldPromptWindowsInstall(
      _running,
      dismissed: settings.windowsInstallPromptDismissed,
      selfInstallDisabled: selfInstallDisabledByEnvironment,
    )) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<_InstallChoice>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey<String>('windows-install-prompt'),
        title: Text(l10n.windowsInstallTitle),
        content: Text(l10n.windowsInstallBody),
        actions: <Widget>[
          TextButton(
            key: const ValueKey<String>('windows-install-never'),
            onPressed: () => Navigator.pop(context, _InstallChoice.never),
            child: Text(l10n.windowsInstallDontAskAgain),
          ),
          TextButton(
            key: const ValueKey<String>('windows-install-not-now'),
            onPressed: () => Navigator.pop(context, _InstallChoice.notNow),
            child: Text(l10n.windowsInstallNotNow),
          ),
          FilledButton(
            key: const ValueKey<String>('windows-install-confirm'),
            onPressed: () => Navigator.pop(context, _InstallChoice.install),
            child: Text(l10n.windowsInstallAction),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _InstallChoice.never:
        settings.dismissWindowsInstallPrompt();
      case _InstallChoice.install:
        await _install();
      case _InstallChoice.notNow || null:
        break;
    }
  }

  /// Downloads the latest per-user installer for this architecture, verifies
  /// it, schedules it to run silently after this process exits, and exits.
  Future<void> _install() async {
    final l10n = AppLocalizations.of(context);
    if (selfInstallDisabledByEnvironment) {
      _message(l10n.selfInstallManagedExternally);
      return;
    }
    _message(l10n.windowsInstalling);
    try {
      final installer = await downloadLatestWindowsInstaller(
        arch: windowsArchName(),
      );
      await scheduleSilentInstaller(
        installer,
        executablePath: _running?.executablePath,
      );
    } on SelfInstallDisabledException {
      _message(l10n.selfInstallManagedExternally);
      return;
    } catch (error) {
      _message(l10n.windowsInstallFailed('$error'));
      return;
    }
    exit(0);
  }

  void _onTasksChanged() {
    final running = _running;
    final tasks = _tasks;
    if (running == null || tasks == null) return;
    for (final task in tasks.tasks) {
      if (task.packageId != windowsSelfPackageId) continue;
      final downloaded = task.downloadedFile;
      if (downloaded == null || downloaded.localPath.trim().isEmpty) continue;
      final ready =
          isTaskWaitingForInstall(task) ||
          task.status == 'completed' ||
          task.status == 'succeeded';
      if (!ready || !_handledTasks.add(task.taskId)) continue;
      unawaited(_applyUpdate(downloaded));
    }
  }

  Future<void> _applyUpdate(RuntimeDownloadedFile downloaded) async {
    final l10n = AppLocalizations.of(context);
    final running = _running;
    if (selfInstallDisabledByEnvironment &&
        (running == null ||
            isRunningSelfPath(
              running.executablePath,
              runningPaths: <String>[running.executablePath],
            ))) {
      _message(l10n.selfInstallManagedExternally);
      return;
    }
    final verdict = await verifyWindowsInstaller(
      downloaded.localPath,
      expectedSha256: downloaded.sha256,
    );
    if (verdict == InstallerVerification.mismatch) {
      _message(l10n.windowsUpdateVerificationFailed);
      return;
    }
    try {
      await scheduleSilentInstaller(
        downloaded.localPath,
        executablePath: _running?.executablePath,
      );
    } on SelfInstallDisabledException {
      _message(l10n.selfInstallManagedExternally);
      return;
    } catch (error) {
      _message(l10n.windowsInstallFailed('$error'));
      return;
    }
    _message(l10n.windowsUpdatingRestart);
    // Give the message a moment, then exit so the installer can replace files.
    await Future<void>.delayed(const Duration(seconds: 2));
    exit(0);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
