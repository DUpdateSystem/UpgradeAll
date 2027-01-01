/// Typed JSON-RPC 2.0 client and immutable models for getter's unified
/// `provider.setup.*` finite-step state machine.
///
/// Mirrors `getter-core/src/provider_setup.rs` and
/// `getter-operations/src/provider_setup_rpc.rs` 1:1. Built-in and third-party
/// Lua setup modules share this exact contract.
library;

import 'getter_rpc.dart';

/// Privacy classification for a setup mode, ordered anonymous-first.
enum SetupPrivacyLevel {
  none('none'),
  anonymous('anonymous'),
  account('account');

  const SetupPrivacyLevel(this.wire);
  final String wire;

  static SetupPrivacyLevel fromWire(Object? raw) => switch (raw) {
    'none' => SetupPrivacyLevel.none,
    'anonymous' => SetupPrivacyLevel.anonymous,
    'account' => SetupPrivacyLevel.account,
    _ => throw FormatException('Unknown setup privacy_level: $raw'),
  };

  static SetupPrivacyLevel? fromWireOrNull(Object? raw) =>
      raw == null ? null : fromWire(raw);

  int get sortOrder => index;
}

/// Top-level status state reported by `setup.status(ctx)`.
enum SetupStatusState {
  ready('ready'),
  unconfigured('unconfigured'),
  needsReauth('needs_reauth'),
  rateLimited('rate_limited'),
  needsRoot('needs_root'),
  unavailable('unavailable'),
  error('error');

  const SetupStatusState(this.wire);
  final String wire;

  static SetupStatusState fromWire(Object? raw) => switch (raw) {
    'ready' => SetupStatusState.ready,
    'unconfigured' => SetupStatusState.unconfigured,
    'needs_reauth' => SetupStatusState.needsReauth,
    'rate_limited' => SetupStatusState.rateLimited,
    'needs_root' => SetupStatusState.needsRoot,
    'unavailable' => SetupStatusState.unavailable,
    'error' => SetupStatusState.error,
    _ => throw FormatException('Unknown setup status state: $raw'),
  };
}

/// Visual hint for standard step action buttons.
enum SetupActionStyle {
  primary('primary'),
  secondary('secondary');

  const SetupActionStyle(this.wire);
  final String wire;

  static SetupActionStyle fromWire(Object? raw) => switch (raw) {
    'primary' => SetupActionStyle.primary,
    'secondary' => SetupActionStyle.secondary,
    _ => SetupActionStyle.secondary,
  };
}

/// Strictly typed form field kinds.
enum SetupFormFieldKind {
  text('text'),
  secret('secret'),
  select('select'),
  toggle('toggle');

  const SetupFormFieldKind(this.wire);
  final String wire;

  static SetupFormFieldKind fromWire(Object? raw) => switch (raw) {
    'text' => SetupFormFieldKind.text,
    'secret' => SetupFormFieldKind.secret,
    'select' => SetupFormFieldKind.select,
    'toggle' => SetupFormFieldKind.toggle,
    _ => throw FormatException('Unknown setup form field kind: $raw'),
  };
}

/// Presence summary for a single `secret_ref` slot (never carries the value).
class SetupSecretRefStatus {
  const SetupSecretRefStatus({required this.secretRef, required this.present});

  final String secretRef;
  final bool present;

