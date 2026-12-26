import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/source_permission_grants.dart';
import '../../l10n/gen/app_localizations.dart';

/// One confirmation for every grant path (per source, bulk, authorize-and-update,
/// first-run). Lists exactly the permissions that will be granted, per source.
Future<bool> confirmPermissionGrants(
  BuildContext context,
  List<PendingGrant> lines,
) async {
  if (lines.isEmpty) return false;
  final granted = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => PermissionGrantSheet(lines: lines),
  );
  return granted ?? false;
}

class PermissionGrantSheet extends StatelessWidget {
  const PermissionGrantSheet({super.key, required this.lines});

  final List<PendingGrant> lines;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sections = <String, List<PendingGrant>>{};
    final order = <String>[];
    for (final line in lines) {
      final key = '${line.sectionId}|${line.sectionTitle}';
      if (!sections.containsKey(key)) {
        sections[key] = <PendingGrant>[];
        order.add(key);
      }
      sections[key]!.add(line);
    }
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          key: AppKeys.grantConfirmSheet,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.grantConfirmTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              l10n.grantConfirmBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.45,
              ),
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  for (final key in order) ...<Widget>[
                    Text(
                      sections[key]!.first.sectionTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    for (final line in sections[key]!)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: const Icon(Icons.shield_outlined),
                        title: Text(
                          permissionDisplayName(line.permissionId, l10n),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                TextButton(
                  key: AppKeys.cancelGrant,
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.cancel),
                ),
                const Spacer(),
                FilledButton(
                  key: AppKeys.confirmGrant,
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.grantAll),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
