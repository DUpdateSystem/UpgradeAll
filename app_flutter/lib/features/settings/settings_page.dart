import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/services.dart';
import '../../data/credentials_rpc.dart';
import '../credentials/credentials_page.dart';
import '../../data/remote_hosts_rpc.dart';
import '../remote/remote_hosts_page.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
import '../../getter_adapter.dart';
import '../../l10n/app_locales.dart';
import '../../linux/appimage_self_platform.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../maintenance/maintenance_platform.dart';
import '../../telemetry/error_telemetry.dart';
import '../../shared/uninstall_dialog.dart';
import '../../shared/page_layout.dart';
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
import '../../data/desktop_data_host_client.dart';
import '../../data/getter_rpc.dart';
import 'network_tls_settings_page.dart';
import 'installation_settings_section.dart';
import 'logs_page.dart';
import 'node_id_dialog.dart';
import 'peer_reconcile_dialog.dart';
import '../../linux/getter_daemon_config.dart';
import '../../linux/getter_daemon_ui.dart';

String installerMethodName(InstallerMethod method, AppLocalizations l10n) =>
    switch (method) {
      InstallerMethod.system => l10n.installerSystemName,
      InstallerMethod.shizuku => l10n.installerShizukuName,
      InstallerMethod.root => l10n.installerRootName,
    };

/// Background checks & notifications secondary page.
class BackgroundSettingsPage extends StatelessWidget {
  const BackgroundSettingsPage({super.key, required this.hostBridge});

  final HostBridgeClient hostBridge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.backgroundSettingsRoute,
      appBar: PageAppBar(title: Text(l10n.settingsBackgroundNotifications)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: BackgroundSettingsSection(hostBridge: hostBridge),
          ),
        ),
      ),
    );
  }
}

/// Installation secondary page.
class InstallationSettingsPage extends StatelessWidget {
  const InstallationSettingsPage({super.key, required this.hostBridge});

