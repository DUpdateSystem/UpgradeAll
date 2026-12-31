import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_dependencies_rpc.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/widgets.dart';

/// Displays versioned package dependencies, reverse dependencies (`Required by`),
/// version conflicts, and an auto-installed badge with "Keep as manually installed"
/// action inside [PackageDetailView].
class PackageDependenciesSection extends StatefulWidget {
  const PackageDependenciesSection({
    super.key,
    required this.app,
    this.onWorldChanged,
  });

  final AppSummary app;
  final VoidCallback? onWorldChanged;

  @override
  State<PackageDependenciesSection> createState() =>
      _PackageDependenciesSectionState();
}

class _PackageDependenciesSectionState
    extends State<PackageDependenciesSection> {
  PackageDependenciesInfo? _info;
  bool _keeping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didUpdateWidget(covariant PackageDependenciesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.id != widget.app.id ||
        oldWidget.app.latestVersion != widget.app.latestVersion ||
        oldWidget.app.installedVersion != widget.app.installedVersion) {
      _load();
    }
  }

  GetterDependenciesRpcClient? _client() {
    final services = AppServices.maybeOf(context);
    if (services == null) return null;
    return dependenciesClientFor(services.getter);
  }

  Future<void> _load() async {
    final client = _client();
    if (client == null) return;
    final candidate =
        widget.app.latestVersion != null &&
            widget.app.latestVersion != widget.app.installedVersion
        ? widget.app.latestVersion
        : null;
    try {
      final info = await client.packageDependencies(
        widget.app.id,
        candidateVersion: candidate,
      );
      if (!mounted) return;
      setState(() => _info = info);
    } catch (_) {
      // Ignore if backend does not support package.dependencies yet.
    }
  }

  Future<void> _keepAsManual() async {
    final client = _client();
    if (client == null || _keeping) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _keeping = true);
    try {
      await client.keepInWorld(widget.app.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.keepDependencyDone(widget.app.name))),
      );
      await _load();
      widget.onWorldChanged?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeUserFacingError(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() => _keeping = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    if (info == null) return const SizedBox.shrink();

    final showAutoBadge = !info.isWorld && info.installedVersion != null;
    if (!showAutoBadge &&
        info.dependencies.isEmpty &&
        info.requiredBy.isEmpty &&
        info.conflicts.isEmpty) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      key: AppKeys.detailDependenciesSection,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showAutoBadge) ...<Widget>[
          const SizedBox(height: 12),
          GroupedCard(
            children: <Widget>[
              ListTile(
                key: AppKeys.detailAutoInstalledBanner,
                leading: Icon(
                  Icons.auto_awesome_outlined,
                  color: scheme.secondary,
                ),
                title: Text(l10n.autoInstalledDependencyBadge),
                trailing: FilledButton.tonal(
                  key: AppKeys.detailKeepAsManual,
                  onPressed: _keeping ? null : _keepAsManual,
                  child: Text(l10n.keepAsManualAction),
                ),
              ),
            ],
          ),
        ],
        if (info.conflicts.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NoticeCard(
              icon: Icons.warning_amber_rounded,
              title: l10n.dependencyConflictTitle,
              body: info.conflicts.map((c) => c.reason).join('\n'),
            ),
          ),
        ],
        if (info.dependencies.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.detailDependencies),
          GroupedCard(
            children: <Widget>[
              for (final edge in info.dependencies)
                ListTile(
                  leading: Icon(
                    edge.satisfied
                        ? Icons.check_circle_outline
                        : edge.status == DependencyStatus.missing
                        ? Icons.error_outline
                        : Icons.warning_amber_rounded,
                    color: edge.satisfied ? scheme.primary : scheme.error,
                  ),
                  title: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(edge.packageId ?? edge.atom),
                      if (edge.constraint != null)
                        _ConstraintPill(
                          label: edge.constraint!,
                          error: !edge.satisfied,
                        ),
                    ],
                  ),
                  subtitle: edge.satisfied
                      ? (edge.installedVersion == null
                            ? null
                            : Text(edge.installedVersion!))
                      : Text(
                          edge.reason ?? l10n.dependencyMissing,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                ),
            ],
          ),
        ],
        if (info.requiredBy.isNotEmpty) ...<Widget>[
          SectionHeader(l10n.detailRequiredBy),
          GroupedCard(
            children: <Widget>[
              for (final rev in info.requiredBy)
                ListTile(
                  leading: Icon(
                    rev.satisfied && rev.status != DependencyStatus.conflict
                        ? Icons.link
                        : Icons.warning_amber_rounded,
                    color:
                        rev.satisfied && rev.status != DependencyStatus.conflict
                        ? scheme.primary
                        : scheme.error,
                  ),
                  title: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Text(rev.packageId),
                      if (rev.constraint != null)
                        _ConstraintPill(
                          label: rev.constraint!,
                          error:
                              !rev.satisfied ||
                              rev.status == DependencyStatus.conflict,
                        ),
                    ],
                  ),
                  subtitle: rev.reason == null
                      ? null
                      : Text(
                          rev.reason!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ConstraintPill extends StatelessWidget {
  const _ConstraintPill({required this.label, required this.error});

  final String label;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: error ? scheme.errorContainer : null,
        border: Border.all(
          color: error ? scheme.error : scheme.outlineVariant,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: error ? scheme.onErrorContainer : scheme.onSurfaceVariant,
          fontFamily: 'monospace',
        ),
      ),
    );
  }
}
