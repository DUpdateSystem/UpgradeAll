import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/data_host_client.dart';
import '../../data/provider_discover_rpc.dart';
import '../../data/provider_setup_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/external_url_opener.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';

/// Maps a raw GitHub or GitLab scope ID to a localized human-readable label.
String describeTokenScope(String rawScope, AppLocalizations l10n) {
  final normalized = rawScope.trim().toLowerCase();
  return switch (normalized) {
    'read_api' => l10n.scopeDescReadApi,
    'api' => l10n.scopeDescApi,
    'read_user' || 'read:user' || 'user:read' => l10n.scopeDescReadUser,
    'read_repository' => l10n.scopeDescReadRepository,
    'read_registry' => l10n.scopeDescReadRegistry,
    'repo' => l10n.scopeDescRepo,
    'public_repo' => l10n.scopeDescPublicRepo,
    'read:org' => l10n.scopeDescReadOrg,
    'read:packages' => l10n.scopeDescReadPackages,
    'starring:read' => l10n.scopeDescStarringRead,
    'public_read_only' => l10n.scopeDescPublicReadOnly,
    _ => l10n.scopeDescOther,
  };
}

String _providerDisplayName(String providerId) => switch (providerId) {
  'github' => 'GitHub',
  'gitlab' => 'GitLab',
  _ => providerId,
};

String _secretRefForProvider(String providerId) => switch (providerId) {
  'github' => 'github.pat',
  'gitlab' => 'gitlab.private_token',
  _ => '$providerId.token',
};

/// Result returned when the user saves a PAT via [showBindPatDialog].
class BindPatDialogResult {
  const BindPatDialogResult({required this.saved, this.host});
  final bool saved;
  final String? host;
}

/// Opens a masked PAT binding dialog for GitHub or GitLab with a pre-filled
/// minimal read-only PAT creation URL, saving through `provider.setup.put_secret`.
Future<BindPatDialogResult?> showBindPatDialog(
  BuildContext context, {
  required String providerId,
  String? initialHost,
}) {
  return showDialog<BindPatDialogResult>(
    context: context,
    builder: (dialogContext) => _BindPatDialog(
      providerId: providerId,
      initialHost: initialHost,
    ),
  );
}

class _BindPatDialog extends StatefulWidget {
  const _BindPatDialog({required this.providerId, this.initialHost});

  final String providerId;
  final String? initialHost;

  @override
  State<_BindPatDialog> createState() => _BindPatDialogState();
}

class _BindPatDialogState extends State<_BindPatDialog> {
  final _tokenController = TextEditingController();
  late final TextEditingController _hostController = TextEditingController(
    text: widget.initialHost ?? '',
  );
  bool _obscure = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _tokenController.dispose();
    _hostController.dispose();
    super.dispose();
  }

  String get _createUrl => widget.providerId == 'gitlab'
      ? gitlabPrefilledPatUrl(host: _hostController.text)
      : kGithubPrefilledPatUrl;

  Future<void> _openCreateUrl() async {
    final url = _createUrl;
    final opened = await openExternalHttpsUrl(url);
    if (!opened && mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).copiedToClipboard)),
      );
    }
  }

  Future<void> _save() async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final services = AppServices.of(context);
    final secretRef = _secretRefForProvider(widget.providerId);
    try {
      final setupRpc = providerSetupRpcClientFor(services.getter);
      if (setupRpc != null) {
        await setupRpc.putSecret(widget.providerId, secretRef, token);
      } else {
        await const MethodChannelDataHostClient().putSecret(secretRef, token);
      }
      if (!mounted) return;
      final host = _hostController.text.trim();
      Navigator.of(context).pop(
        BindPatDialogResult(saved: true, host: host.isEmpty ? null : host),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = userFacingDetail(AppLocalizations.of(context), '$error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final providerName = _providerDisplayName(widget.providerId);
    return AlertDialog(
      title: Text(l10n.discoverBindPatTitle(providerName)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.discoverBindPatBody),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _saving ? null : _openCreateUrl,
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(l10n.discoverCreatePatLink(providerName)),
            ),
            if (widget.providerId == 'gitlab') ...<Widget>[
              const SizedBox(height: 8),
              TextField(
                controller: _hostController,
                enabled: !_saving,
                decoration: InputDecoration(
                  labelText: l10n.discoverGitlabHostLabel,
                  hintText: l10n.discoverGitlabHostHint,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _tokenController,
              enabled: !_saving,
              obscureText: _obscure,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.discoverPatFieldLabel,
                hintText: widget.providerId == 'github'
                    ? 'github_pat_...'
                    : 'glpat-...',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.save),
        ),
      ],
    );
  }
}

/// Opens the "查看权限 / Check scopes" dialog for a configured GitHub or GitLab PAT.
///
/// Shows localized human-readable permission descriptions by default and
/// provides an `Icons.info_outline` button to reveal raw scope IDs.
Future<void> showTokenScopesDialog(
  BuildContext context, {
  required String providerId,
  String? host,
  ProviderDiscoverRpcClient? clientOverride,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _TokenScopesDialog(
      providerId: providerId,
      host: host,
      clientOverride: clientOverride,
    ),
  );
}

