import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/telegram_auth_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/external_url_opener.dart';
import '../autogen/autogen_url_parser.dart';

enum TelegramSourceUiMode { mtproto, anonymous }

/// Two-layer Telegram Channel setup card with:
/// - Highlighted primary button: **MTProto mode (Recommended)**
/// - Secondary button: **Anonymous public mode** (`t.me/s/`)
/// - Step-by-step localized guide to obtain personal `api_id` & `api_hash`
///   at https://my.telegram.org/apps (no built-in shared credentials!)
/// - Phone -> login code -> optional 2FA password login flow
/// - `Esc` / Back unsaved-changes guard (second `Esc` only closes dialog)
class TelegramChannelSetupCard extends StatefulWidget {
  const TelegramChannelSetupCard({
    super.key,
    required this.authClient,
    this.initialMode = TelegramSourceUiMode.mtproto,
    this.initialChannel = '',
    this.onOpenUrl,
  });

  final TelegramAuthRpcClient authClient;
  final TelegramSourceUiMode initialMode;
  final String initialChannel;
  final Future<bool> Function(String url)? onOpenUrl;

  static const Key mtprotoModeButtonKey = Key('telegram_mode_mtproto_button');
  static const Key anonymousModeButtonKey = Key('telegram_mode_anonymous_button');
  static const Key apiGuideCardKey = Key('telegram_api_guide_card');
  static const Key apiIdFieldKey = Key('telegram_api_id_field');
  static const Key apiHashFieldKey = Key('telegram_api_hash_field');
  static const Key phoneFieldKey = Key('telegram_phone_field');
  static const Key codeFieldKey = Key('telegram_code_field');
  static const Key passwordFieldKey = Key('telegram_password_field');
  static const Key channelInputFieldKey = Key('telegram_channel_input_field');
  static const Key fileRegexFieldKey = Key('telegram_file_regex_field');
  static const Key versionRegexFieldKey = Key('telegram_version_regex_field');

  @override
  State<TelegramChannelSetupCard> createState() =>
      _TelegramChannelSetupCardState();
}

class _TelegramChannelSetupCardState extends State<TelegramChannelSetupCard> {
  late TelegramSourceUiMode _mode = widget.initialMode;
  late final TextEditingController _apiIdController = TextEditingController();
  late final TextEditingController _apiHashController = TextEditingController();
  late final TextEditingController _phoneController = TextEditingController();
  late final TextEditingController _codeController = TextEditingController();
  late final TextEditingController _passwordController = TextEditingController();
  late final TextEditingController _channelController = TextEditingController(
    text: widget.initialChannel,
  );
  late final TextEditingController _fileRegexController = TextEditingController();
  late final TextEditingController _versionRegexController = TextEditingController();

  TelegramAuthStatus? _status;
  bool _loadingStatus = true;
  bool _busy = false;
  bool _obscureApiHash = true;
  bool _obscurePassword = true;
  String? _error;
  String? _infoMessage;
  bool _unsavedDialogOpen = false;
  bool _allowPopOnce = false;

