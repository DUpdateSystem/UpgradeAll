import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/source_remediation.dart';
import '../l10n/gen/app_localizations.dart';
import 'external_url_opener.dart';
import 'window_size.dart';

/// Callback to persist a scoped secret (`<source_id>.*`).
typedef SaveRemediationSecret =
    Future<void> Function(String providerId, String key, String value);

/// Callback to persist a scoped non-secret option (`<source_id>.*`).
typedef SaveRemediationOption =
    Future<void> Function(String providerId, String key, String value);

/// Callback to open a validated `https://` URL externally.
typedef OpenRemediationUrl = Future<bool> Function(String url);

/// Renders a validated [SourceRemediation] card with localized guidance,
/// visible-domain `https://` links, and safe executable actions.
class SourceRemediationCard extends StatefulWidget {
  const SourceRemediationCard({
    super.key,
    required this.remediation,
    this.onSaveSecret,
    this.onSaveOption,
    this.onGrantPermission,
    this.onRetry,
    this.onOpenUrl,
  });

  final SourceRemediation remediation;
  final SaveRemediationSecret? onSaveSecret;
  final SaveRemediationOption? onSaveOption;
  final Future<void> Function(String permissionId)? onGrantPermission;
  final Future<void> Function()? onRetry;
  final OpenRemediationUrl? onOpenUrl;

  @override
  State<SourceRemediationCard> createState() => _SourceRemediationCardState();
}

class _SourceRemediationCardState extends State<SourceRemediationCard> {
  bool _busy = false;
  String? _actionError;