  factory SetupSecretRefStatus.fromJson(Map<String, Object?> json) {
    return SetupSecretRefStatus(
      secretRef: _reqString(json, 'secret_ref'),
      present: json['present'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'secret_ref': secretRef,
    'present': present,
  };
}

/// Standard button action on a setup step.
class SetupAction {
  const SetupAction({
    required this.id,
    required this.label,
    required this.style,
  });

  final String id;
  final String label;
  final SetupActionStyle style;

  factory SetupAction.fromJson(Map<String, Object?> json) {
    return SetupAction(
      id: _reqString(json, 'id'),
      label: _reqString(json, 'label'),
      style: SetupActionStyle.fromWire(json['style']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'label': label,
    'style': style.wire,
  };
}

/// Option entry for a `select` form field.
class SetupFormSelectOption {
  const SetupFormSelectOption({required this.value, required this.label});

  final String value;
  final String label;

  factory SetupFormSelectOption.fromJson(Map<String, Object?> json) {
    return SetupFormSelectOption(
      value: _reqString(json, 'value'),
      label: _reqString(json, 'label'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'value': value,
    'label': label,
  };
}

/// Single strictly typed field inside a `form` step.
class SetupFormField {
  const SetupFormField({
    required this.id,
    required this.label,
    required this.kind,
    this.required = false,
    this.placeholder,
    this.defaultValue,
    this.secretRef,
    this.options = const <SetupFormSelectOption>[],
    this.helpUrl,
    this.pattern,
  });

  final String id;
  final String label;
  final SetupFormFieldKind kind;
  final bool required;
  final String? placeholder;
  final Object? defaultValue;
  final String? secretRef;
  final List<SetupFormSelectOption> options;
  final String? helpUrl;
  final String? pattern;

  factory SetupFormField.fromJson(Map<String, Object?> json) {
    return SetupFormField(
      id: _reqString(json, 'id'),
      label: _reqString(json, 'label'),
      kind: SetupFormFieldKind.fromWire(json['kind']),
      required: json['required'] == true,
      placeholder: _optString(json, 'placeholder'),
      defaultValue: json['default_value'],
      secretRef: _optString(json, 'secret_ref'),
      options: _optObjectList(json['options'], SetupFormSelectOption.fromJson),
      helpUrl: _optString(json, 'help_url'),
      pattern: _optString(json, 'pattern'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'label': label,
    'kind': kind.wire,
    'required': required,
    if (placeholder != null) 'placeholder': placeholder,
    if (defaultValue != null) 'default_value': defaultValue,
    if (secretRef != null) 'secret_ref': secretRef,
    if (options.isNotEmpty)
      'options': options.map((e) => e.toJson()).toList(growable: false),
    if (helpUrl != null) 'help_url': helpUrl,
    if (pattern != null) 'pattern': pattern,
  };
}

/// Single choice option inside a `choice` step.
class SetupChoice {
  const SetupChoice({
    required this.id,
    required this.label,
    this.description,
    this.privacyLevel,
    this.recommended = false,
  });

  final String id;
  final String label;
  final String? description;
  final SetupPrivacyLevel? privacyLevel;
  final bool recommended;

  factory SetupChoice.fromJson(Map<String, Object?> json) {
    return SetupChoice(
      id: _reqString(json, 'id'),
      label: _reqString(json, 'label'),
      description: _optString(json, 'description'),
      privacyLevel: SetupPrivacyLevel.fromWireOrNull(json['privacy_level']),
      recommended: json['recommended'] == true,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'label': label,
    if (description != null) 'description': description,
    if (privacyLevel != null) 'privacy_level': privacyLevel!.wire,
    'recommended': recommended,
  };
}

/// Structured provider-level error carried by an `error` step.
class SetupErrorInfo {
  const SetupErrorInfo({
    required this.code,
    required this.message,
    this.recoverable = false,
    this.fallbackMode,
  });

  final String code;
  final String message;
  final bool recoverable;
  final String? fallbackMode;

  factory SetupErrorInfo.fromJson(Map<String, Object?> json) {
    return SetupErrorInfo(
      code: _reqString(json, 'code'),
      message: _reqString(json, 'message'),
      recoverable: json['recoverable'] == true,
      fallbackMode: _optString(json, 'fallback_mode'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'message': message,
    'recoverable': recoverable,
    if (fallbackMode != null) 'fallback_mode': fallbackMode,
  };
}

/// Mode metadata inside a [SetupDescriptor].
class SetupModeDescriptor {
  const SetupModeDescriptor({
    required this.id,
    required this.title,
    required this.privacyLevel,
    this.recommended = false,
    this.oneTap = false,
    this.capabilities = const <String>[],
    this.riskNote,
  });

  final String id;
  final String title;
  final SetupPrivacyLevel privacyLevel;
  final bool recommended;
  final bool oneTap;
  final List<String> capabilities;
  final String? riskNote;

  factory SetupModeDescriptor.fromJson(Map<String, Object?> json) {
    return SetupModeDescriptor(
      id: _reqString(json, 'id'),
      title: _reqString(json, 'title'),
      privacyLevel: SetupPrivacyLevel.fromWire(json['privacy_level']),
      recommended: json['recommended'] == true,
      oneTap: json['one_tap'] == true,
      capabilities: _optStringList(json['capabilities']),
      riskNote: _optString(json, 'risk_note'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'title': title,
    'privacy_level': privacyLevel.wire,
    'recommended': recommended,
    'one_tap': oneTap,
    'capabilities': capabilities,
    if (riskNote != null) 'risk_note': riskNote,
  };
}

/// Static capability/mode descriptor returned by `setup.describe()`.
class SetupDescriptor {
  SetupDescriptor({
    required this.providerId,
    required this.displayName,
    required List<SetupModeDescriptor> modes,
    this.secretRefs = const <String>[],
    this.hostCapabilities = const <String>[],
    this.advancedConfigPath,
    this.platforms = const <String>[],
  }) : modes = List<SetupModeDescriptor>.unmodifiable(
         <SetupModeDescriptor>[...modes]..sort((a, b) {
           final byPrivacy = a.privacyLevel.sortOrder.compareTo(
             b.privacyLevel.sortOrder,
           );
           if (byPrivacy != 0) return byPrivacy;
           if (a.recommended != b.recommended) {
             return a.recommended ? -1 : 1;
           }
           return 0;
         }),
       );

  final String providerId;
  final String displayName;
  final List<SetupModeDescriptor> modes;
  final List<String> secretRefs;
  final List<String> hostCapabilities;
  final String? advancedConfigPath;

  /// Platforms served by this source. Empty on older backends.
  final List<String> platforms;

  /// Returns the recommended mode if one is flagged, otherwise the first
  /// (most private) mode.
  SetupModeDescriptor? get preferredMode {
    for (final mode in modes) {
      if (mode.recommended) return mode;
    }
    return modes.isEmpty ? null : modes.first;
  }

  /// Looks up a mode by [id], or returns `null` if absent.
  SetupModeDescriptor? modeById(String? id) {
    if (id == null) return null;
    for (final mode in modes) {
      if (mode.id == id) return mode;
    }
    return null;
  }

  factory SetupDescriptor.fromJson(Map<String, Object?> json) {
    return SetupDescriptor(
      providerId: _reqString(json, 'provider_id'),
      displayName: _reqString(json, 'display_name'),
      modes: _optObjectList(json['modes'], SetupModeDescriptor.fromJson),
      secretRefs: _optStringList(json['secret_refs']),
      hostCapabilities: _optStringList(json['host_capabilities']),
      advancedConfigPath: _optString(json, 'advanced_config_path'),
      platforms: _optStringList(json['platforms']),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'provider_id': providerId,
    'display_name': displayName,
    'modes': modes.map((e) => e.toJson()).toList(growable: false),
    'secret_refs': secretRefs,
    'host_capabilities': hostCapabilities,
    if (advancedConfigPath != null) 'advanced_config_path': advancedConfigPath,
    if (platforms.isNotEmpty) 'platforms': platforms,
  };
}

/// Read-only status snapshot returned by `setup.status(ctx)`.
class SetupStatus {
  const SetupStatus({
    required this.providerId,
    required this.state,
    this.activeMode,
    this.identityLabel,
    this.capabilities = const <String>[],
    this.secretRefs = const <SetupSecretRefStatus>[],
    this.retryAfterSecs,
    this.message,
  });

  final String providerId;
  final SetupStatusState state;
  final String? activeMode;
  final String? identityLabel;
  final List<String> capabilities;
  final List<SetupSecretRefStatus> secretRefs;
  final int? retryAfterSecs;
  final String? message;

  bool get hasAnyStoredSecret => secretRefs.any((ref) => ref.present);

  factory SetupStatus.fromJson(Map<String, Object?> json) {
    return SetupStatus(
      providerId: _reqString(json, 'provider_id'),
      state: SetupStatusState.fromWire(json['state']),
      activeMode: _optString(json, 'active_mode'),
      identityLabel: _optString(json, 'identity_label'),
      capabilities: _optStringList(json['capabilities']),
      secretRefs: _optObjectList(
        json['secret_refs'],
        SetupSecretRefStatus.fromJson,
      ),
      retryAfterSecs: _optInt(json, 'retry_after_secs'),
      message: _optString(json, 'message'),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'provider_id': providerId,
    'state': state.wire,
    if (activeMode != null) 'active_mode': activeMode,
    if (identityLabel != null) 'identity_label': identityLabel,
    'capabilities': capabilities,
    'secret_refs': secretRefs.map((e) => e.toJson()).toList(growable: false),
    if (retryAfterSecs != null) 'retry_after_secs': retryAfterSecs,
    if (message != null) 'message': message,
  };
}

/// Finite set of 8 typed setup steps returned by `setup.start`/`submit`.
sealed class SetupStep {
  const SetupStep({
    required this.kind,
    required this.stepId,
    required this.title,
    this.body,
    this.actions = const <SetupAction>[],
  });

  final String kind;
  final String stepId;
  final String title;
  final String? body;
  final List<SetupAction> actions;

  bool get isTerminal => this is DoneSetupStep;

  SetupAction? get primaryAction {
    for (final action in actions) {
      if (action.style == SetupActionStyle.primary) return action;
    }
    return actions.isEmpty ? null : actions.first;
  }

  List<SetupAction> get secondaryActions => actions
      .where((a) => a.style == SetupActionStyle.secondary)
      .toList(growable: false);

  factory SetupStep.fromJson(Map<String, Object?> json) {
    final kind = _reqString(json, 'kind');
    final stepId = _reqString(json, 'step_id');
    final title = _reqString(json, 'title');
    final body = _optString(json, 'body');
    final actions = _optObjectList(json['actions'], SetupAction.fromJson);

    return switch (kind) {
      'auto_action' => AutoActionSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        actionId: _reqString(json, 'action_id'),
        params: _optMap(json['params']),
        autoProceed: json['auto_proceed'] == true,
      ),
      'form' => FormSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        fields: _optObjectList(json['fields'], SetupFormField.fromJson),
      ),
      'oauth_or_web' => OauthOrWebSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        url: _reqString(json, 'url'),
        capability: _reqString(json, 'capability'),
        secretRef: _optString(json, 'secret_ref'),
        captureHint: _optString(json, 'capture_hint'),
      ),
      'device_code_or_qr' => DeviceCodeOrQrSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        userCode: _reqString(json, 'user_code'),
        verificationUrl: _reqString(json, 'verification_url'),
        qrPayload: _optString(json, 'qr_payload'),
        pollIntervalSecs: _optInt(json, 'poll_interval_secs'),
        expiresInSecs: _optInt(json, 'expires_in_secs'),
      ),
      'host_capability' => HostCapabilitySetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        capability: _reqString(json, 'capability'),
        reason: _optString(json, 'reason'),
        optional: json['optional'] == true,
      ),
      'choice' => ChoiceSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        choices: _optObjectList(json['choices'], SetupChoice.fromJson),
      ),
      'done' => DoneSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        activeMode: _optString(json, 'active_mode'),
        identityLabel: _optString(json, 'identity_label'),
        capabilities: _optStringList(json['capabilities']),
        preferences: _optMap(json['preferences']),
      ),
      'error' => ErrorSetupStep(
        stepId: stepId,
        title: title,
        body: body,
        actions: actions,
        error: SetupErrorInfo.fromJson(_reqMap(json, 'error')),
      ),
      _ => throw FormatException('Unknown setup step kind: $kind'),
    };
  }

  Map<String, Object?> toJson();

  Map<String, Object?> _baseJson() => <String, Object?>{
    'kind': kind,
    'step_id': stepId,
    'title': title,
    if (body != null) 'body': body,
    if (actions.isNotEmpty)
      'actions': actions.map((e) => e.toJson()).toList(growable: false),
  };
}

class AutoActionSetupStep extends SetupStep {
  const AutoActionSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.actionId,
    this.params = const <String, Object?>{},
    this.autoProceed = false,
  }) : super(kind: 'auto_action');

  final String actionId;
  final Map<String, Object?> params;
  final bool autoProceed;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'action_id': actionId,
    if (params.isNotEmpty) 'params': params,
    'auto_proceed': autoProceed,
  };
}

class FormSetupStep extends SetupStep {
  const FormSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.fields,
  }) : super(kind: 'form');

  final List<SetupFormField> fields;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'fields': fields.map((e) => e.toJson()).toList(growable: false),
  };
}

class OauthOrWebSetupStep extends SetupStep {
  const OauthOrWebSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.url,
    required this.capability,
    this.secretRef,
    this.captureHint,
  }) : super(kind: 'oauth_or_web');

