import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/page_layout.dart';
import '../../shared/permission_required.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../sources/permission_grant_sheet.dart';

class FreshInstallSetupPage extends StatefulWidget {
  const FreshInstallSetupPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<FreshInstallSetupPage> createState() => _FreshInstallSetupPageState();
}

class _FreshInstallSetupPageState extends State<FreshInstallSetupPage> {
  late Future<FreshInstallSetupPreview> _preview;

  @override
  void initState() {
    super.initState();
    _preview = _startPreview();
  }

  Future<FreshInstallSetupPreview> _startPreview() {
    final future = widget.getter.previewFreshInstallSetup();
    // Observe failures right away: on reload the FutureBuilder only
    // subscribes on the next frame, and an early error would otherwise be
    // reported as an unhandled async exception. FutureBuilder still receives
    // the error through its own subscription.
    future.ignore();
    return future;
  }

  /// Re-runs the preview, e.g. after the user grants a missing built-in
  /// source permission or taps Retry on the error screen.
  void _reloadPreview() {
    if (!mounted) return;
    setState(() {
      _preview = _startPreview();
    });
  }

  Future<void>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppServices.of(context);
    if (_catalog == null) {
      final catalog = services.grants.ensureCatalog(widget.getter);
      // A failed catalog load is surfaced by the FutureBuilder below; keep it
      // from being reported as an unhandled async exception meanwhile.
      catalog.ignore();
      _catalog = catalog;
    }
  }

  final Set<String> _selected = <String>{};
  bool _applying = false;
  String? _applyError;

  Future<void> _apply(FreshInstallSetupPreview preview) async {
    setState(() {
      _applying = true;
      _applyError = null;
    });
    try {
      await widget.getter.applyFreshInstallSetup(
        preview,
        acceptedPackageIds: _selected.toList(growable: false),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        setState(() => _applyError = '$error');
      }
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: PageAppBar(title: Text(l10n.setupInstalledTitle)),
      body: SafeSystemInsets(
        child: FutureBuilder<FreshInstallSetupPreview>(
          future: _preview,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _previewError(l10n, '${snapshot.error}');
            }
            final preview = snapshot.data;
            if (preview == null) return const StateView.loading();
            final fdroid = preview.candidates
                .where((candidate) => candidate.category == 'fdroid')
                .toList(growable: false);
            final fallback = preview.candidates
                .where(
                  (candidate) => candidate.category == 'installed_fallback',
                )
                .toList(growable: false);
            return ReadableWidth(
              child: ListView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                children: <Widget>[
                  _BuiltinSetupGrant(
                    catalog: _catalog,
                    onGranted: _reloadPreview,
                  ),
                  if (_applyError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: NoticeCard(
                        tone: StatusTone.error,
                        icon: Icons.error_outline,
                        title: l10n.setupApplyFailed(
                          userFacingDetail(l10n, _applyError!),
                        ),
                      ),
                    ),
                  if (preview.diagnostics.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: GroupedCard(
                        children: <Widget>[
                          for (final diagnostic in preview.diagnostics)
                            ListTile(
                              leading: const Icon(Icons.info_outline),
                              title: Text(
                                appDiagnosticText(
                                  l10n,
                                  code: diagnostic.code,
                                  message: diagnostic.message,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (fdroid.isNotEmpty) ...<Widget>[
                    const SectionHeader('F-Droid'),
                    GroupedCard(
                      dividerIndent: 16,
                      children: <Widget>[...fdroid.map(_candidateTile)],
                    ),
                  ],
                  if (fallback.isNotEmpty) ...<Widget>[
                    SectionHeader(l10n.setupInstalledFallback),
                    GroupedCard(
                      dividerIndent: 16,
                      children: <Widget>[...fallback.map(_candidateTile)],
                    ),
                  ],
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                    child: FilledButton(
                      key: AppKeys.applyFreshInstallSetup,
                      onPressed: _applying || _selected.isEmpty
                          ? null
                          : () => _apply(preview),
                      child: Text(
                        _applying
                            ? l10n.setupApplying
                            : l10n.setupTrackSelected,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Error screen for a failed preview. Never a dead end: a missing
  /// permission shows the localized explanation plus the grant UI (and
  /// reloads once granted); any other failure offers Retry.
  Widget _previewError(AppLocalizations l10n, String rawError) {
    if (isPermissionRequiredText(rawError)) {
      final missingIds =
          permissionRequiredIdsFromText(rawError) ?? const <String>[];
      return ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.only(top: 8, bottom: 32),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: NoticeCard(
                tone: StatusTone.tertiary,
                icon: Icons.shield_outlined,
                title: l10n.setupPreviewUnavailable(
                  humanizePermissionRequiredText(rawError, l10n),
                ),
              ),
            ),
            _BuiltinSetupGrant(
              catalog: _catalog,
              onGranted: _reloadPreview,
              fallbackPermissionIds: missingIds,
            ),
          ],
        ),
      );
    }
    return StateView(
      icon: Icons.error_outline,
      title: l10n.setupPreviewUnavailable(userFacingDetail(l10n, rawError)),
      action: FilledButton.tonal(
        key: AppKeys.retryFreshInstallSetup,
        onPressed: _reloadPreview,
        child: Text(l10n.retry),
      ),
    );
  }

  Widget _candidateTile(FreshInstallSetupCandidate candidate) {
    return CheckboxListTile(
      key: AppKeys.setupCandidate(candidate.packageId),
      value: _selected.contains(candidate.packageId),
      title: Text(candidate.displayName),
      subtitle: Text(candidate.packageId),
      onChanged: (selected) {
        setState(() {
          if (selected ?? false) {
            _selected.add(candidate.packageId);
          } else {
            _selected.remove(candidate.packageId);
          }
        });
      },
    );
  }
}

/// First-run grant for built-in sources. Starts empty; nothing is pre-granted.
class _BuiltinSetupGrant extends StatelessWidget {
  const _BuiltinSetupGrant({
    required this.catalog,
    this.onGranted,
    this.fallbackPermissionIds = const <String>[],
  });

  final Future<void>? catalog;

  /// Called after the user confirmed and the grant succeeded.
  final VoidCallback? onGranted;

  /// Permission ids reported missing by getter. When the catalog lists no
  /// pending built-in source permission (e.g. it failed to load), these ids
  /// still get an explicit Authorize action.
  final List<String> fallbackPermissionIds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final grants = AppServices.of(context).grants;
    return FutureBuilder<void>(
      future: catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        return ListenableBuilder(
          listenable: grants,
          builder: (context, _) {
            final builtin = grants.builtinProfiles
                .where((profile) => profile.pending(grants).isNotEmpty)
                .toList(growable: false);
            final useFallback = builtin.isEmpty;
            if (useFallback && fallbackPermissionIds.isEmpty) {
              return const SizedBox.shrink();
            }
            final lines = useFallback
                ? pendingGrantsForPermissionIds(
                    fallbackPermissionIds,
                    sectionId: 'builtin',
                    sectionTitle: l10n.grantBuiltinSources,
                  )
                : grants.pendingForProfiles(builtin);
            return NoticeCard(
              tone: StatusTone.tertiary,
              icon: Icons.shield_outlined,
              title: l10n.grantBuiltinSources,
              body: <String>[
                l10n.builtinSourcesBody,
                if (useFallback)
                  '• ${fallbackPermissionIds.map((id) => permissionRequiredName(id, l10n)).join(', ')}'
                else
                  for (final profile in builtin)
                    '• ${profile.name}: ${profile.pending(grants).map((id) => permissionDisplayName(id, l10n)).join(', ')}',
              ].join('\n'),
              action: FilledButton(
                key: AppKeys.grantBuiltinSources,
                onPressed: () async {
                  final ok = await confirmPermissionGrants(context, lines);
                  if (!ok || !context.mounted) return;
                  try {
                    await grants.apply(lines);
                  } catch (error) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          userFacingDetail(
                            AppLocalizations.of(context),
                            '$error',
                          ),
                        ),
                      ),
                    );
                  }
                  // Reload even when applying reported an error (e.g. the
                  // follow-up permissions.list refresh failed): the preview
                  // itself tells whether the permission is granted now.
                  onGranted?.call();
                },
                child: Text(
                  useFallback ? l10n.authorizePermission : l10n.grantAll,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
