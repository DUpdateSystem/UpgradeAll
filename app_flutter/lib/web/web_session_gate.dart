import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../app/app.dart';
import '../app/theme.dart';
import '../data/getter_rpc.dart';
import '../data/remote_getter_rpc.dart';
import '../l10n/app_locales.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/ui_labels.dart';
import '../shared/upgradeall_logo.dart';
import 'web_app_settings.dart';
import 'web_cjk_font.dart';
import 'web_getter_adapter.dart';
import 'web_storage.dart';

typedef WebRpcClientFactory =
    GetterRpcClient Function(RemoteEndpoint endpoint, String token);

/// Authentication gate for the browser-hosted UpgradeAll Web UI.
///
/// Reuses the full [UpgradeAllApp] once signed in with a valid server token.
/// Tokens are kept in `sessionStorage` only (never `localStorage` or service
/// worker caches) and cleared along with cached package summaries on sign-out.
class WebSessionGate extends StatefulWidget {
  const WebSessionGate({
    super.key,
    this.endpoint,
    this.storage,
    this.clientFactory,
  });

  final RemoteEndpoint? endpoint;
  final WebSessionStorage? storage;
  final WebRpcClientFactory? clientFactory;

  @override
  State<WebSessionGate> createState() => _WebSessionGateState();
}

class _WebSessionGateState extends State<WebSessionGate> {
  late final RemoteEndpoint _endpoint =
      widget.endpoint ?? defaultSameOriginRpcEndpoint();
  late final WebSessionStorage _storage =
      widget.storage ?? createDefaultWebSessionStorage();
  final TextEditingController _tokenController = TextEditingController();