  final String url;
  final String capability;
  final String? secretRef;
  final String? captureHint;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'url': url,
    'capability': capability,
    if (secretRef != null) 'secret_ref': secretRef,
    if (captureHint != null) 'capture_hint': captureHint,
  };
}

class DeviceCodeOrQrSetupStep extends SetupStep {
  const DeviceCodeOrQrSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.userCode,
    required this.verificationUrl,
    this.qrPayload,
    this.pollIntervalSecs,
    this.expiresInSecs,
  }) : super(kind: 'device_code_or_qr');

  final String userCode;
  final String verificationUrl;
  final String? qrPayload;
  final int? pollIntervalSecs;
  final int? expiresInSecs;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'user_code': userCode,
    'verification_url': verificationUrl,
    if (qrPayload != null) 'qr_payload': qrPayload,
    if (pollIntervalSecs != null) 'poll_interval_secs': pollIntervalSecs,
    if (expiresInSecs != null) 'expires_in_secs': expiresInSecs,
  };
}

class HostCapabilitySetupStep extends SetupStep {
  const HostCapabilitySetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.capability,
    this.reason,
    this.optional = false,
  }) : super(kind: 'host_capability');

  final String capability;
  final String? reason;
  final bool optional;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'capability': capability,
    if (reason != null) 'reason': reason,
    'optional': optional,
  };
}

