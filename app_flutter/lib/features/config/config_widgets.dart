import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_config_rpc.dart';
import '../../data/getter_rpc.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
import '../../shared/widgets.dart';

/// Resolves a [GetterConfigRpcClient] when [getter] implements [GetterRpcClient].
GetterConfigRpcClient? configRpcClientFor(GetterAdapter getter) {
  if (getter is GetterRpcClient) {
    return GetterConfigRpcClient(getter as GetterRpcClient);
  }
  return null;
}

class ConfigRpcUnavailableView extends StatelessWidget {
  const ConfigRpcUnavailableView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StateView(
      icon: Icons.tune_outlined,
      title: l10n.configRpcUnavailableTitle,
      body: l10n.configRpcUnavailableBody,
    );
  }
}

class ConfigModeBadge extends StatelessWidget {
  const ConfigModeBadge({super.key, required this.mode});

  final ConfigMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return mode == ConfigMode.simple
        ? StatusBadge(label: l10n.configModeSimple, tone: StatusTone.primary)
        : StatusBadge(
            label: l10n.configModeAdvanced,
            tone: StatusTone.tertiary,
          );
  }
}

class ConfigConflictBanner extends StatelessWidget {
  const ConfigConflictBanner({super.key, required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: AppKeys.configConflictBanner,
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            Icon(Icons.sync_problem_outlined, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.configConflictBanner,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonal(
              key: AppKeys.configReloadButton,
              onPressed: onReload,
              child: Text(l10n.configReload),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown in place of simple controls whenever a file is classified as advanced.
class ConfigAdvancedModeCard extends StatelessWidget {
  const ConfigAdvancedModeCard({
    super.key,
    required this.path,
    this.reasons = const <ClassificationReason>[],
    required this.onOpenEditor,
  });

  final String path;
  final List<ClassificationReason> reasons;
  final VoidCallback onOpenEditor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: AppKeys.configAdvancedCard,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerHigh,
      child: InkWell(
        onTap: onOpenEditor,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.code_outlined, color: scheme.tertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.configAdvancedCardTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  ConfigModeBadge(mode: ConfigMode.advanced),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                l10n.configAdvancedCardBody(path),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              if (reasons.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                for (final r in reasons.take(3))
                  Text(
                    '• ${l10n.diagPosition(r.line, r.column)} · ${configMessageLabel(l10n, r.messageI18n)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: 'monospace',
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: onOpenEditor,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.configOpenRawFile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