  final WebAppSettings _settings = WebAppSettings();
  WebGetterAdapter? _adapter;
  bool _checking = false;
  bool _obscureToken = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_settings.restore());
    final fragmentToken = consumeLocalhostFragmentToken();
    if (fragmentToken != null && fragmentToken.isNotEmpty) {
      _storage.writeToken(fragmentToken);
      _tokenController.text = fragmentToken;
      _adapter = _makeAdapter(_makeClient(fragmentToken));
      return;
    }
    final savedToken = _storage.readToken();
    if (savedToken != null && savedToken.isNotEmpty) {
      _tokenController.text = savedToken;
      // Offline-first: mount the app immediately with the saved token so any
      // cached snapshot renders right away while background refresh runs.
      // Only an explicit HTTP 401 (-32001) or manual sign-out clears the token.
      _adapter = _makeAdapter(_makeClient(savedToken));
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  GetterRpcClient _makeClient(String token) {
    final factory = widget.clientFactory;
    if (factory != null) return factory(_endpoint, token);
    return RemoteGetterRpcClient(
      _endpoint,
      tokenProvider: () async => token,
      timeout: const Duration(seconds: defaultWebHttpTimeoutSeconds),
      timeoutProvider: () => Duration(
        seconds:
            _storage.readHttpTimeoutSeconds() ?? defaultWebHttpTimeoutSeconds,
      ),
    );
  }

  WebGetterAdapter _makeAdapter(
    GetterRpcClient client, {
    Map<String, Object?>? initialWorldResult,
  }) {
    final display = _endpoint.httpUri?.host ?? _endpoint.host;
    return WebGetterAdapter(
      client: client,
      storage: _storage,
      displayName: display,
      onUnauthorized: _signOut,
      initialWorldResult: initialWorldResult,
    );
  }

  Future<void> _signInWithToken(String rawToken, {bool silent = false}) async {
    final token = rawToken.trim();
    if (token.isEmpty) {
      if (!silent) {
        setState(() => _errorMessage = 'empty');
      }
      return;
    }
    setState(() {
      _checking = true;
      _errorMessage = null;
    });
    final client = _makeClient(token);
    final probe = await probeRemoteGetter(client);
    if (!mounted) return;
    if (!probe.reachable) {
      final probeMessage = (probe.message ?? '').toLowerCase();
      final isUnauthorized =
          probe.errorCode == -32001 &&
          (probeMessage.contains('unauthorized') ||
              probeMessage.contains('invalid or missing token'));
      final isForbidden = probe.errorCode == -32003;
      if (silent && isUnauthorized) {
        _storage.clearToken();
      }
      final msg = probe.message ?? '';
      final lower = msg.toLowerCase();
      final code =
          isUnauthorized ||
              lower.contains('unauthorized') ||
              lower.contains('invalid or missing token')
          ? 'unauthorized'
          : isForbidden ||
                lower.contains('allowlist') ||
                lower.contains('forbidden')
          ? 'forbidden'
          : (msg.isEmpty ? 'unreachable' : msg);
      setState(() {
        _checking = false;
        _adapter = null;
        _errorMessage = code;
      });
      return;
    }
    _storage.writeToken(token);
    final adapter = _makeAdapter(
      client,
      initialWorldResult: probe.worldListResult,
    );
    setState(() {
      _checking = false;
      _errorMessage = null;
      _adapter = adapter;
    });
  }

  void _signOut() {
    _adapter?.clearCache();
    _storage.clearToken();
    _storage.clearCachedSnapshot();
    _tokenController.clear();
    if (!mounted) return;
    setState(() {
      _adapter = null;
      _checking = false;
      _errorMessage = null;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ensureWebCjkFontLoaded();
  }

  @override
  Widget build(BuildContext context) {
    final adapter = _adapter;
    if (adapter != null) {
      return UpgradeAllApp(
        getter: adapter,
        settings: _settings,
        onSignOut: _signOut,
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: buildUpgradeAllTheme(brightness: Brightness.light),
      darkTheme: buildUpgradeAllTheme(brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveAppLocale,
      home: _WebSignInPage(
        serverLabel:
            _endpoint.httpUri?.origin ?? '${_endpoint.host}:${_endpoint.port}',
        tokenController: _tokenController,
        obscureToken: _obscureToken,
        checking: _checking,
        errorMessage: _errorMessage,
        onToggleObscure: () => setState(() => _obscureToken = !_obscureToken),
        onSubmit: () => _signInWithToken(_tokenController.text),
      ),
    );
  }
}

class _WebSignInPage extends StatelessWidget {
  const _WebSignInPage({
    required this.serverLabel,
    required this.tokenController,
    required this.obscureToken,
    required this.checking,
    required this.errorMessage,
    required this.onToggleObscure,
    required this.onSubmit,
  });

  final String serverLabel;
  final TextEditingController tokenController;
  final bool obscureToken;
  final bool checking;
  final String? errorMessage;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final resolvedError = switch (errorMessage) {
      null => null,
      'empty' => l10n.webSignInTokenRequired,
      'unauthorized' => l10n.webSignInUnauthorized,
      'forbidden' => l10n.webSignInForbidden,
      'unreachable' => l10n.webSignInUnreachable,
      final detail => userFacingDetail(l10n, detail),
    };

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          const UpgradeAllLogo(size: 40),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.webSignInTitle,
                                  style: theme.textTheme.titleLarge,
                                ),
                                Text(
                                  serverLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.webSignInBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        key: const ValueKey<String>('web-token-field'),
                        controller: tokenController,
                        obscureText: obscureToken,
                        autocorrect: false,
                        enableSuggestions: false,
                        enabled: !checking,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => onSubmit(),
                        decoration: InputDecoration(
                          labelText: l10n.webSignInTokenLabel,
                          hintText: l10n.webSignInTokenHint,
                          suffixIcon: IconButton(
                            tooltip: obscureToken ? l10n.show : l10n.hide,
                            onPressed: onToggleObscure,
                            icon: Icon(
                              obscureToken
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      if (resolvedError != null) ...<Widget>[
                        const SizedBox(height: 12),
                        Text(
                          resolvedError,
                          key: const ValueKey<String>('web-signin-error'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const ValueKey<String>('web-signin-submit'),
                        onPressed: checking ? null : onSubmit,
                        child: checking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l10n.webSignInAction),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