class ChoiceSetupStep extends SetupStep {
  const ChoiceSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.choices,
  }) : super(kind: 'choice');

  final List<SetupChoice> choices;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'choices': choices.map((e) => e.toJson()).toList(growable: false),
  };
}

class DoneSetupStep extends SetupStep {
  const DoneSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    this.activeMode,
    this.identityLabel,
    this.capabilities = const <String>[],
    this.preferences = const <String, Object?>{},
  }) : super(kind: 'done');

  final String? activeMode;
  final String? identityLabel;
  final List<String> capabilities;
  final Map<String, Object?> preferences;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    if (activeMode != null) 'active_mode': activeMode,
    if (identityLabel != null) 'identity_label': identityLabel,
    'capabilities': capabilities,
    if (preferences.isNotEmpty) 'preferences': preferences,
  };
}

class ErrorSetupStep extends SetupStep {
  const ErrorSetupStep({
    required super.stepId,
    required super.title,
    super.body,
    super.actions,
    required this.error,
  }) : super(kind: 'error');

  final SetupErrorInfo error;

  @override
  Map<String, Object?> toJson() => <String, Object?>{
    ..._baseJson(),
    'error': error.toJson(),
  };
}

/// Outcome returned by `provider.setup.start` and `provider.setup.submit`.
class SetupTransitionResult {
  const SetupTransitionResult({
    this.sessionId,
    required this.providerId,
    required this.mode,
    required this.step,
    required this.status,
    this.storedSecretRefs = const <String>[],
  });

