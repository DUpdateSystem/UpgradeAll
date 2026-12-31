import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/services.dart';
import '../../data/data_host_client.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/pairing_permissions.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';
import '../autogen/installed_autogen_page.dart';
import '../config/config_overview_page.dart';
import '../config/config_widgets.dart';
import '../config/hooks_page.dart';
import '../onboarding/migration_page.dart';
import '../sources/sources_page.dart';
import 'background_settings_section.dart';
import 'data_backup_page.dart';
import 'installation_settings_section.dart';
import 'logs_page.dart';
import 'node_id_dialog.dart';
import 'peer_reconcile_dialog.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final narrow = narrowWindow(context);
    final settings = AppSettingsScope.of(context);
    final services = AppServices.of(context);
    final locale = settings.localeOverride;
    final localeLabel = locale == null
        ? l10n.languageSystem
        : locale.languageCode == 'zh'
        ? '简体中文'
        : 'English';

    void push(Widget page) => Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => page));

    return Scaffold(
      key: AppKeys.settingsRoute,
      appBar: AppBar(title: Text(l10n.settings)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            key: AppKeys.settingsShell,
            padding: const EdgeInsets.only(bottom: 32),
            children: <Widget>[
              SectionHeader(l10n.settingsAppearance),
              ListTile(
                key: AppKeys.themeModeTile,
                leading: narrow
                    ? null
                    : const Icon(Icons.brightness_6_outlined),
                title: Text(l10n.themeMode),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<ThemeMode>(
                    direction: narrow ? Axis.vertical : Axis.horizontal,
                    showSelectedIcon: false,
                    segments: <ButtonSegment<ThemeMode>>[
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text(l10n.themeSystem),
                        icon: narrow ? null : const Icon(Icons.brightness_auto),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text(l10n.themeLight),
                        icon: narrow
                            ? null
                            : const Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text(l10n.themeDark),
                        icon: narrow
                            ? null
                            : const Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: <ThemeMode>{settings.themeMode},
                    onSelectionChanged: (value) =>
                        settings.setThemeMode(value.first),
                  ),
                ),
              ),
              SwitchListTile(
                key: AppKeys.dynamicColorSwitch,
                secondary: narrow ? null : const Icon(Icons.palette_outlined),
                title: Text(l10n.dynamicColor),
                subtitle: Text(l10n.dynamicColorBody),
                value: settings.useDynamicColor,
                onChanged: settings.setUseDynamicColor,
              ),
              ListTile(
                key: AppKeys.languageTile,
                leading: const Icon(Icons.translate),
                title: Text(l10n.language),
                subtitle: Text(localeLabel),
                onTap: () async {
                  final choice = await showDialog<String>(
                    context: context,
                    builder: (context) => SimpleDialog(
                      insetPadding: const EdgeInsets.all(8),
                      title: usesNavigationMenu(context)
                          ? null
                          : Text(l10n.language),
                      children: <Widget>[
                        for (final (value, label) in <(String, String)>[
                          ('system', l10n.languageSystem),
                          ('en', 'English'),
                          ('zh', '简体中文'),
                        ])
                          SimpleDialogOption(
                            onPressed: () => Navigator.pop(context, value),
                            child: Text(label),
                          ),
                      ],
                    ),
                  );
                  if (choice == null) return;
                  settings.setLocaleOverride(
                    choice == 'system' ? null : Locale(choice),
                  );
                },
              ),
              BackgroundSettingsSection(hostBridge: services.hostBridge),
              const DevicesSection(),
              if (services.getter case final LocalGetterRpcClient local) ...[
                ListTile(
                  key: AppKeys.pairingDefaults,
                  leading: narrow
                      ? null
                      : const Icon(Icons.fact_check_outlined),
                  title: Text(l10n.pairingDefaults),
                  subtitle: Text(l10n.pairingDefaultsHint),
                  onTap: () => showDialog<List<String>>(
                    context: context,
                    builder: (_) => PairingPermissionsDialog(getter: local),
                  ),
                ),
                ListTile(
                  key: AppKeys.peerReconcile,
                  leading: narrow ? null : const Icon(Icons.timer_outlined),
                  title: Text(l10n.peerReconcileTitle),
                  subtitle: Text(l10n.peerReconcileHint),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => PeerReconcileDialog(getter: local),
                  ),
                ),
              ],
              InstallationSettingsSection(hostBridge: services.hostBridge),
              SectionHeader(l10n.settingsConfiguration),
              ListTile(
                key: AppKeys.openConfiguration,
                leading: narrow ? null : const Icon(Icons.tune_outlined),
                title: Text(l10n.configurationTitle),
                subtitle: Text(l10n.configurationBody),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(const ConfigOverviewPage()),
              ),
              ListTile(
                leading: narrow ? null : const Icon(Icons.webhook_outlined),
                title: Text(l10n.configHooksTitle),
                subtitle: Text(l10n.configHooksBody),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final client = configRpcClientFor(services.getter);
                  if (client == null) {
                    push(const ConfigOverviewPage());
                    return;
                  }
                  push(HooksPage(client: client));
                },
              ),
              SectionHeader(l10n.settingsData),
              if (services.getter case final LocalGetterRpcClient local)
                ListTile(
                  key: AppKeys.nodeIdTile,
                  leading: narrow ? null : const Icon(Icons.fingerprint),
                  title: Text(l10n.nodeIdTitle),
                  subtitle: Text(l10n.nodeIdEdit),
                  onTap: () async {
                    final saved = await showDialog<bool>(
                      context: context,
                      builder: (_) => NodeIdDialog(getter: local),
                    );
                    if (saved == true && context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l10n.nodeIdSaved)));
                    }
                  },
                ),
              ListTile(
                key: AppKeys.openBackup,
                leading: narrow
                    ? null
                    : const Icon(Icons.settings_backup_restore),
                title: const Text('Backup & restore'),
                subtitle: const Text(
                  'Export or restore getter configuration locally or via WebDAV',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => push(
                  DataBackupPage(
                    getter: services.getter,
                    host: const MethodChannelDataHostClient(),
                  ),
                ),
              ),
              ListTile(
                key: AppKeys.openMigration,
                leading: const Icon(Icons.move_down),
                title: Text(l10n.importLegacy),
                subtitle: Text(l10n.importLegacyBody),
                onTap: () => push(
                  MigrationPage(
                    getter: services.getter,
                    legacyMigrationPlatform: services.legacyMigrationPlatform,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.auto_fix_high),
                title: Text(l10n.sourcesGenerate),
                subtitle: Text(l10n.sourcesGenerateBody),
                onTap: () =>
                    push(InstalledAutogenPage(getter: services.getter)),
              ),
              ListTile(
                key: AppKeys.openLogs,
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(l10n.logs),
                onTap: () => push(const LogsPage()),
              ),
              SectionHeader(l10n.settingsAbout),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.appTitle),
                subtitle: Text('0.20.0-alpha.4 · ${l10n.aboutBody}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
