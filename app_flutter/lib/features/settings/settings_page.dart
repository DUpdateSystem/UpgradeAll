import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../app/app_settings.dart';
import '../../app/services.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
import '../../getter_adapter.dart';
import '../../l10n/gen/app_localizations.dart';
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
import '../../data/data_host_client.dart';
import 'installation_settings_section.dart';
import 'logs_page.dart';

/// Inset rounded group card (Apple HIG / Material 3 grouped list).
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: narrowWindow(context) ? 4 : 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (var i = 0; i < children.length; i++) ...<Widget>[
              if (i > 0) const Divider(height: 1, indent: 56),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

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
      appBar: AppBar(title: Text(l10n.settingsBackgroundNotifications)),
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
      appBar: AppBar(title: Text(l10n.settingsInstallation)),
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
        await host.backgroundCheckConfig(),
      );
    } catch (_) {}
    try {
      installation = InstallPreferences.fromJson(
        await host.installPreferences(),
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
    final settings = AppSettingsScope.of(context);
    final services = AppServices.of(context);
    final shell = ShellScope.of(context);
    final locale = settings.localeOverride;
    final localeLabel = locale == null
        ? l10n.languageSystem
        : locale.languageCode == 'zh'
        ? '简体中文'
        : 'English';
    final installation = _installation;

    void push(Widget page) => _push(page);

    return Scaffold(
      key: AppKeys.settingsRoute,
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeSystemInsets(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: SingleChildScrollView(
              key: AppKeys.settingsShell,
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SectionHeader(l10n.settingsAppearance),
                  SettingsGroup(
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
                                icon: narrow
                                    ? null
                                    : const Icon(Icons.brightness_auto),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.light,
                                label: _themeSegmentLabel(l10n.themeLight),
                                icon: narrow
                                    ? null
                                    : const Icon(Icons.light_mode_outlined),
                              ),
                              ButtonSegment<ThemeMode>(
                                value: ThemeMode.dark,
                                label: _themeSegmentLabel(l10n.themeDark),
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
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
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
                                    onPressed: () =>
                                        Navigator.pop(context, value),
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
                    ],
                  ),
                  SectionHeader(l10n.settingsUpdates),
                  SettingsGroup(
                    children: <Widget>[
                      if (!kIsWeb) ...<Widget>[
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
                              hostBridge: services.hostBridge,
                            ),
                          ),
                        ),
                      ],
                      if (!kIsWeb) ...<Widget>[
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
                              hostBridge: services.hostBridge,
                            ),
                          ),
                        ),
                      ],
                      ListenableBuilder(
                        listenable: shell.devices,
                        builder: (context, _) => ListTile(
                          key: AppKeys.settingsDevicesRow,
                          leading: narrow
                              ? null
                              : const Icon(Icons.devices_outlined),
                          title: Text(l10n.devices),
                          subtitle: Text(
                            l10n.deviceCount(shell.devices.endpoints.length),
                          ),
                          trailing: narrow
                              ? null
                              : const Icon(Icons.chevron_right),
                          onTap: () => push(const DevicesManagementPage()),
                        ),
                      ),
                    ],
                  ),
                  SectionHeader(l10n.settingsConfiguration),
                  SettingsGroup(
                    children: <Widget>[
                      ListTile(
                        key: AppKeys.openConfiguration,
                        leading: narrow
                            ? null
                            : const Icon(Icons.tune_outlined),
                        title: Text(l10n.configurationTitle),
                        subtitle: Text(l10n.configurationBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(const ConfigOverviewPage()),
                      ),
                      ListTile(
                        leading: narrow
                            ? null
                            : const Icon(Icons.webhook_outlined),
                        title: Text(l10n.configHooksTitle),
                        subtitle: Text(l10n.configHooksBody),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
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
                  SettingsGroup(
                    children: <Widget>[
                      if (!kIsWeb) ...<Widget>[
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
                              host: const MethodChannelDataHostClient(),
                            ),
                          ),
                        ),
                      ],
                      if (!kIsWeb ||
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
                      if (!kIsWeb ||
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
                          onTap: () => push(
                            InstalledAutogenPage(getter: services.getter),
                          ),
                        ),
                      ],
                      ListTile(
                        key: AppKeys.openLogs,
                        leading: narrow
                            ? null
                            : const Icon(Icons.receipt_long_outlined),
                        title: Text(l10n.logs),
                        trailing: narrow
                            ? null
                            : const Icon(Icons.chevron_right),
                        onTap: () => push(const LogsPage()),
                      ),
                      if (services.getter is HttpTimeoutConfigurable)
                        _HttpTimeoutSettingTile(
                          configurable:
                              services.getter as HttpTimeoutConfigurable,
                        ),
                    ],
                  ),
                  SectionHeader(l10n.settingsAbout),
                  SettingsGroup(
                    children: <Widget>[
                      ListTile(
                        leading: narrow ? null : const Icon(Icons.info_outline),
                        title: Text(l10n.appTitle),
                        subtitle: Text('0.20.0-alpha.4 · ${l10n.aboutBody}'),
                      ),
                    ],
                  ),
                ],
              ),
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
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _applySnap(double raw) {
    final rounded = raw.round().clamp(1, 60);
    for (final snap in _snapPoints) {
      if ((rounded - snap).abs() <= 2) return snap;
    }
    return rounded;
  }

  void _commit(int value, {bool updateText = true}) {
    widget.configurable.setHttpTimeoutSeconds(value);
    setState(() {
      _seconds = value;
      _errorText = null;
      if (updateText) {
        _controller.text = value.toString();
      }
    });
  }

  void _onTextChanged(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() => _errorText = '>= 1');
      return;
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 1) {
      setState(() => _errorText = '>= 1');
      return;
    }
    _commit(parsed, updateText: false);
  }

  @override
  Widget build(BuildContext context) {
    final isZh = Localizations.localeOf(context).languageCode == 'zh';
    final title = isZh ? 'HTTP 请求超时' : 'HTTP request timeout';
    final subtitle = isZh
        ? '弱网下可调大超时（秒，整数 ≥ 1，常用 15 / 30 / 60s）'
        : 'Request timeout in seconds (integer >= 1; snaps at 15 / 30 / 60s)';

    return ListTile(
      key: const ValueKey<String>('settings-http-timeout-tile'),
      leading: const Icon(Icons.timer_outlined),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(subtitle),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Slider(
                  key: const ValueKey<String>('settings-http-timeout-slider'),
                  value: _seconds.clamp(1, 60).toDouble(),
                  min: 1,
                  max: 60,
                  divisions: 59,
                  label: '${_seconds.clamp(1, 60)}s',
                  onChanged: (value) => _commit(_applySnap(value)),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 84,
                child: TextField(
                  key: const ValueKey<String>('settings-http-timeout-input'),
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    suffixText: 's',
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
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
