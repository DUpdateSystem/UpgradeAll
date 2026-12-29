import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/source_permission_grants.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/window_size.dart';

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
    final narrow = narrowWindow(context);
    final padH = narrow ? 8.0 : 24.0;
    final bodyItems = <Widget>[
      Text(l10n.grantConfirmTitle, style: theme.textTheme.titleLarge),
      const SizedBox(height: 8),
      Text(
        l10n.grantConfirmBody,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 12),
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
            title: Text(permissionDisplayName(line.permissionId, l10n)),
          ),
      ],
    ];
    final actions = Wrap(
      alignment: WrapAlignment.spaceBetween,
      children: <Widget>[
        TextButton(
          key: AppKeys.cancelGrant,
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: AppKeys.confirmGrant,
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.grantAll),
        ),
      ],
    );
    if (narrow) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(padH, 0, padH, 16),
          child: Column(
            key: AppKeys.grantConfirmSheet,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ...bodyItems,
              const SizedBox(height: 8),
              actions,
            ],
          ),
        ),
      );
    }
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(padH, 0, padH, 16),
          child: Column(
            key: AppKeys.grantConfirmSheet,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: bodyItems,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}
