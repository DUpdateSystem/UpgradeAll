import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import 'ui_labels.dart';

/// A plain diagnostic with the original error available in a collapsed,
/// copyable section for troubleshooting.
class AppDiagnosticTile extends StatelessWidget {
  const AppDiagnosticTile({super.key, required this.diagnostic});

  final GetterDiagnostic diagnostic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final informational = isNotCheckedDiagnostic(diagnostic);
    final summary = appDiagnosticText(
      l10n,
      code: diagnostic.code,
      message: diagnostic.message,
    );
    final original = diagnostic.originalError;
    final hasDetails =
        !informational &&
        original.trim().isNotEmpty &&
        original.trim() != summary.trim();
    final details = <String>[diagnostic.code, original].join('\n');
    return ListTile(
      leading: informational
          ? Icon(Icons.info_outline, color: scheme.onSurfaceVariant)
          : Icon(Icons.warning_amber, color: scheme.error),
      title: Text(summary),
      subtitle: !hasDetails
          ? null
          : ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 8),
              shape: const Border(),
              collapsedShape: const Border(),
              dense: true,
              title: Text(l10n.diagnosticDetails),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SelectableText(details),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: details)),
                    icon: const Icon(Icons.copy, size: 18),
                    label: Text(l10n.diagnosticCopyDetails),
                  ),
                ),
              ],
            ),
    );
  }
}
