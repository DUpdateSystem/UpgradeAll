import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/host_bridge_client.dart';
import '../../data/provider_setup_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';

/// Shared helper to map [SetupPrivacyLevel] to its localized label & tone.
(String, StatusTone) setupPrivacyDisplay(
  SetupPrivacyLevel level,
  AppLocalizations l10n,
) {
  return switch (level) {
    SetupPrivacyLevel.none => (l10n.setupPrivacyNone, StatusTone.primary),
    SetupPrivacyLevel.anonymous => (
      l10n.setupPrivacyAnonymous,
      StatusTone.primary,
    ),
    SetupPrivacyLevel.account => (
      l10n.setupPrivacyAccount,
      StatusTone.tertiary,
    ),
  };
}

/// Shared helper to map [SetupStatusState] to its localized label & tone.
(String, StatusTone) setupStatusDisplay(
  SetupStatusState state,
  AppLocalizations l10n,
) {
  return switch (state) {
    SetupStatusState.ready => (l10n.setupStateReady, StatusTone.primary),
    SetupStatusState.unconfigured => (
      l10n.setupStateUnconfigured,
      StatusTone.neutral,
    ),
    SetupStatusState.needsReauth => (
      l10n.setupStateNeedsReauth,
      StatusTone.tertiary,
    ),
    SetupStatusState.rateLimited => (
      l10n.setupStateRateLimited,
      StatusTone.error,
    ),
    SetupStatusState.needsRoot => (
      l10n.setupStateNeedsRoot,
      StatusTone.tertiary,
    ),
    SetupStatusState.unavailable => (
      l10n.setupStateUnavailable,
      StatusTone.neutral,
    ),
    SetupStatusState.error => (l10n.setupStateError, StatusTone.error),
  };
}

/// Opens the unified finite-step setup flow for [descriptor] in a Material 3
/// modal bottom sheet.
///
/// Returns the latest [SetupStatus] when the sheet closes (if updated), or
/// `null` when dismissed unchanged.
Future<SetupStatus?> showProviderSetupSheet(
  BuildContext context, {
  required ProviderSetupRpcClient client,
  required SetupDescriptor descriptor,
  HostBridgeClient hostBridge = const MethodChannelHostBridgeClient(),
  String? initialMode,
  SetupTransitionResult? initialTransition,
}) {
  return showModalBottomSheet<SetupStatus?>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ProviderSetupSheet(
      client: client,
      descriptor: descriptor,
      hostBridge: hostBridge,
      initialMode: initialMode,
      initialTransition: initialTransition,
    ),
  );
}

class _ProviderSetupSheet extends StatefulWidget {
  const _ProviderSetupSheet({
    required this.client,
    required this.descriptor,
    required this.hostBridge,
    this.initialMode,
    this.initialTransition,
  });

  final ProviderSetupRpcClient client;
  final SetupDescriptor descriptor;
  final HostBridgeClient hostBridge;
  final String? initialMode;
  final SetupTransitionResult? initialTransition;

  @override
  State<_ProviderSetupSheet> createState() => _ProviderSetupSheetState();
}