  final HostBridgeClient hostBridge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.installationSettingsRoute,
      appBar: PageAppBar(title: Text(l10n.settingsInstallation)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: InstallationSettingsSection(hostBridge: hostBridge),
          ),
        ),
      ),
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  BackgroundCheckSettings? _background;
  InstallPreferences? _installation;
  final ErrorTelemetry _telemetry = ErrorTelemetry.instance;

  @override
  void initState() {
    super.initState();
    _telemetry.addListener(_onTelemetryChanged);
    unawaited(_telemetry.restore());
  }

  @override
  void dispose() {
    _telemetry.removeListener(_onTelemetryChanged);
    super.dispose();
  }

  void _onTelemetryChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _setTelemetryEnabled(bool enabled) async {
    final saved = await _telemetry.setEnabled(enabled);
    if (!saved && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).settingsTelemetrySaveFailed,
          ),
        ),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadSummaries();
  }

  Future<void> _loadSummaries() async {
    final host = AppServices.of(context).hostBridge;
    BackgroundCheckSettings? background;
    InstallPreferences? installation;
    try {
      background = BackgroundCheckSettings.fromJson(
        await host?.backgroundCheckConfig() ?? const <String, Object?>{},
      );
    } catch (_) {}
    try {
      installation = InstallPreferences.fromJson(
        await host?.installPreferences() ?? const <String, Object?>{},
      );
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _background = background;
      _installation = installation;
    });
  }

  Future<void> _push(Widget page) async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) await _loadSummaries();
  }

  String? _backgroundSummary(AppLocalizations l10n) {
    final background = _background;
    if (background == null) return null;
    if (!background.available) return l10n.backgroundSummaryAndroidOnly;
    return l10n.backgroundSummaryEvery(
      background.enabled ? l10n.backgroundSummaryOn : l10n.backgroundSummaryOff,
      background.intervalHours,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final narrow = narrowWindow(context);
    // Phones need the width for the full labels.
    final showThemeIcons = MediaQuery.sizeOf(context).width >= 480;
    final settings = AppSettingsScope.of(context);
    final services = AppServices.of(context);
    final locale = settings.localeOverride;
    final localeLabel = locale == null
        ? l10n.languageSystem
        : nativeLocaleLabel(locale);
    final installation = _installation;

    void push(Widget page) => _push(page);

    return Scaffold(
      key: AppKeys.settingsRoute,
      appBar: PageAppBar(title: Text(l10n.settings)),
      body: SafeSystemInsets(
        child: ReadableWidth(
          child: SingleChildScrollView(
            key: AppKeys.settingsShell,
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SectionHeader(l10n.settingsAppearance),
                GroupedCard(
                  children: <Widget>[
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
                              label: _themeSegmentLabel(l10n.themeSystem),
                              icon: showThemeIcons
                                  ? const Icon(Icons.brightness_auto)
                                  : null,
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: _themeSegmentLabel(l10n.themeLight),
                              icon: showThemeIcons
                                  ? const Icon(Icons.light_mode_outlined)
                                  : null,
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: _themeSegmentLabel(l10n.themeDark),
                              icon: showThemeIcons
                                  ? const Icon(Icons.dark_mode_outlined)
                                  : null,
                            ),
                          ],
                          selected: <ThemeMode>{settings.themeMode},
                          onSelectionChanged: (value) =>
                              settings.setThemeMode(value.first),
                        ),
                      ),
                    ),
                    if (!kIsWeb) ...<Widget>[
                      SwitchListTile(
                        key: AppKeys.dynamicColorSwitch,
                        secondary: narrow
                            ? null
                            : const Icon(Icons.palette_outlined),
                        title: Text(l10n.dynamicColor),
                        subtitle: Text(l10n.dynamicColorBody),
                        value: settings.useDynamicColor,
                        onChanged: settings.setUseDynamicColor,
                      ),
                    ],
                    ListTile(
                      key: AppKeys.languageTile,
                      leading: narrow ? null : const Icon(Icons.translate),
                      title: Text(l10n.language),
                      subtitle: Text(localeLabel),
                      trailing: narrow ? null : const Icon(Icons.chevron_right),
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
                                for (final option in kAppSupportedLocales)
                                  (option.code, option.nativeLabel),
                              ])
                                SimpleDialogOption(
                                  onPressed: () =>
                                      Navigator.pop(context, value),
                                  child: Text(label),
                                ),
                            ],
                          ),
                        );
                        if (choice == null) return;
                        settings.setLocaleOverride(
                          parseLocalePreference(choice),
                        );
                      },
                    ),
                  ],
                ),
                SectionHeader(l10n.settingsUpdates),
                GroupedCard(
                  children: <Widget>[
                    if (credentialsRpcClientFor(services.getter) != null)
                      ListTile(
                        key: const Key('settings_credentials_row'),
                        leading: narrow ? null : const Icon(Icons.key_outlined),
                        title: Text(
                          Localizations.localeOf(
                                    context,
                                  ).languageCode.toLowerCase() ==
                                  'zh'
                              ? '登录凭证'
                              : 'Credentials',
                        ),
                        subtitle: Text(
                          Localizations.localeOf(
                                    context,
                                  ).languageCode.toLowerCase() ==
                                  'zh'
                              ? '管理 PAT、账号密码、SSH 密钥与凭证优先级'
                              : 'Manage PATs, passwords, SSH keys & priority',
                        ),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          CredentialsPage(
                            client: credentialsRpcClientFor(services.getter)!,
                          ),
                        ),
                      ),
                    if (remoteHostsRpcClientFor(services.getter) != null)
                      ListTile(
                        key: const Key('settings_remote_hosts_row'),
                        leading: narrow ? null : const Icon(Icons.dns_outlined),
                        title: Text(l10n.remoteHostsTitle),
                        subtitle: Text(l10n.remoteHostsSubtitle),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          RemoteHostsPage(
                            client: remoteHostsRpcClientFor(services.getter)!,
                          ),
                        ),
                      ),
                    if (!kIsWeb && services.hostBridge != null) ...<Widget>[
                      ListTile(
                        key: AppKeys.settingsBackgroundRow,
                        leading: narrow ? null : const Icon(Icons.schedule),
                        title: Text(l10n.settingsBackgroundNotifications),
                        subtitle: _backgroundSummary(l10n) == null
                            ? null
                            : Text(_backgroundSummary(l10n)!),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          BackgroundSettingsPage(
                            hostBridge: services.hostBridge!,
                          ),
                        ),
                      ),
                    ],
                    if (!kIsWeb && services.hostBridge != null) ...<Widget>[
                      ListTile(
                        key: AppKeys.settingsInstallationRow,
                        leading: narrow
                            ? null
                            : const Icon(Icons.install_mobile_outlined),
                        title: Text(l10n.settingsInstallation),
                        subtitle: installation == null
                            ? null
                            : Text(
                                installerMethodName(
                                  installation.installerMethod,
                                  l10n,
                                ),
                              ),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          InstallationSettingsPage(
                            hostBridge: services.hostBridge!,
                          ),
                        ),
                      ),
                    ],
                    if (!kIsWeb &&
                        (services.hostBridge != null ||
                            services.getter is LocalGetterRpcClient))
                      DevicesManagementRow(
                        key: AppKeys.settingsDevicesRow,
                        onTap: () => push(const DevicesManagementPage()),
                      ),
                    if (services.getter case final LocalGetterRpcClient local
                        when !kIsWeb) ...[
                      ListTile(
                        key: AppKeys.pairingDefaults,
                        leading: narrow
                            ? null
                            : const Icon(Icons.fact_check_outlined),
                        title: Text(l10n.pairingDefaults),
                        subtitle: Text(l10n.pairingDefaultsHint),
                        onTap: () => showDialog<List<String>>(
                          context: context,
                          builder: (_) =>
                              PairingPermissionsDialog(getter: local),
                        ),
                      ),
                      ListTile(
                        key: AppKeys.peerReconcile,
                        leading: narrow
                            ? null
                            : const Icon(Icons.timer_outlined),
                        title: Text(l10n.peerReconcileTitle),
                        subtitle: Text(l10n.peerReconcileHint),
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => PeerReconcileDialog(getter: local),
                        ),
                      ),
                    ],
                    if (services.getter is HttpTimeoutConfigurable)
                      _HttpTimeoutSettingTile(
                        configurable:
                            services.getter as HttpTimeoutConfigurable,
                      ),
                  ],
                ),
                SectionHeader(l10n.settingsConfiguration),
                GroupedCard(
                  children: <Widget>[
                    if (services.getter is GetterRpcClient)
                      ListTile(
                        key: AppKeys.settingsNetworkTlsRow,
                        leading: narrow
                            ? null
                            : const Icon(Icons.security_outlined),
                        title: Text(l10n.settingsNetworkTls),
                        subtitle: Text(l10n.settingsNetworkTlsBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          NetworkTlsSettingsPage(
                            rpc: services.getter as GetterRpcClient,
                          ),
                        ),
                      ),
                    ListTile(
                      key: AppKeys.openConfiguration,
                      leading: narrow ? null : const Icon(Icons.tune_outlined),
                      title: Text(l10n.configurationTitle),
                      subtitle: Text(l10n.configurationBody),
                      trailing: narrow ? null : const Icon(Icons.chevron_right),
                      onTap: () => push(const ConfigOverviewPage()),
                    ),
                    ListTile(
                      leading: narrow
                          ? null
                          : const Icon(Icons.webhook_outlined),
                      title: Text(l10n.configHooksTitle),
                      subtitle: Text(l10n.configHooksBody),
                      trailing: narrow ? null : const Icon(Icons.chevron_right),
                      onTap: () {
                        final client = configRpcClientFor(services.getter);
                        if (client == null) {
                          push(const ConfigOverviewPage());
                          return;
                        }
                        push(HooksPage(client: client));
                      },
                    ),
                  ],
                ),
                SectionHeader(l10n.settingsData),
                GroupedCard(
                  children: <Widget>[
                    if (services.getter case final LocalGetterRpcClient local
                        when !kIsWeb)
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.nodeIdSaved)),
                            );
                          }
                        },
                      ),
                    if (!kIsWeb &&
                        (services.hostBridge != null ||
                            services.getter is LocalGetterRpcClient)) ...<Widget>[
                      ListTile(
                        key: AppKeys.openBackup,
                        leading: narrow
                            ? null
                            : const Icon(Icons.settings_backup_restore),
                        title: Text(l10n.backupTitle),
                        subtitle: Text(l10n.backupEntryBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          DataBackupPage(
                            getter: services.getter,
                            host: createPlatformDataHostClient(),
                          ),
                        ),
                      ),
                    ],
                    if ((!kIsWeb && services.hostBridge != null) ||
                        services.getter.supportsLegacyRoomImport) ...<Widget>[
                      ListTile(
                        key: AppKeys.openMigration,
                        leading: narrow ? null : const Icon(Icons.move_down),
                        title: Text(l10n.importLegacy),
                        subtitle: Text(l10n.importLegacyBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(
                          MigrationPage(
                            getter: services.getter,
                            legacyMigrationPlatform:
                                services.legacyMigrationPlatform,
                          ),
                        ),
                      ),
                    ],
                    if ((!kIsWeb && services.hostBridge != null) ||
                        services.getter.supportsInstalledAutogen) ...<Widget>[
                      ListTile(
                        leading: narrow
                            ? null
                            : const Icon(Icons.auto_fix_high),
                        title: Text(l10n.sourcesGenerate),
                        subtitle: Text(l10n.sourcesGenerateBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () =>
                            push(InstalledAutogenPage(getter: services.getter)),
                      ),
                    ],
                    ListTile(
                      key: AppKeys.openLogs,
                      leading: narrow
                          ? null
                          : const Icon(Icons.receipt_long_outlined),
                      title: Text(l10n.logs),
                      trailing: narrow ? null : const Icon(Icons.chevron_right),
                      onTap: () => push(const LogsPage()),
                    ),
                    if (_telemetry.available)
                      SwitchListTile(
                        key: const ValueKey<String>(
                          'settings-telemetry-switch',
                        ),
                        secondary: narrow
                            ? null
                            : const Icon(Icons.bug_report_outlined),
                        title: Text(l10n.settingsTelemetry),
                        subtitle: Text(l10n.settingsTelemetryBody),
                        value: _telemetry.enabled,
                        onChanged: _setTelemetryEnabled,
                      ),
                  ],
                ),
                if (supportsGetterDaemon) ...<Widget>[
                  SectionHeader(l10n.settingsGetterDaemon),
                  GroupedCard(
                    children: <Widget>[
                      GetterDaemonSettingsSection(narrow: narrow),
                    ],
                  ),
                ],
                SectionHeader(l10n.settingsAbout),
                GroupedCard(
                  children: <Widget>[
                    ClearCacheSettingsTile(
                      maintenance: defaultCacheMaintenance(services.getter),
                      narrow: narrow,
                    ),
                    if (usesLinuxUninstallTile)
                      AppImageUninstallTile(narrow: narrow)
                    else
                      UninstallSettingsTile(
                        backend: defaultPlatformUninstallBackend(
                          services.getter,
                        ),
                        narrow: narrow,
                      ),
                    ListTile(
                      leading: narrow ? null : const Icon(Icons.info_outline),
                      title: Text(l10n.appTitle),
                      subtitle: Text('0.20.0-alpha.4 · ${l10n.aboutBody}'),
                    ),
                  ],
                ),
                if (services.onSignOut case final signOut?) ...<Widget>[
                  const SizedBox(height: 20),
                  GroupedCard(
                    children: <Widget>[
                      ListTile(
                        key: AppKeys.settingsSignOut,
                        leading: narrow ? null : const Icon(Icons.logout),
                        title: Text(l10n.webSignOutAction),
                        onTap: () {
                          Navigator.of(context).popUntil((r) => r.isFirst);
                          signOut();
                        },
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Theme segment label that stays on one line.
///
/// On phones the three segments share a narrow row, and "Follow system"
/// used to wrap mid-word ("Follo / w / syste / m"). Scale the label down
/// instead of breaking it.
Widget _themeSegmentLabel(String text) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(text, maxLines: 1, softWrap: false),
);

/// Request timeout: a 1–60 s slider that snaps to 15, 30 and 60, and a whole
/// number field that also accepts longer timeouts.
class _HttpTimeoutSettingTile extends StatefulWidget {
  const _HttpTimeoutSettingTile({required this.configurable});

  final HttpTimeoutConfigurable configurable;

  @override
  State<_HttpTimeoutSettingTile> createState() =>
      _HttpTimeoutSettingTileState();
}

class _HttpTimeoutSettingTileState extends State<_HttpTimeoutSettingTile> {
  static const List<int> _snapPoints = <int>[15, 30, 60];
  late int _seconds = widget.configurable.httpTimeoutSeconds.clamp(1, 3600);
  late final TextEditingController _controller = TextEditingController(
    text: _seconds.toString(),
  );
  final FocusNode _focus = FocusNode();
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_restoreInvalidText);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// Leaving the field empty or at 0 keeps the timeout that is in effect.
  void _restoreInvalidText() {
    if (_focus.hasFocus || !_invalid) return;
    setState(() => _invalid = false);
    _controller.text = '$_seconds';
  }

  int _applySnap(double raw) {
    final rounded = raw.round().clamp(1, 60);
    for (final snap in _snapPoints) {
      if ((rounded - snap).abs() <= 2) return snap;
    }
    return rounded;
  }

  void _commit(int value) {
    widget.configurable.setHttpTimeoutSeconds(value);
    setState(() {
      _seconds = value;
      _invalid = false;
    });
  }

  void _onTextChanged(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null || parsed < 1) {
      setState(() => _invalid = true);
      return;
    }
    _commit(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sliderValue = _seconds.clamp(1, 60);
    return ListTile(
      key: const ValueKey<String>('settings-http-timeout-tile'),
      leading: narrowWindow(context) ? null : const Icon(Icons.timer_outlined),
      title: Text(l10n.httpTimeoutTitle),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.httpTimeoutBody),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Slider(
                  key: const ValueKey<String>('settings-http-timeout-slider'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  value: sliderValue.toDouble(),
                  min: 1,
                  max: 60,
                  divisions: 59,
                  label: l10n.httpTimeoutSeconds(sliderValue),
                  semanticFormatterCallback: (value) =>
                      l10n.httpTimeoutSeconds(value.round()),
                  onChanged: (value) {
                    final seconds = _applySnap(value);
                    _controller.text = '$seconds';
                    _commit(seconds);
                  },
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 88,
                child: TextField(
                  key: const ValueKey<String>('settings-http-timeout-input'),
                  controller: _controller,
                  focusNode: _focus,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.end,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    suffixText: l10n.httpTimeoutUnit,
                    errorText: _invalid ? l10n.httpTimeoutInvalid : null,
                    errorMaxLines: 2,
                  ),
                  onChanged: _onTextChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
