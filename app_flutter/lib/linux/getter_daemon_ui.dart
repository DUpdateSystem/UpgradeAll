import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/widgets.dart';
import 'getter_daemon_config.dart';

/// Bridge error code reported when no getter daemon runs and
/// `daemon.auto_start` is off.
const String getterDaemonNotRunningCode = 'daemon.not_running';

bool isGetterDaemonNotRunning(Object? error) =>
    error is GetterBridgeException &&
    error.error.code == getterDaemonNotRunningCode;

/// Empty state shown when the getter daemon is not running and automatic
/// start is disabled: explains the situation, offers "Start once", and hints
/// at running `getter daemon` or a service manager.
class GetterDaemonNotRunningView extends StatefulWidget {
  const GetterDaemonNotRunningView({super.key, this.onStarted});

  /// Called after the daemon was started; defaults to reloading the snapshot.
  final VoidCallback? onStarted;

  @override
  State<GetterDaemonNotRunningView> createState() =>
      _GetterDaemonNotRunningViewState();
}

class _GetterDaemonNotRunningViewState
    extends State<GetterDaemonNotRunningView> {
  bool _starting = false;
  String? _error;

  Future<void> _startOnce() async {
    final shell = ShellScope.read(context);
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      await startGetterDaemonOnce();
      if (!mounted) return;
      if (widget.onStarted case final callback?) {
        callback();
      } else {
        shell.reloadSnapshot();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final error = _error;
    return StateView(
      key: const ValueKey<String>('getter-daemon-not-running'),
      icon: Icons.power_settings_new_outlined,
      title: l10n.getterDaemonNotRunning,
      body: error == null
          ? '${l10n.getterDaemonNotRunningBody}\n\n${l10n.getterDaemonStartHint}'
          : '${l10n.getterDaemonNotRunningBody}\n\n${l10n.getterDaemonStartHint}\n\n'
                '${l10n.getterDaemonStartFailed(error)}',
      action: FilledButton.icon(
        key: const ValueKey<String>('getter-daemon-start-once'),
        onPressed: _starting ? null : _startOnce,
        icon: _starting
            ? SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.onPrimary,
                ),
              )
            : const Icon(Icons.play_arrow),
        label: Text(l10n.getterDaemonStartOnce),
      ),
    );
  }
}

/// Desktop settings: getter's `daemon.auto_start` and the Web UI port.
class GetterDaemonSettingsSection extends StatefulWidget {
  const GetterDaemonSettingsSection({super.key, required this.narrow});

  final bool narrow;

  @override
  State<GetterDaemonSettingsSection> createState() =>
      _GetterDaemonSettingsSectionState();
}

class _GetterDaemonSettingsSectionState
    extends State<GetterDaemonSettingsSection> {
  late bool _autoStart = readGetterDaemonAutoStart();
  late int? _port = readWebuiPort();

  Future<void> _setAutoStart(bool value) async {
    try {
      writeGetterDaemonAutoStart(value);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    setState(() => _autoStart = readGetterDaemonAutoStart());
  }

  Future<void> _editPort() async {
    final result = await showDialog<_PortChoice>(
      context: context,
      builder: (context) => _WebuiPortDialog(initial: _port),
    );
    if (result == null || !mounted) return;
    try {
      writeWebuiPort(result.port);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text('$error')));
      return;
    }
    setState(() => _port = readWebuiPort());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SwitchListTile(
          key: const ValueKey<String>('settings-getter-daemon-auto-start'),
          secondary: widget.narrow
              ? null
              : const Icon(Icons.settings_power_outlined),
          title: Text(l10n.getterDaemonAutoStart),
          subtitle: Text(l10n.getterDaemonAutoStartBody),
          value: _autoStart,
          onChanged: _setAutoStart,
        ),
        ListTile(
          key: const ValueKey<String>('settings-webui-port'),
          leading: widget.narrow ? null : const Icon(Icons.lan_outlined),
          title: Text(l10n.webuiPort),
          subtitle: Text(l10n.webuiPortBody),
          trailing: Text(
            '${_port ?? defaultWebuiPort}',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          onTap: _editPort,
        ),
      ],
    );
  }
}

class _PortChoice {
  const _PortChoice(this.port);

  /// Null restores the default port.
  final int? port;
}

class _WebuiPortDialog extends StatefulWidget {
  const _WebuiPortDialog({required this.initial});

  final int? initial;

  @override
  State<_WebuiPortDialog> createState() => _WebuiPortDialogState();
}

class _WebuiPortDialogState extends State<_WebuiPortDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.initial ?? defaultWebuiPort}',
  );
  bool _invalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final port = int.tryParse(_controller.text.trim());
    if (port == null || port < 1 || port > 65535) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(_PortChoice(port));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey<String>('webui-port-dialog'),
      title: Text(l10n.webuiPort),
      content: TextField(
        key: const ValueKey<String>('webui-port-input'),
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: <TextInputFormatter>[
          FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
          helperText: l10n.webuiPortBody,
          helperMaxLines: 3,
          errorText: _invalid ? l10n.webuiPortInvalid : null,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        TextButton(
          key: const ValueKey<String>('webui-port-default'),
          onPressed: () => Navigator.of(context).pop(const _PortChoice(null)),
          child: Text(l10n.webuiPortUseDefault),
        ),
        FilledButton(
          key: const ValueKey<String>('webui-port-save'),
          onPressed: _submit,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
