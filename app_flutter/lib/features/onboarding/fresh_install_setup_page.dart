import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/source_permission_grants.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../sources/permission_grant_sheet.dart';
import '../../shared/window_size.dart';

class FreshInstallSetupPage extends StatefulWidget {
  const FreshInstallSetupPage({super.key, required this.getter});

  final GetterAdapter getter;

  @override
  State<FreshInstallSetupPage> createState() => _FreshInstallSetupPageState();
}

class _FreshInstallSetupPageState extends State<FreshInstallSetupPage> {
  late final Future<FreshInstallSetupPreview> _preview = widget.getter
      .previewFreshInstallSetup();
  Future<void>? _catalog;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final services = AppServices.of(context);
    _catalog ??= services.grants.ensureCatalog(widget.getter);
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
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).setupInstalledTitle),
      ),
      body: SafeSystemInsets(
        child: FutureBuilder<FreshInstallSetupPreview>(
          future: _preview,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).setupPreviewUnavailable('${snapshot.error}'),
                ),
              );
            }
            final preview = snapshot.data;
            if (preview == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final fdroid = preview.candidates
                .where((candidate) => candidate.category == 'fdroid')
                .toList(growable: false);
            final fallback = preview.candidates
                .where(
                  (candidate) => candidate.category == 'installed_fallback',
                )
                .toList(growable: false);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _BuiltinSetupGrant(catalog: _catalog),
                if (_applyError != null)
                  ListTile(
                    leading: const Icon(Icons.error_outline),
                    title: Text(
                      AppLocalizations.of(context).setupApplyFailed(
                        userFacingDetail(
                          AppLocalizations.of(context),
                          _applyError!,
                        ),
                      ),
                    ),
                  ),
                for (final diagnostic in preview.diagnostics)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(
                      appDiagnosticText(
                        AppLocalizations.of(context),
                        code: diagnostic.code,
                        message: diagnostic.message,
                      ),
                    ),
                  ),
                if (fdroid.isNotEmpty) ...<Widget>[
                  const Text(
                    'F-Droid',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...fdroid.map(_candidateTile),
                ],
                if (fallback.isNotEmpty) ...<Widget>[
                  Text(
                    AppLocalizations.of(context).setupInstalledFallback,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...fallback.map(_candidateTile),
                ],
                const SizedBox(height: 16),
                FilledButton(
                  key: AppKeys.applyFreshInstallSetup,
                  onPressed: _applying || _selected.isEmpty
                      ? null
                      : () => _apply(preview),
                  child: Text(
                    _applying
                        ? AppLocalizations.of(context).setupApplying
                        : AppLocalizations.of(context).setupTrackSelected,
                  ),
                ),
              ],
            );
          },
        ),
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
  const _BuiltinSetupGrant({required this.catalog});

  final Future<void>? catalog;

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
            if (builtin.isEmpty) return const SizedBox.shrink();
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.grantBuiltinSources,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.builtinSourcesBody),
                    const SizedBox(height: 8),
                    for (final profile in builtin)
                      Text(
                        '${profile.name}: ${profile.pending(grants).map((id) => permissionDisplayName(id, l10n)).join(', ')}',
                      ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: FilledButton(
                        key: AppKeys.grantBuiltinSources,
                        onPressed: () async {
                          final lines = grants.pendingForProfiles(builtin);
                          final ok = await confirmPermissionGrants(
                            context,
                            lines,
                          );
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
                        },
                        child: Text(l10n.grantAll),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