class _ProviderSetupSheetState extends State<_ProviderSetupSheet> {
  SetupTransitionResult? _current;
  String? _activeSessionId;
  String _mode = '';
  bool _busy = false;
  bool _completed = false;
  String? _transportError;
  String? _notice;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTransition;
    if (initial != null) {
      _current = initial;
      _activeSessionId = initial.sessionId;
      _mode = initial.mode;
      _completed = initial.step.isTerminal;
    } else {
      final preferred =
          widget.initialMode ?? widget.descriptor.preferredMode?.id ?? '';
      _mode = preferred;
      _startMode(preferred);
    }
  }

  @override
  void dispose() {
    final sessionId = _activeSessionId;
    if (!_completed && sessionId != null && sessionId.isNotEmpty) {
      // Best-effort cleanup of abandoned in-memory session.
      widget.client.cancel(sessionId).catchError((_) => false);
    }
    super.dispose();
  }

  Future<void> _startMode(String mode) async {
    final previousSession = _activeSessionId;
    if (previousSession != null && previousSession.isNotEmpty) {
      _activeSessionId = null;
      await widget.client.cancel(previousSession).catchError((_) => false);
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _transportError = null;
      _notice = null;
      _mode = mode;
    });
    try {
      final result = await widget.client.start(
        widget.descriptor.providerId,
        mode: mode.isEmpty ? null : mode,
      );
      if (!mounted) return;
      setState(() {
        _current = result;
        _activeSessionId = result.sessionId;
        _mode = result.mode;
        _completed = result.step.isTerminal;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _transportError = '$error';
        _busy = false;
      });
    }
  }

  Future<void> _submit(Map<String, Object?> input) async {
    final sessionId = _activeSessionId;
    if (sessionId == null || sessionId.isEmpty) {
      await _startMode(_mode);
      return;
    }
    setState(() {
      _busy = true;
      _transportError = null;
      _notice = null;
    });
    try {
      final result = await widget.client.submit(sessionId, input);
      if (!mounted) return;
      setState(() {
        _current = result;
        _activeSessionId = result.sessionId;
        _mode = result.mode;
        _completed = result.step.isTerminal;
        _busy = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _transportError = '$error';
        _busy = false;
      });
    }
  }

  Future<void> _resetProvider() async {
    setState(() {
      _busy = true;
      _transportError = null;
      _notice = null;
    });
    try {
      final result = await widget.client.reset(widget.descriptor.providerId);
      if (!mounted) return;
      _activeSessionId = null;
      Navigator.of(context).pop(result.status);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _transportError = '$error';
        _busy = false;
      });
    }
  }

  Future<void> _pickSwitchMode() async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(AppLocalizations.of(context).setupSwitchMode),
        children: <Widget>[
          for (final mode in widget.descriptor.modes)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(mode.id),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(mode.title),
                        if (mode.riskNote != null)
                          Text(
                            mode.riskNote!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: setupPrivacyDisplay(
                      mode.privacyLevel,
                      AppLocalizations.of(context),
                    ).$1,
                    tone: setupPrivacyDisplay(
                      mode.privacyLevel,
                      AppLocalizations.of(context),
                    ).$2,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (chosen != null && mounted) {
      await _startMode(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final current = _current;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SafeArea(
      key: AppKeys.providerSetupSheet,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + viewInsets.bottom),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 620),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            widget.descriptor.displayName,
                            style: theme.textTheme.titleLarge,
                          ),
                          Text(
                            widget.descriptor.providerId,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: AppKeys.providerSetupCancel,
                      tooltip: l10n.setupClose,
                      onPressed: () =>
                          Navigator.of(context).pop(_current?.status),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_notice != null) ...<Widget>[
                  Card(
                    color: theme.colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _notice!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_transportError != null) ...<Widget>[
                  Card(
                    color: theme.colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _transportError!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonalIcon(
                            key: AppKeys.providerSetupRetry,
                            onPressed: _busy ? null : () => _startMode(_mode),
                            icon: const Icon(Icons.refresh),
                            label: Text(l10n.setupRetry),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (current == null) ...<Widget>[
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ] else ...<Widget>[
                  ProviderSetupStepView(
                    key: ValueKey<String>(
                      '${current.step.kind}:${current.step.stepId}',
                    ),
                    step: current.step,
                    busy: _busy,
                    hostBridge: widget.hostBridge,
                    onSubmit: _submit,
                    onRetry: () => _startMode(_mode),
                    onFallbackMode: (fallbackMode) => _startMode(fallbackMode),
                    onSwitchMode: _pickSwitchMode,
                    onReset: _resetProvider,
                    onDone: () => Navigator.of(context).pop(current.status),
                    onNotice: (message) {
                      if (mounted) {
                        setState(() => _notice = message);
                      }
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Generic renderer for all 8 fixed `provider.setup.*` step primitives.
///
/// Contains zero provider-specific hardcoding; works identically for official
/// built-in providers and third-party Lua setup modules.
class ProviderSetupStepView extends StatefulWidget {
  const ProviderSetupStepView({
    super.key,
    required this.step,
    required this.busy,
    required this.onSubmit,
    required this.onRetry,
    required this.onFallbackMode,
    required this.onSwitchMode,
    required this.onReset,
    required this.onDone,
    this.hostBridge = const MethodChannelHostBridgeClient(),
    this.onNotice,
  });

  final SetupStep step;
  final bool busy;
  final HostBridgeClient hostBridge;
  final Future<void> Function(Map<String, Object?> input) onSubmit;
  final Future<void> Function() onRetry;
  final Future<void> Function(String fallbackMode) onFallbackMode;
  final Future<void> Function() onSwitchMode;
  final Future<void> Function() onReset;
  final VoidCallback onDone;
  final ValueChanged<String>? onNotice;

  @override
  State<ProviderSetupStepView> createState() => _ProviderSetupStepViewState();
}

class _ProviderSetupStepViewState extends State<ProviderSetupStepView> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _textControllers =
      <String, TextEditingController>{};
  final Map<String, bool> _obscured = <String, bool>{};
  final Map<String, String?> _selectValues = <String, String?>{};
  final Map<String, bool> _toggleValues = <String, bool>{};
  String? _selectedChoiceId;
  bool _autoActionFired = false;
  bool _localBusy = false;
  String? _localMessage;
  String? _localError;

  bool get _isBusy => widget.busy || _localBusy;

  @override
  void initState() {
    super.initState();
    _initForStep(widget.step);
  }

  @override
  void didUpdateWidget(covariant ProviderSetupStepView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.step.stepId != widget.step.stepId ||
        oldWidget.step.kind != widget.step.kind) {
      _clearAndDisposeControllers();
      _autoActionFired = false;
      _localMessage = null;
      _localError = null;
      _initForStep(widget.step);
    }
  }

  void _initForStep(SetupStep step) {
    switch (step) {
      case AutoActionSetupStep():
        if (step.autoProceed && !_autoActionFired) {
          _autoActionFired = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              widget.onSubmit(<String, Object?>{'action': step.actionId});
            }
          });
        }
      case FormSetupStep():
        for (final field in step.fields) {
          switch (field.kind) {
            case SetupFormFieldKind.text:
              _textControllers[field.id] = TextEditingController(
                text: field.defaultValue is String
                    ? field.defaultValue as String
                    : '',
              );
            case SetupFormFieldKind.secret:
              // Never prefill raw secrets into controllers.
              _textControllers[field.id] = TextEditingController();
              _obscured[field.id] = true;
            case SetupFormFieldKind.select:
              final defaultVal = field.defaultValue is String
                  ? field.defaultValue as String
                  : (field.options.isNotEmpty
                        ? field.options.first.value
                        : null);
              _selectValues[field.id] = defaultVal;
            case SetupFormFieldKind.toggle:
              _toggleValues[field.id] = field.defaultValue == true;
          }
        }
      case ChoiceSetupStep():
        SetupChoice? initial;
        for (final choice in step.choices) {
          if (choice.recommended) {
            initial = choice;
            break;
          }
        }
        _selectedChoiceId =
            (initial ?? (step.choices.isEmpty ? null : step.choices.first))?.id;
      default:
        break;
    }
  }

  void _clearAndDisposeControllers() {
    for (final controller in _textControllers.values) {
      controller.clear();
      controller.dispose();
    }
    _textControllers.clear();
    _obscured.clear();
    _selectValues.clear();
    _toggleValues.clear();
  }

  @override
  void dispose() {
    _clearAndDisposeControllers();
    super.dispose();
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    widget.onNotice?.call(AppLocalizations.of(context).setupCopied);
  }

  Future<void> _submitForm(FormSetupStep step, String actionId) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final payload = <String, Object?>{'action': actionId};
    for (final field in step.fields) {
      switch (field.kind) {
        case SetupFormFieldKind.text:
        case SetupFormFieldKind.secret:
          payload[field.id] = _textControllers[field.id]?.text ?? '';
        case SetupFormFieldKind.select:
          payload[field.id] = _selectValues[field.id];
        case SetupFormFieldKind.toggle:
          payload[field.id] = _toggleValues[field.id] ?? false;
      }
    }
    // Clear secret controllers immediately after building payload.
    for (final field in step.fields) {
      if (field.kind == SetupFormFieldKind.secret) {
        _textControllers[field.id]?.clear();
      }
    }
    await widget.onSubmit(payload);
  }

  Future<void> _handleOauthPrimary(OauthOrWebSetupStep step) async {
    final l10n = AppLocalizations.of(context);
    final primaryId = step.primaryAction?.id ?? 'complete';
    if (step.capability == 'play.webview_login') {
      setState(() {
        _localBusy = true;
        _localError = null;
        _localMessage = null;
      });
      final result = await widget.hostBridge.playLaunchWebLogin();
      if (!mounted) return;
      setState(() => _localBusy = false);
      if (result.ok) {
        await widget.onSubmit(<String, Object?>{'action': primaryId});
        return;
      }
      if (result.cancelled) {
        setState(() => _localMessage = l10n.setupWebLoginCancelled);
        return;
      }
      if (result.errorCode == 'unavailable') {
        setState(() => _localMessage = l10n.setupWebLoginUnavailable);
        return;
      }
      setState(
        () => _localError = result.message ?? result.errorCode ?? 'failed',
      );
      return;
    }
    await widget.onSubmit(<String, Object?>{'action': primaryId});
  }

  Future<void> _probeHostCapability(HostCapabilitySetupStep step) async {
    final l10n = AppLocalizations.of(context);
    final primaryId = step.primaryAction?.id ?? 'detect';
    setState(() {
      _localBusy = true;
      _localError = null;
      _localMessage = null;
    });
    try {
      Map<String, Object?> result;
      bool granted;
      if (step.capability.startsWith('root.')) {
        result = await widget.hostBridge.rootDetect(forceRefresh: true);
        granted = result['detected'] == true || result['root'] == true;
      } else if (step.capability == 'play.anonymous_checkin') {
        result = await widget.hostBridge.playProbeAnonymous();
        granted = result['ok'] == true;
      } else {
        result = const <String, Object?>{'ok': false};
        granted = false;
      }
      if (!mounted) return;
      setState(() {
        _localBusy = false;
        _localMessage = granted
            ? l10n.setupHostCapabilityGranted
            : l10n.setupHostCapabilityMissing;
      });
      await widget.onSubmit(<String, Object?>{
        'action': primaryId,
        'status': granted ? 'granted' : 'unavailable',
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _localBusy = false;
        _localError = '$error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.step;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return KeyedSubtree(
      key: AppKeys.providerSetupStep(step.kind),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(step.title, style: theme.textTheme.titleMedium),
          if (step.body != null && step.body!.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              step.body!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (_localMessage != null) ...<Widget>[
            const SizedBox(height: 10),
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  _localMessage!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ],
          if (_localError != null) ...<Widget>[
            const SizedBox(height: 10),
            Card(
              color: theme.colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  _localError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          switch (step) {
            AutoActionSetupStep s => _buildAutoAction(s, theme, l10n),
            FormSetupStep s => _buildForm(s, theme, l10n),
            OauthOrWebSetupStep s => _buildOauthOrWeb(s, theme, l10n),
            DeviceCodeOrQrSetupStep s => _buildDeviceCode(s, theme, l10n),
            HostCapabilitySetupStep s => _buildHostCapability(s, theme, l10n),
            ChoiceSetupStep s => _buildChoice(s, theme, l10n),
            DoneSetupStep s => _buildDone(s, theme, l10n),
            ErrorSetupStep s => _buildError(s, theme, l10n),
          },
        ],
      ),
    );
  }

  Widget _buildAutoAction(
    AutoActionSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: ListTile(
            leading: _isBusy
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : const Icon(Icons.bolt_outlined),
            title: Text(
              _isBusy ? l10n.setupStepRunning(step.actionId) : step.actionId,
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: AppKeys.providerSetupSubmit,
          onPressed: _isBusy
              ? null
              : () =>
                    widget.onSubmit(<String, Object?>{'action': step.actionId}),
          icon: const Icon(Icons.play_arrow),
          label: Text(step.primaryAction?.label ?? l10n.setupStepRun),
        ),
      ],
    );
  }

  Widget _buildForm(
    FormSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final hasSecret = step.fields.any(
      (f) => f.kind == SetupFormFieldKind.secret,
    );
    final primary = step.primaryAction;
    final secondaries = step.secondaryActions;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final field in step.fields) ...<Widget>[
            _buildFormField(field, theme, l10n),
            const SizedBox(height: 12),
          ],
          if (hasSecret) ...<Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.setupStoredSecretsNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final action in secondaries)
                OutlinedButton(
                  onPressed: _isBusy
                      ? null
                      : () => widget.onSubmit(<String, Object?>{
                          'action': action.id,
                        }),
                  child: Text(action.label),
                ),
              FilledButton(
                key: AppKeys.providerSetupSubmit,
                onPressed: _isBusy
                    ? null
                    : () => _submitForm(step, primary?.id ?? 'save'),
                child: Text(primary?.label ?? l10n.setupDone),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormField(
    SetupFormField field,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    String? validateText(String? value) {
      final text = value ?? '';
      if (field.required && text.trim().isEmpty) {
        return l10n.setupFieldRequired;
      }
      if (text.isNotEmpty && field.pattern != null) {
        try {
          if (!RegExp(field.pattern!).hasMatch(text)) {
            return l10n.setupFieldInvalidPattern;
          }
        } on FormatException {
          // Ignore malformed regex from a script; server validates too.
        }
      }
      return null;
    }

    switch (field.kind) {
      case SetupFormFieldKind.text:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              key: AppKeys.providerSetupField(field.id),
              controller: _textControllers[field.id],
              enabled: !_isBusy,
              decoration: InputDecoration(
                labelText: field.label,
                hintText: field.placeholder,
                border: const OutlineInputBorder(),
              ),
              validator: validateText,
            ),
            if (field.helpUrl != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _copy(field.helpUrl!),
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(l10n.setupFieldHelpLink),
                ),
              ),
          ],
        );
      case SetupFormFieldKind.secret:
        final isObscured = _obscured[field.id] ?? true;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextFormField(
              key: AppKeys.providerSetupField(field.id),
              controller: _textControllers[field.id],
              enabled: !_isBusy,
              obscureText: isObscured,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: field.label,
                hintText: field.placeholder,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: isObscured
                      ? AppLocalizations.of(context).show
                      : AppLocalizations.of(context).hide,
                  icon: Icon(
                    isObscured
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () =>
                      setState(() => _obscured[field.id] = !isObscured),
                ),
              ),
              validator: validateText,
            ),
            if (field.helpUrl != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => _copy(field.helpUrl!),
                  icon: const Icon(Icons.link, size: 16),
                  label: Text(l10n.setupFieldHelpLink),
                ),
              ),
          ],
        );
      case SetupFormFieldKind.select:
        return DropdownButtonFormField<String>(
          key: AppKeys.providerSetupField(field.id),
          initialValue: _selectValues[field.id],
          decoration: InputDecoration(
            labelText: field.label,
            border: const OutlineInputBorder(),
          ),
          items: <DropdownMenuItem<String>>[
            for (final opt in field.options)
              DropdownMenuItem<String>(
                value: opt.value,
                child: Text(opt.label),
              ),
          ],
          onChanged: _isBusy
              ? null
              : (value) => setState(() => _selectValues[field.id] = value),
          validator: (value) =>
              field.required && (value == null || value.isEmpty)
              ? l10n.setupFieldRequired
              : null,
        );
      case SetupFormFieldKind.toggle:
        return SwitchListTile(
          key: AppKeys.providerSetupField(field.id),
          contentPadding: EdgeInsets.zero,
          title: Text(field.label),
          value: _toggleValues[field.id] ?? false,
          onChanged: _isBusy
              ? null
              : (value) => setState(() => _toggleValues[field.id] = value),
        );
    }
  }

  Widget _buildOauthOrWeb(
    OauthOrWebSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final primary = step.primaryAction;
    final secondaries = step.secondaryActions;
    final isPlayWebView = step.capability == 'play.webview_login';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SelectableText(
                  step.url,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    StatusBadge(
                      label: step.capability,
                      tone: StatusTone.neutral,
                    ),
                    if (step.captureHint != null)
                      StatusBadge(
                        label: step.captureHint!,
                        tone: StatusTone.tertiary,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: () => _copy(step.url),
              icon: const Icon(Icons.copy, size: 18),
              label: Text(l10n.setupCopyUrl),
            ),
            for (final action in secondaries)
              OutlinedButton(
                onPressed: _isBusy
                    ? null
                    : () => widget.onSubmit(<String, Object?>{
                        'action': action.id,
                      }),
                child: Text(action.label),
              ),
            FilledButton.icon(
              key: AppKeys.providerSetupOpenWeb,
              onPressed: _isBusy ? null : () => _handleOauthPrimary(step),
              icon: _isBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(isPlayWebView ? Icons.login : Icons.open_in_browser),
              label: Text(
                isPlayWebView
                    ? l10n.setupOpenWebSignIn
                    : (primary?.label ?? l10n.setupOpenWebSignIn),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeviceCode(
    DeviceCodeOrQrSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final primary = step.primaryAction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: <Widget>[
                Text(
                  l10n.setupDeviceCodeLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  step.userCode,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: 'monospace',
                    letterSpacing: 3,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  key: AppKeys.providerSetupCopyCode,
                  onPressed: () => _copy(step.userCode),
                  icon: const Icon(Icons.copy),
                  label: Text(l10n.setupCopy),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SelectableText(
          step.verificationUrl,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (step.expiresInSecs != null ||
            step.pollIntervalSecs != null) ...<Widget>[
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: <Widget>[
              if (step.expiresInSecs != null)
                StatusBadge(
                  label: l10n.setupDeviceExpiresIn(step.expiresInSecs!),
                ),
              if (step.pollIntervalSecs != null)
                StatusBadge(
                  label: l10n.setupDevicePollInterval(step.pollIntervalSecs!),
                ),
            ],
          ),
        ],
        if (step.qrPayload != null && step.qrPayload!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(
                step.qrPayload!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            OutlinedButton.icon(
              onPressed: () => _copy(step.verificationUrl),
              icon: const Icon(Icons.link, size: 18),
              label: Text(l10n.setupCopyUrl),
            ),
            FilledButton(
              key: AppKeys.providerSetupSubmit,
              onPressed: _isBusy
                  ? null
                  : () => widget.onSubmit(<String, Object?>{
                      'action': primary?.id ?? 'poll',
                    }),
              child: Text(primary?.label ?? l10n.setupDone),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHostCapability(
    HostCapabilitySetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final primary = step.primaryAction;
    final secondaries = step.secondaryActions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: <Widget>[
                    StatusBadge(
                      label: step.capability,
                      tone: StatusTone.tertiary,
                    ),
                    if (step.optional)
                      StatusBadge(label: l10n.setupHostCapabilityOptional),
                  ],
                ),
                if (step.reason != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(step.reason!, style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final action in secondaries)
              OutlinedButton(
                onPressed: _isBusy
                    ? null
                    : () => widget.onSubmit(<String, Object?>{
                        'action': action.id,
                        'status': 'denied',
                      }),
                child: Text(action.label),
              ),
            FilledButton.icon(
              key: AppKeys.providerSetupProbeHost,
              onPressed: _isBusy ? null : () => _probeHostCapability(step),
              icon: _isBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.security_outlined),
              label: Text(primary?.label ?? l10n.setupHostCapabilityCheck),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChoice(
    ChoiceSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final primary = step.primaryAction;
    final secondaries = step.secondaryActions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final choice in step.choices) ...<Widget>[
          _ChoiceCard(
            choice: choice,
            selected: _selectedChoiceId == choice.id,
            onTap: _isBusy
                ? null
                : () => setState(() => _selectedChoiceId = choice.id),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final action in secondaries)
              OutlinedButton(
                onPressed: _isBusy
                    ? null
                    : () => widget.onSubmit(<String, Object?>{
                        'action': action.id,
                      }),
                child: Text(action.label),
              ),
            FilledButton(
              key: AppKeys.providerSetupSubmit,
              onPressed: _isBusy || _selectedChoiceId == null
                  ? null
                  : () => widget.onSubmit(<String, Object?>{
                      'choice': _selectedChoiceId,
                      'action': primary?.id ?? 'continue',
                    }),
              child: Text(primary?.label ?? l10n.setupDone),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDone(
    DoneSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: theme.colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.check_circle_outline,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          if (step.activeMode != null)
                            StatusBadge(
                              label:
                                  '${l10n.setupActiveMode}: ${setupModeLabel(l10n, step.activeMode!)}',
                              tone: StatusTone.primary,
                            ),
                          if (step.identityLabel != null)
                            StatusBadge(
                              label: step.identityLabel!,
                              tone: StatusTone.neutral,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (step.capabilities.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      for (final cap in step.capabilities)
                        Chip(
                          label: Text(setupCapabilityLabel(l10n, cap)),
                          visualDensity: VisualDensity.compact,
                        ),
                    ],
                  ),
                ],
                if (step.preferences.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    l10n.setupPreferences,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                  for (final entry in step.preferences.entries)
                    Text(
                      '${setupPreferenceLabel(l10n, entry.key)}: ${entry.value}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            TextButton(
              key: AppKeys.providerSetupDoneReset,
              onPressed: _isBusy ? null : widget.onReset,
              child: Text(l10n.setupReset),
            ),
            OutlinedButton(
              key: AppKeys.providerSetupDoneSwitchMode,
              onPressed: _isBusy ? null : widget.onSwitchMode,
              child: Text(l10n.setupSwitchMode),
            ),
            FilledButton(
              key: AppKeys.providerSetupSubmit,
              onPressed: _isBusy ? null : widget.onDone,
              child: Text(step.primaryAction?.label ?? l10n.setupDone),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildError(
    ErrorSetupStep step,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final err = step.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: theme.colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.error_outline,
                      color: theme.colorScheme.onErrorContainer,
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(label: err.code, tone: StatusTone.error),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  err.message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final action in step.actions)
              OutlinedButton(
                onPressed: _isBusy
                    ? null
                    : () => widget.onSubmit(<String, Object?>{
                        'action': action.id,
                      }),
                child: Text(action.label),
              ),
            if (err.fallbackMode != null)
              FilledButton.tonal(
                key: AppKeys.providerSetupFallback,
                onPressed: _isBusy
                    ? null
                    : () => widget.onFallbackMode(err.fallbackMode!),
                child: Text(l10n.setupUseFallback(err.fallbackMode!)),
              ),
            if (err.recoverable)
              FilledButton.icon(
                key: AppKeys.providerSetupRetry,
                onPressed: _isBusy ? null : widget.onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.setupRetry),
              ),
          ],
        ),
      ],
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final SetupChoice choice;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final privacy = choice.privacyLevel == null
        ? null
        : setupPrivacyDisplay(choice.privacyLevel!, l10n);

    return Card(
      key: AppKeys.providerSetupChoice(choice.id),
      color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: <Widget>[
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(choice.label, style: theme.textTheme.titleSmall),
                        if (privacy != null)
                          StatusBadge(label: privacy.$1, tone: privacy.$2),
                        if (choice.recommended)
                          StatusBadge(
                            label: l10n.setupRecommended,
                            tone: StatusTone.primary,
                          ),
                      ],
                    ),
                    if (choice.description != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        choice.description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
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