  Future<void> _openLink(RemediationLink link) async {
    final opener = widget.onOpenUrl ?? openExternalHttpsUrl;
    final opened = await opener(link.url);
    if (!mounted) return;
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: link.url));
      if (!mounted) return;
      final locale = Localizations.maybeLocaleOf(context);
      final copied = LocalizedText.tryParse(<String, String>{
        'en-US': 'Copied link (${link.host}). Open it in your browser.',
        'zh-Hans': '已复制链接（${link.host}），请在浏览器中打开。',
        'zh-Hant': '已複製連結（${link.host}），請在瀏覽器中開啟。',
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(copied?.resolve(locale) ?? '')));
    }
  }

  Future<void> _handleConfigureSecret(ConfigureSecretAction action) async {
    final saveSecret = widget.onSaveSecret;
    if (saveSecret == null || _busy) return;
    final locale = Localizations.maybeLocaleOf(context);
    final l10n = AppLocalizations.of(context);
    final value = await showDialog<String>(
      context: context,
      useSafeArea: false,
      builder: (context) => _SecretInputDialog(
        title: action.title.resolve(locale),
        placeholder: action.placeholder,
        help: action.help?.resolve(locale),
        cancelLabel: l10n.cancel,
        saveLabel: l10n.save,
      ),
    );
    if (value == null || value.isEmpty || !mounted) return;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await saveSecret(action.providerId, action.key, value);
      if (!mounted) return;
      if (action.retryAfterSave && widget.onRetry != null) {
        await widget.onRetry!();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleConfigureOption(ConfigureOptionAction action) async {
    final saveOption = widget.onSaveOption;
    if (saveOption == null || _busy) return;
    final locale = Localizations.maybeLocaleOf(context);
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      useSafeArea: false,
      builder: (context) => windowDialog(
        context,
        icon: const Icon(Icons.tune),
        title: Text(action.title.resolve(locale)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (action.help != null) ...<Widget>[
              Text(action.help!.resolve(locale)),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(hintText: action.placeholder),
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || value.isEmpty || !mounted) return;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await saveOption(action.providerId, action.key, value);
      if (!mounted) return;
      if (action.retryAfterSave && widget.onRetry != null) {
        await widget.onRetry!();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleGrantPermission(GrantPermissionAction action) async {
    final grant = widget.onGrantPermission;
    if (grant == null || _busy) return;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await grant(action.permissionId);
      if (!mounted) return;
      if (action.retryAfterGrant && widget.onRetry != null) {
        await widget.onRetry!();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionError = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleRetry() async {
    if (widget.onRetry == null || _busy) return;
    setState(() {
      _busy = true;
      _actionError = null;
    });
    try {
      await widget.onRetry!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.maybeLocaleOf(context);
    final rem = widget.remediation;

    final (
      Color containerColor,
      Color onContainerColor,
      IconData icon,
    ) = switch (rem.severity) {
      RemediationSeverity.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
      RemediationSeverity.warning => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        Icons.warning_amber_rounded,
      ),
      RemediationSeverity.info => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        Icons.info_outline,
      ),
    };

    return Card(
      key: ValueKey<String>('remediation.card.${rem.code}'),
      color: containerColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, color: onContainerColor, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    rem.title.resolve(locale),
                    style: textTheme.titleSmall?.copyWith(
                      color: onContainerColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              rem.message.resolve(locale),
              style: textTheme.bodyMedium?.copyWith(color: onContainerColor),
            ),
            if (rem.links.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final link in rem.links)
                    OutlinedButton.icon(
                      key: ValueKey<String>('remediation.link.${link.host}'),
                      onPressed: _busy ? null : () => _openLink(link),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(
                        '${link.label.resolve(locale)} (${link.host})',
                      ),
                    ),
                ],
              ),
            ],
            if (rem.actions.isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final action in rem.actions)
                    _buildActionButton(action, locale),
                ],
              ),
            ],
            if (_actionError != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _actionError!,
                style: textTheme.bodySmall?.copyWith(color: scheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(RemediationAction action, Locale? locale) {
    final label = action.label.resolve(locale);
    final VoidCallback? onPressed = _busy
        ? null
        : switch (action) {
            ConfigureSecretAction a =>
              widget.onSaveSecret == null
                  ? null
                  : () => _handleConfigureSecret(a),
            ConfigureOptionAction a =>
              widget.onSaveOption == null
                  ? null
                  : () => _handleConfigureOption(a),
            GrantPermissionAction a =>
              widget.onGrantPermission == null
                  ? null
                  : () => _handleGrantPermission(a),
            RetryRemediationAction() =>
              widget.onRetry == null ? null : _handleRetry,
          };
    final key = switch (action) {
      ConfigureSecretAction a => ValueKey<String>(
        'remediation.action.secret.${a.key}',
      ),
      ConfigureOptionAction a => ValueKey<String>(
        'remediation.action.option.${a.key}',
      ),
      GrantPermissionAction a => ValueKey<String>(
        'remediation.action.permission.${a.permissionId}',
      ),
      RetryRemediationAction() => const ValueKey<String>(
        'remediation.action.retry',
      ),
    };
    if (action.primary) {
      return FilledButton.icon(
        key: key,
        onPressed: onPressed,
        icon: Icon(_actionIcon(action), size: 18),
        label: Text(label),
      );
    }
    return OutlinedButton.icon(
      key: key,
      onPressed: onPressed,
      icon: Icon(_actionIcon(action), size: 18),
      label: Text(label),
    );
  }

  IconData _actionIcon(RemediationAction action) => switch (action) {
    ConfigureSecretAction() => Icons.key_outlined,
    ConfigureOptionAction() => Icons.tune,
    GrantPermissionAction() => Icons.verified_user_outlined,
    RetryRemediationAction() => Icons.refresh,
  };
}

class _SecretInputDialog extends StatefulWidget {
  const _SecretInputDialog({
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
    this.placeholder,
    this.help,
  });

  final String title;
  final String cancelLabel;
  final String saveLabel;
  final String? placeholder;
  final String? help;

  @override
  State<_SecretInputDialog> createState() => _SecretInputDialogState();
}

class _SecretInputDialogState extends State<_SecretInputDialog> {
  final TextEditingController _controller = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _controller.clear();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return;
    _controller.clear();
    Navigator.pop(context, trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return windowDialog(
      context,
      icon: const Icon(Icons.key_outlined),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.help != null && widget.help!.isNotEmpty) ...<Widget>[
            Text(widget.help!),
            const SizedBox(height: 12),
          ],
          TextField(
            key: const ValueKey<String>('remediation.secret.input'),
            controller: _controller,
            autofocus: true,
            obscureText: _obscure,
            enableSuggestions: false,
            autocorrect: false,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: widget.placeholder,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        FilledButton(
          key: const ValueKey<String>('remediation.secret.save'),
          onPressed: _submit,
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}