  final String? sessionId;
  final String providerId;
  final String mode;
  final SetupStep step;
  final SetupStatus status;
  final List<String> storedSecretRefs;

  factory SetupTransitionResult.fromJson(Map<String, Object?> json) {
    return SetupTransitionResult(
      sessionId: _optString(json, 'session_id'),
      providerId: _reqString(json, 'provider_id'),
      mode: _reqString(json, 'mode'),
      step: SetupStep.fromJson(_reqMap(json, 'step')),
      status: SetupStatus.fromJson(_reqMap(json, 'status')),
      storedSecretRefs: _optStringList(json['stored_secret_refs']),
    );
  }
}

/// Outcome returned by `provider.setup.reset`.
class SetupResetResult {
  const SetupResetResult({
    required this.providerId,
    this.clearedSecretRefs = const <String>[],
    this.actionResult,
    required this.status,
  });

  final String providerId;
  final List<String> clearedSecretRefs;
  final Object? actionResult;
  final SetupStatus status;

  factory SetupResetResult.fromJson(Map<String, Object?> json) {
    return SetupResetResult(
      providerId: _reqString(json, 'provider_id'),
      clearedSecretRefs: _optStringList(json['cleared_secret_refs']),
      actionResult: json['action_result'],
      status: SetupStatus.fromJson(_reqMap(json, 'status')),
    );
  }
}