class _TokenScopesDialog extends StatefulWidget {
  const _TokenScopesDialog({
    required this.providerId,
    this.host,
    this.clientOverride,
  });

  final String providerId;
  final String? host;
  final ProviderDiscoverRpcClient? clientOverride;

  @override
  State<_TokenScopesDialog> createState() => _TokenScopesDialogState();
}

class _TokenScopesDialogState extends State<_TokenScopesDialog> {
  TokenInspectionResult? _result;
  String? _error;
  bool _loading = true;
  bool _showRawIds = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final client =
        widget.clientOverride ??
        providerDiscoverRpcClientFor(AppServices.of(context).getter);
    if (client == null) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'RPC unavailable';
      });
      return;
    }
    try {
      final result = await client.inspectToken(
        providerId: widget.providerId,
        host: widget.host,
      );
      if (!mounted) return;
      setState(() {
        _result = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = userFacingDetail(AppLocalizations.of(context), '$error');
        _loading = false;
      });
    }
  }

  String _tokenKindLabel(String? kind, AppLocalizations l10n) => switch (kind) {
    'fine_grained' => l10n.tokenScopesKindFineGrained,
    'classic' => l10n.tokenScopesKindClassic,
    'gitlab_pat' => l10n.tokenScopesKindGitlab,
    _ => kind ?? '',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final providerName = _providerDisplayName(widget.providerId);

    return AlertDialog(
      title: Row(
        children: <Widget>[
          Expanded(child: Text(l10n.tokenScopesDialogTitle(providerName))),
          if (_result != null && _result!.isOk)
            IconButton(
              key: AppKeys.tokenScopesInfoButton,
              tooltip: l10n.tokenScopesInfoTooltip,
              icon: Icon(
                _showRawIds ? Icons.info : Icons.info_outline,
                color: _showRawIds ? scheme.primary : null,
              ),
              onPressed: () => setState(() => _showRawIds = !_showRawIds),
            ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _buildContent(context, l10n, theme, scheme, providerName),
      ),
      actions: <Widget>[
        if (!_loading)
          TextButton(onPressed: _load, child: Text(l10n.retry)),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    ColorScheme scheme,
    String providerName,
  ) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Text(_error!, style: TextStyle(color: scheme.error));
    }
    final res = _result;
    if (res == null || res.needsAuth) {
      return Text(
        res?.authReason == 'missing_secret'
            ? l10n.discoverBindPatBody
            : l10n.discoverBindPatRejectedBody(providerName),
      );
    }

    final scopeDescriptions = <String>[];
    final seen = <String>{};
    for (final raw in res.scopes) {
      final desc = describeTokenScope(raw, l10n);
      if (seen.add(desc)) {
        scopeDescriptions.add(desc);
      }
    }
    if (scopeDescriptions.isEmpty) {
      scopeDescriptions.add(l10n.scopeDescPublicReadOnly);
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (res.accountLabel != null)
            _metaRow(
              theme,
              scheme,
              res.providerId == 'gitlab'
                  ? l10n.tokenScopesTokenNameLabel
                  : l10n.tokenScopesAccountLabel,
              res.accountLabel!,
            ),
          if (res.tokenKind != null)
            _metaRow(
              theme,
              scheme,
              l10n.tokenScopesTokenKindLabel,
              _tokenKindLabel(res.tokenKind, l10n),
            ),
          if (res.rateLimit != null && res.rateLimitRemaining != null)
            _metaRow(
              theme,
              scheme,
              l10n.tokenScopesRateLimitLabel,
              l10n.tokenScopesRateLimitValue(
                res.rateLimitRemaining!,
                res.rateLimit!,
              ),
            ),
          if (res.expiresAt != null)
            _metaRow(theme, scheme, l10n.tokenScopesExpiresLabel, res.expiresAt!),
          if (res.active != null || res.revoked != null)
            _metaRow(
              theme,
              scheme,
              l10n.tokenScopesStatusLabel,
              res.revoked == true
                  ? l10n.tokenScopesStatusRevoked
                  : (res.active == false
                        ? l10n.tokenScopesStatusInactive
                        : l10n.tokenScopesStatusActive),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.tokenScopesPermissionsHeader,
            style: theme.textTheme.labelLarge,
          ),
          const SizedBox(height: 8),
          if (res.starredReposAccess != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: StatusBadge(
                label: res.starredReposAccess!
                    ? l10n.tokenScopesStarredAccessGranted
                    : l10n.tokenScopesStarredAccessDenied,
                tone: res.starredReposAccess!
                    ? StatusTone.primary
                    : StatusTone.tertiary,
              ),
            ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final desc in scopeDescriptions)
                Chip(
                  label: Text(desc),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          if (_showRawIds) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              key: AppKeys.tokenScopesRawIds,
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.tokenScopesRawIdsHeader,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    res.scopes.isEmpty
                        ? l10n.tokenScopesNoRawIds
                        : res.scopes.join(', '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metaRow(
    ThemeData theme,
    ColorScheme scheme,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodySmall)),
        ],
      ),
    );
  }
}
