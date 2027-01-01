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
    return NoticeCard(
      key: AppKeys.configConflictBanner,
      tone: StatusTone.error,
      icon: Icons.sync_problem_outlined,
      title: l10n.configConflictBanner,
      action: FilledButton(
        key: AppKeys.configReloadButton,
        onPressed: onReload,
        child: Text(l10n.configReload),
      ),
    );
  }
}

/// Failed change on a configuration page, in plain language.
class ConfigErrorNotice extends StatelessWidget {
  const ConfigErrorNotice({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NoticeCard(
      tone: StatusTone.error,
      icon: Icons.error_outline,
      title: userFacingDetail(l10n, configMessageLabel(l10n, error)),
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
    return NoticeCard(
      key: AppKeys.configAdvancedCard,
      icon: Icons.code_outlined,
      title: l10n.configAdvancedCardTitle,
      body: <String>[
        l10n.configAdvancedCardBody(configFileTitle(l10n, path: path)),
        for (final r in reasons.take(3))
          '• ${l10n.diagPosition(r.line, r.column)} · '
              '${configMessageLabel(l10n, r.messageI18n)}',
      ].join('\n'),
      onTap: onOpenEditor,
      action: FilledButton.tonalIcon(
        onPressed: onOpenEditor,
        icon: const Icon(Icons.edit_outlined),
        label: Text(l10n.configOpenRawFile),
      ),
    );
  }
}