/// Typed wrapper over the 7 `provider.setup.*` JSON-RPC methods.
class ProviderSetupRpcClient {
  const ProviderSetupRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  /// Lists all registered built-in and third-party setup providers.
  Future<List<SetupDescriptor>> list() async {
    final result = await _rpc.jsonRpcMap('provider.setup.list');
    return _optObjectList(result['providers'], SetupDescriptor.fromJson);
  }

  /// Returns the static descriptor for [providerId].
  Future<SetupDescriptor> describe(String providerId) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.describe',
      <String, Object?>{'provider_id': providerId},
    );
    return SetupDescriptor.fromJson(result);
  }

  /// Returns the read-only, redacted current status for [providerId].
  Future<SetupStatus> status(String providerId) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.status',
      <String, Object?>{'provider_id': providerId},
    );
    return SetupStatus.fromJson(result);
  }

  /// Starts a setup session for [providerId] in optional [mode].
  Future<SetupTransitionResult> start(String providerId, {String? mode}) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.start',
      <String, Object?>{
        'provider_id': providerId,
        if (mode != null && mode.isNotEmpty) 'mode': mode,
      },
    );
    return SetupTransitionResult.fromJson(result);
  }

  /// Submits user or host input for an active [sessionId].
  Future<SetupTransitionResult> submit(
    String sessionId,
    Map<String, Object?> input,
  ) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.submit',
      <String, Object?>{'session_id': sessionId, 'input': input},
    );
    return SetupTransitionResult.fromJson(result);
  }

  /// Cancels an active in-memory [sessionId].
  Future<bool> cancel(String sessionId) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.cancel',
      <String, Object?>{'session_id': sessionId},
    );
    return result['cancelled'] == true;
  }

  /// Persists a provider-scoped secret (`<providerId>.*`) directly into the
  /// host SecretStore without echoing the value back.
  Future<bool> putSecret(
    String providerId,
    String secretRef,
    String value,
  ) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.put_secret',
      <String, Object?>{
        'provider_id': providerId,
        'secret_ref': secretRef,
        'value': value,
      },
    );
    return result['stored'] == true;
  }

  /// Deletes one stored provider secret, such as a saved PAT.
  Future<bool> deleteSecret(String providerId, String secretRef) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.delete_secret',
      <String, Object?>{'provider_id': providerId, 'secret_ref': secretRef},
    );
    return result['deleted'] == true;
  }

  /// Clears stored secrets, cancels sessions, and runs optional reset hook.
  Future<SetupResetResult> reset(String providerId) async {
    final result = await _rpc.jsonRpcMap(
      'provider.setup.reset',
      <String, Object?>{'provider_id': providerId},
    );
    return SetupResetResult.fromJson(result);
  }
}

/// Resolves a [ProviderSetupRpcClient] when [adapter] implements [GetterRpcClient].
ProviderSetupRpcClient? providerSetupRpcClientFor(Object adapter) {
  if (adapter is GetterRpcClient) {
    return ProviderSetupRpcClient(adapter);
  }
  return null;
}

String _reqString(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is String) return value;
  throw FormatException('Expected string for "$key", got $value');
}

String? _optString(Map<String, Object?> json, String key) {
  final value = json[key];
  return value is String ? value : null;
}

int? _optInt(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

Map<String, Object?> _reqMap(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is Map<String, Object?>) return value;
  if (value is Map) return value.cast<String, Object?>();
  throw FormatException('Expected object for "$key", got $value');
}

Map<String, Object?> _optMap(Object? raw) {
  if (raw is Map<String, Object?>) {
    return Map<String, Object?>.unmodifiable(raw);
  }
  if (raw is Map) {
    return Map<String, Object?>.unmodifiable(raw.cast<String, Object?>());
  }
  return const <String, Object?>{};
}

List<String> _optStringList(Object? raw) {
  if (raw is! List) return const <String>[];
  return List<String>.unmodifiable(raw.whereType<String>());
}

List<T> _optObjectList<T>(
  Object? raw,
  T Function(Map<String, Object?>) fromJson,
) {
  if (raw is! List) return const <Never>[];
  return List<T>.unmodifiable(<T>[
    for (final item in raw)
      if (item is Map<String, Object?>)
        fromJson(item)
      else if (item is Map)
        fromJson(item.cast<String, Object?>()),
  ]);
}