  bool get _hasUnsavedChanges =>
      _apiIdController.text.trim().isNotEmpty ||
      _apiHashController.text.trim().isNotEmpty ||
      _phoneController.text.trim().isNotEmpty ||
      _codeController.text.trim().isNotEmpty ||
      _passwordController.text.trim().isNotEmpty ||
      _channelController.text.trim() != widget.initialChannel.trim() ||
      _fileRegexController.text.trim().isNotEmpty ||
      _versionRegexController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    for (final c in <TextEditingController>[
      _apiIdController,
      _apiHashController,
      _phoneController,
      _codeController,
      _passwordController,
      _channelController,
      _fileRegexController,
      _versionRegexController,
    ]) {
      c.addListener(_onFieldChanged);
    }
    _refreshStatus();
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _apiIdController.dispose();
    _apiHashController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _channelController.dispose();
    _fileRegexController.dispose();
    _versionRegexController.dispose();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    setState(() {
      _loadingStatus = true;
    });
    try {
      final st = await widget.authClient.status();
      if (!mounted) return;
      setState(() {
        _status = st;
        _loadingStatus = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadingStatus = false;
        _error = '$e';
      });
    }
  }

  Future<void> _openGuideUrl() async {
    final opener = widget.onOpenUrl ?? openExternalHttpsUrl;
    await opener(kTelegramMyAppsUrl);
  }

  Future<void> _handleBackOrEsc() async {
    if (_unsavedDialogOpen) return;
    if (!_hasUnsavedChanges) {
      if (mounted && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }
    _unsavedDialogOpen = true;
    final l10n = AppLocalizations.of(context);
    // Pressing Esc or Back while this dialog is open only dismisses the dialog
    // (returns null -> keep editing), never making a destructive choice for the user.
    final choice = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.telegramUnsavedChangesTitle),
        content: Text(l10n.telegramUnsavedChangesBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('keep'),
            child: Text(l10n.telegramUnsavedKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('discard'),
            child: Text(l10n.telegramUnsavedDiscardAndExit),
          ),
        ],
      ),
    );
    _unsavedDialogOpen = false;
    if (!mounted) return;
    if (choice == 'discard') {
      setState(() => _allowPopOnce = true);
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _startPhoneLogin() async {
    final l10n = AppLocalizations.of(context);
    final apiIdRaw = _apiIdController.text.trim();
    final apiHashRaw = _apiHashController.text.trim();
    final phoneRaw = _phoneController.text.trim();

    final parsedId = int.tryParse(apiIdRaw);
    if (parsedId == null || parsedId <= 0) {
      setState(() {
        _error = l10n.telegramValidationApiIdRequired;
        _infoMessage = null;
      });
      return;
    }
    if (apiHashRaw.isEmpty) {
      setState(() {
        _error = l10n.telegramValidationApiHashRequired;
        _infoMessage = null;
      });
      return;
    }
    if (phoneRaw.isEmpty) {
      setState(() {
        _error = l10n.telegramValidationPhoneRequired;
        _infoMessage = null;
      });
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
      _infoMessage = null;
    });
    try {
      await widget.authClient.startPhone(
        apiId: apiIdRaw,
        apiHash: apiHashRaw,
        phone: phoneRaw,
      );
      final st = await widget.authClient.status();
      if (!mounted) return;
      setState(() {
        _status = st;
        _busy = false;
        _infoMessage = l10n.telegramLoginCodeSent;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  Future<void> _verifyCode() async {
    final l10n = AppLocalizations.of(context);
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() => _error = l10n.telegramValidationCodeRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _infoMessage = null;
    });
    try {
      final res = await widget.authClient.verifyCode(code);
      final st = await widget.authClient.status();
      if (!mounted) return;
      setState(() {
        _status = st;
        _busy = false;
        if (res.isAuthorized) {
          _codeController.clear();
          _apiIdController.clear();
          _apiHashController.clear();
          _phoneController.clear();
          _infoMessage = l10n.telegramMtprotoSignedIn;
        } else if (res.needsPassword) {
          _infoMessage = l10n.telegramTwoFactorRequired;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  Future<void> _verifyPassword() async {
    final l10n = AppLocalizations.of(context);
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _error = l10n.telegramValidationPasswordRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _infoMessage = null;
    });
    try {
      await widget.authClient.verifyPassword(password);
      final st = await widget.authClient.status();
      if (!mounted) return;
      setState(() {
        _status = st;
        _busy = false;
        _passwordController.clear();
        _codeController.clear();
        _apiIdController.clear();
        _apiHashController.clear();
        _phoneController.clear();
        _infoMessage = l10n.telegramMtprotoSignedIn;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  Future<void> _logout() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
      _infoMessage = null;
    });
    try {
      await widget.authClient.logout(clearApiCredentials: false);
      final st = await widget.authClient.status();
      if (!mounted) return;
      setState(() {
        _status = st;
        _busy = false;
        _infoMessage = l10n.telegramMtprotoSignedOut;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final parsedChannel = parseTelegramChannelUrl(_channelController.text);
    final isAuthorized = _status?.authorized == true;
    final pendingStep = _status?.pendingStep ?? TelegramAuthPendingStep.none;

    return PopScope(
      canPop: _allowPopOnce || !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackOrEsc();
        }
      },
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.escape): _handleBackOrEsc,
        },
        child: Focus(
          autofocus: false,
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.telegramSourceTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.telegramSourceSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Two-layer mode selector: MTProto (Recommended) highlighted primary button!
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        key: TelegramChannelSetupCard.mtprotoModeButtonKey,
                        onPressed: () =>
                            setState(() => _mode = TelegramSourceUiMode.mtproto),
                        style: FilledButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                          elevation: _mode == TelegramSourceUiMode.mtproto ? 3 : 0,
                        ),
                        icon: const Icon(Icons.verified_outlined),
                        label: Text(l10n.telegramModeMtprotoRecommended),
                      ),
                      OutlinedButton.icon(
                        key: TelegramChannelSetupCard.anonymousModeButtonKey,
                        onPressed: () => setState(
                          () => _mode = TelegramSourceUiMode.anonymous,
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: _mode == TelegramSourceUiMode.anonymous
                                ? cs.primary
                                : cs.outline,
                            width: _mode == TelegramSourceUiMode.anonymous ? 2 : 1,
                          ),
                        ),
                        icon: const Icon(Icons.public_outlined),
                        label: Text(l10n.telegramModeAnonymousPublic),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_mode == TelegramSourceUiMode.anonymous) ...<Widget>[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        l10n.telegramAnonymousModeDescription,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ] else ...<Widget>[
                    // Step-by-step my.telegram.org/apps guide (NO built-in credentials!)
                    Container(
                      key: TelegramChannelSetupCard.apiGuideCardKey,
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cs.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: cs.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.telegramApiGuideTitle,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.telegramApiGuideSteps,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _openGuideUrl,
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: Text(l10n.telegramApiGuideOpenPortal),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_loadingStatus)
                      const LinearProgressIndicator()
                    else if (isAuthorized) ...<Widget>[
                      Row(
                        children: <Widget>[
                          Icon(Icons.check_circle, color: cs.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.telegramMtprotoAuthorizedStatus,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          OutlinedButton(
                            onPressed: _busy ? null : _logout,
                            child: Text(l10n.telegramSignOutButton),
                          ),
                        ],
                      ),
                    ] else ...<Widget>[
                      TextField(
                        key: TelegramChannelSetupCard.apiIdFieldKey,
                        controller: _apiIdController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.telegramApiIdLabel,
                          hintText: '12345678',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: TelegramChannelSetupCard.apiHashFieldKey,
                        controller: _apiHashController,
                        obscureText: _obscureApiHash,
                        decoration: InputDecoration(
                          labelText: l10n.telegramApiHashLabel,
                          hintText: '0123456789abcdef0123456789abcdef',
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscureApiHash = !_obscureApiHash,
                            ),
                            icon: Icon(
                              _obscureApiHash
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: TelegramChannelSetupCard.phoneFieldKey,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: l10n.telegramPhoneLabel,
                          hintText: '+8613800138000',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: _busy ? null : _startPhoneLogin,
                        child: Text(l10n.telegramSendCodeButton),
                      ),
                      if (pendingStep == TelegramAuthPendingStep.code) ...<Widget>[
                        const SizedBox(height: 12),
                        TextField(
                          key: TelegramChannelSetupCard.codeFieldKey,
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: l10n.telegramLoginCodeLabel,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _busy ? null : _verifyCode,
                          child: Text(l10n.telegramVerifyCodeButton),
                        ),
                      ],
                      if (pendingStep == TelegramAuthPendingStep.password) ...<Widget>[
                        const SizedBox(height: 12),
                        TextField(
                          key: TelegramChannelSetupCard.passwordFieldKey,
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: l10n.telegramTwoFactorPasswordLabel,
                            helperText: _status?.passwordHint,
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton(
                          onPressed: _busy ? null : _verifyPassword,
                          child: Text(l10n.telegramVerifyPasswordButton),
                        ),
                      ],
                    ],
                  ],

                  if (_error != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      _error!,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
                    ),
                  ],
                  if (_infoMessage != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      _infoMessage!,
                      style: theme.textTheme.bodySmall?.copyWith(color: cs.primary),
                    ),
                  ],

                  const Divider(height: 24),
                  TextField(
                    key: TelegramChannelSetupCard.channelInputFieldKey,
                    controller: _channelController,
                    decoration: InputDecoration(
                      labelText: l10n.telegramChannelInputLabel,
                      hintText: '@upallci / https://t.me/upallci / https://t.me/c/123456',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (parsedChannel != null) ...<Widget>[
                    const SizedBox(height: 6),
                    Text(
                      parsedChannel.requiresMtproto
                          ? l10n.telegramDetectedPrivateChannel(parsedChannel.displayLabel)
                          : l10n.telegramDetectedPublicChannel(parsedChannel.displayLabel),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: parsedChannel.requiresMtproto ? cs.tertiary : cs.primary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          key: TelegramChannelSetupCard.fileRegexFieldKey,
                          controller: _fileRegexController,
                          decoration: InputDecoration(
                            labelText: l10n.telegramFileRegexLabel,
                            hintText: r'arm64-v8a.*\.apk$',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          key: TelegramChannelSetupCard.versionRegexFieldKey,
                          controller: _versionRegexController,
                          decoration: InputDecoration(
                            labelText: l10n.telegramVersionRegexLabel,
                            hintText: r'v(\d+\.\d+\.\d+)',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
