import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../sources/permission_grant_sheet.dart';
import 'autogen_results.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/page_layout.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

class InstalledAutogenScanPage extends StatefulWidget {
  const InstalledAutogenScanPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<InstalledAutogenScanPage> createState() =>
      _InstalledAutogenScanPageState();
}

enum _AutogenApplyTarget { installed, installedFdroid }

class _InstalledAutogenScanPageState extends State<InstalledAutogenScanPage> {
  InstalledAutogenPreview? _preview;
  FdroidCatalogCacheRefreshResult? _fdroidRefresh;
  InstalledAutogenApplyResult? _applyResult;
  GetterError? _error;
  bool _running = false;
  _AutogenApplyTarget _applyTarget = _AutogenApplyTarget.installed;

  /// Permission ids missing for the last F-Droid catalog refresh, if it
  /// failed with `getter.permission_required`.
  List<String> _fdroidMissingPermissions = const <String>[];

  Future<void> _refreshDefaultFdroidCatalogCache() async {
    setState(() {
      _running = true;
      _preview = null;
      _fdroidRefresh = null;
      _applyResult = null;
      _error = null;
      _fdroidMissingPermissions = const <String>[];
    });
    try {
      final refresh = await widget.getter.refreshDefaultFdroidCatalogCache();
      if (!mounted) return;
      setState(() {
        _fdroidRefresh = refresh;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _fdroidMissingPermissions = fdroidRefreshMissingPermissions(
          error.error,
        );
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.fdroid_catalog_refresh_error',
          message: 'F-Droid catalog refresh bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Future<void> _grantFdroidRefreshPermissions() async {
    final ids = _fdroidMissingPermissions;
    if (ids.isEmpty) return;
    final lines = <PendingGrant>[
      for (final id in ids)
        PendingGrant(
          sectionId: 'fdroid',
          sectionTitle: 'F-Droid',
          permissionId: id,
        ),
    ];
    final ok = await confirmPermissionGrants(context, lines);
    if (!ok || !mounted) return;
    try {
      await AppServices.of(context).grants.apply(lines);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    await _refreshDefaultFdroidCatalogCache();
  }

  Future<void> _previewInstalledAutogen() {
    return _runPreview(
      () => widget.getter.previewInstalledAutogen(),
      applyTarget: _AutogenApplyTarget.installed,
    );
  }

  Future<void> _previewInstalledFdroidAutogen() {
    return _runPreview(
      () => widget.getter.previewInstalledFdroidAutogen(),
      applyTarget: _AutogenApplyTarget.installedFdroid,
    );
  }

  Future<void> _runPreview(
    Future<InstalledAutogenPreview> Function() previewer, {
    required _AutogenApplyTarget applyTarget,
  }) async {
    setState(() {
      _running = true;
      _preview = null;
      _applyTarget = applyTarget;
      _error = null;
      _applyResult = null;
    });
    try {
      final preview = await previewer();
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _applyTarget = applyTarget;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.installed_autogen_error',
          message: 'Installed autogen bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  Future<void> _confirmAndApplyInstalledAutogen() async {
    final preview = _preview;
    if (preview == null) return;
    if (!await confirmAutogenApply(context, preview) || !mounted) return;
    await _applyInstalledAutogen(preview);
  }

  Future<void> _applyInstalledAutogen(InstalledAutogenPreview preview) async {
    setState(() {
      _running = true;
      _error = null;
    });
    try {
      final acceptedPackageIds = preview.candidates
          .map((candidate) => candidate.packageId)
          .toList(growable: false);
      final result = switch (_applyTarget) {
        _AutogenApplyTarget.installed =>
          await widget.getter.applyInstalledAutogen(
            preview,
            acceptedPackageIds: acceptedPackageIds,
          ),
        _AutogenApplyTarget.installedFdroid =>
          await widget.getter.applyInstalledFdroidAutogen(
            preview,
            acceptedPackageIds: acceptedPackageIds,
          ),
      };
      if (!mounted) return;
      ShellScope.maybeRead(context)?.reloadSnapshot();
      setState(() {
        _preview = null;
        _applyResult = result;
        _running = false;
      });
    } on GetterBridgeException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.error;
        _running = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = GetterError(
          code: 'bridge.installed_autogen_error',
          message: 'Installed autogen bridge failed',
          detail: error.toString(),
        );
        _running = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    final applyResult = _applyResult;
    final refresh = _fdroidRefresh;
    final canUseBridge = widget.getter.supportsInstalledAutogen;
    final idle = !_running && canUseBridge;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.installedAutogenRoute,
      appBar: PageAppBar(
        title: Text(l10n.autogenInstalledSourceTitle),
        maxContentWidth: kFormContentWidth,
      ),
      body: SafeSystemInsets(
        child: ReadableWidth(
          maxWidth: kFormContentWidth,
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: <Widget>[
              GroupedCard(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          key: canUseBridge
                              ? AppKeys.installedAutogenReady
                              : AppKeys.installedAutogenBridgeUnavailable,
                          canUseBridge
                              ? l10n.autogenInstalledSourceBody
                              : l10n.autogenBridgeUnavailable,
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: <Widget>[
                            FilledButton.icon(
                              key: AppKeys.previewInstalledAutogen,
                              onPressed: idle ? _previewInstalledAutogen : null,
                              icon: const Icon(Icons.manage_search),
                              label: Text(l10n.autogenPreviewInstalled),
                            ),
                            OutlinedButton.icon(
                              key: AppKeys.previewInstalledFdroidAutogen,
                              onPressed: idle
                                  ? _previewInstalledFdroidAutogen
                                  : null,
                              icon: const Icon(Icons.apps_outage),
                              label: Text(l10n.autogenPreviewFdroid),
                            ),
                            TextButton.icon(
                              key: AppKeys.refreshDefaultFdroidCatalogCache,
                              onPressed: idle
                                  ? _refreshDefaultFdroidCatalogCache
                                  : null,
                              icon: const Icon(Icons.sync),
                              label: Text(l10n.autogenRefreshFdroid),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_running)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                  child: Semantics(
                    label: l10n.autogenWorking,
                    child: const LinearProgressIndicator(),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: _fdroidMissingPermissions.isNotEmpty
                      ? NoticeCard(
                          key: AppKeys.installedAutogenError,
                          tone: StatusTone.tertiary,
                          icon: Icons.shield_outlined,
                          title: l10n.permissionRequiredGeneric,
                          body: l10n.fdroidRefreshNeedsPermission,
                          action: FilledButton(
                            key: fdroidRefreshGrantKey,
                            onPressed: _running
                                ? null
                                : _grantFdroidRefreshPermissions,
                            child: Text(l10n.grantAll),
                          ),
                        )
                      : NoticeCard(
                          key: AppKeys.installedAutogenError,
                          tone: StatusTone.error,
                          icon: Icons.error_outline,
                          title: l10n.autogenFailed,
                          body: describeGetterError(_error!, l10n),
                        ),
                ),
              if (refresh != null) ...<Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Text(
                    key: AppKeys.fdroidCatalogRefreshStatus,
                    l10n.autogenFdroidStatus(
                      switch (refresh.source) {
                        'cache' => l10n.autogenSourceCache,
                        'refreshed' => l10n.autogenSourceRefreshed,
                        'stale' => l10n.autogenSourceStale,
                        final other => other,
                      },
                      refresh.appCount,
                      refresh.releaseCount,
                    ),
                  ),
                ),
                GroupedCard(
                  key: AppKeys.fdroidCatalogRefreshDiagnosticsList,
                  dividerIndent: 16,
                  children: <Widget>[
                    for (final (i, diagnostic) in refresh.diagnostics.indexed)
                      AutogenDiagnosticTile(
                        key: AppKeys.fdroidCatalogRefreshDiagnosticRow(i),
                        code: diagnostic.code,
                        message: diagnostic.message,
                      ),
                  ],
                ),
              ],
              if (preview != null)
                AutogenPreviewSection(
                  preview: preview,
                  getter: widget.getter,
                  onApply: _running ? null : _confirmAndApplyInstalledAutogen,
                ),
              if (applyResult != null)
                AutogenAppliedSection(result: applyResult),
            ],
          ),
        ),
      ),
    );
  }
}

/// Key of the grant action shown when the F-Droid catalog refresh needs
/// permissions.
const Key fdroidRefreshGrantKey = ValueKey<String>(
  'action.fdroid_refresh_grant_permissions',
);

/// Permission ids from a `getter.permission_required` refresh error.
///
/// The bridge reports code `getter.permission_required` and detail
/// `getter.permission_required:<id>,<id>`. Returns an empty list for any
/// other error.
List<String> fdroidRefreshMissingPermissions(GetterError error) {
  const prefix = 'getter.permission_required';
  if (error.code != prefix) return const <String>[];
  final text = '${error.detail ?? ''} ${error.message}';
  final start = text.indexOf('$prefix:');
  if (start < 0) return const <String>[];
  var rest = text.substring(start + prefix.length + 1).trim();
  final end = rest.indexOf(RegExp(r'''[\s"']'''));
  if (end >= 0) rest = rest.substring(0, end);
  return <String>[
    for (final id in rest.split(','))
      if (id.trim().isNotEmpty) id.trim(),
  ];
}
