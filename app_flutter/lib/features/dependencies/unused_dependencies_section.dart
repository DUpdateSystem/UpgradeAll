import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/services.dart';
import '../../data/getter_dependencies_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/user_facing_error.dart';
import '../../shared/widgets.dart';

/// Inline "Unused dependencies" (`闲置依赖`) section matching the exact layout
/// and action flow of `可用更新` (Available updates).
///
/// Renders nothing when there are no unused dependencies or when the current
/// adapter does not expose JSON-RPC.
class UnusedDependenciesSection extends StatefulWidget {
  const UnusedDependenciesSection({
    super.key,
    this.reloadToken = 0,
    this.onChanged,
  });

  /// Incrementing this value triggers a fresh `package.autoremove_plan` fetch.
  final int reloadToken;

  /// Called after an uninstall or keep action mutates getter state.
  final VoidCallback? onChanged;

  @override
  State<UnusedDependenciesSection> createState() =>
      _UnusedDependenciesSectionState();
}

class _UnusedDependenciesSectionState extends State<UnusedDependenciesSection> {
  List<UnusedDependencyEntry> _entries = const <UnusedDependencyEntry>[];
  bool _loaded = false;
  bool _busy = false;
  String? _busyPackageId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void didUpdateWidget(covariant UnusedDependenciesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) {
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
    try {
      final plan = await client.autoremovePlan();
      if (!mounted) return;
      setState(() {
        _entries = plan.unusedDependencies;
        _loaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loaded = true);
    }
  }

  Future<void> _uninstallOne(UnusedDependencyEntry entry) async {
    final client = _client();
    if (client == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _busyPackageId = entry.packageId;
    });
    try {
      final result = await client.autoremove(
        packageIds: <String>[entry.packageId],
      );
      if (!mounted) return;
      if (result.removed.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.uninstallDependencyDone(entry.name))),
        );
      } else if (result.skipped.isNotEmpty &&
          result.skipped.first.reason != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.skipped.first.reason!)),
        );
      }
      await _load();
      widget.onChanged?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeUserFacingError(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyPackageId = null;
        });
      }
    }
  }

  Future<void> _keepOne(UnusedDependencyEntry entry) async {
    final client = _client();
    if (client == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _busyPackageId = entry.packageId;
    });
    try {
      await client.keepInWorld(entry.packageId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.keepDependencyDone(entry.name))),
      );
      await _load();
      widget.onChanged?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeUserFacingError(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _busyPackageId = null;
        });
      }
    }
  }

  Future<void> _confirmAndUninstallAll() async {
    final client = _client();
    if (client == null || _busy || _entries.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final count = _entries.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: AppKeys.uninstallAllConfirmDialog,
        title: Text(l10n.uninstallAllConfirmTitle),
        content: Text(l10n.uninstallAllConfirmBody(count)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: AppKeys.confirmUninstallAll,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.uninstallAll),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      _busy = true;
      _busyPackageId = null;
    });
    try {
      final result = await client.autoremove();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.uninstallAllDone(result.removed.length))),
      );
      await _load();
      widget.onChanged?.call();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(describeUserFacingError(error, l10n))),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _entries.isEmpty) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      key: AppKeys.unusedDependenciesSection,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(
          l10n.unusedDependenciesCount(_entries.length),
          trailing: FilledButton.tonalIcon(
            key: AppKeys.unusedDependenciesUninstallAll,
            onPressed: _busy ? null : _confirmAndUninstallAll,
            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
            label: Text(l10n.uninstallAll),
          ),
        ),
        GroupedCard(
          children: <Widget>[
            for (final entry in _entries)
              ListTile(
                key: AppKeys.unusedDependencyRow(entry.packageId),
                leading: CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  foregroundColor: scheme.onSecondaryContainer,
                  child: const Icon(Icons.cleaning_services_outlined, size: 20),
                ),
                title: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      entry.name,
                      style: theme.textTheme.titleSmall,
                    ),
                    if (entry.installedVersion.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: scheme.outlineVariant),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          entry.installedVersion,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                  ],
                ),
                subtitle: Text(l10n.unusedDependencySubtitle),
                trailing: Wrap(
                  spacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    TextButton(
                      key: AppKeys.keepUnusedDependency(entry.packageId),
                      onPressed: _busy ? null : () => _keepOne(entry),
                      child: Text(l10n.keepDependencyAction),
                    ),
                    FilledButton.tonal(
                      key: AppKeys.uninstallUnusedDependency(entry.packageId),
                      onPressed: _busy ? null : () => _uninstallOne(entry),
                      child: _busy && _busyPackageId == entry.packageId
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.uninstallAction),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
