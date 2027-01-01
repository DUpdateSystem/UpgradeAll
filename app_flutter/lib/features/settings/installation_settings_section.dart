import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

/// Settings → Installation: APK installer choice (legacy `install_apk_api`),
/// staged artifact cleanup (legacy `auto_delete_file`) and Shizuku / root
/// availability badges. Preferences are persisted by the Android host.
class InstallationSettingsSection extends StatefulWidget {
  const InstallationSettingsSection({super.key, required this.hostBridge});

  final HostBridgeClient hostBridge;

  @override
  State<InstallationSettingsSection> createState() =>
      _InstallationSettingsSectionState();
}

class _InstallationSettingsSectionState
    extends State<InstallationSettingsSection>
    with AutomaticKeepAliveClientMixin {
  InstallPreferences _preferences = const InstallPreferences();
  Map<String, Object?>? _shizuku;
  Map<String, Object?>? _root;
  bool _requestingShizuku = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final host = widget.hostBridge;
    final preferences = await host.installPreferences();
    final shizuku = await host.shizukuStatus();
    final root = await host.rootDetect();
    if (!mounted) return;
    setState(() {
      _preferences = InstallPreferences.fromJson(preferences);
      _shizuku = shizuku;
      _root = root;
    });
  }

  Future<void> _setMethod(InstallerMethod method) async {
    final saved = await widget.hostBridge.setInstallPreferences(
      installerMethod: method.wireName,
    );
    if (!mounted) return;
    setState(() => _preferences = InstallPreferences.fromJson(saved));
  }

  Future<void> _setAutoDelete(bool value) async {
    final saved = await widget.hostBridge.setInstallPreferences(
      autoDeleteStagedArtifact: value,
    );
    if (!mounted) return;
    setState(() => _preferences = InstallPreferences.fromJson(saved));
  }

  Future<void> _requestShizuku() async {
    setState(() => _requestingShizuku = true);
    final status = await widget.hostBridge.shizukuRequestPermission();
    if (!mounted) return;
    setState(() {
      _shizuku = status;
      _requestingShizuku = false;
    });
  }

  bool get _rootAvailable {
    final root = _root;
    if (root == null) return false;
    if (root['root'] == true || root['detected'] == true) return true;
    final managers = root['managers'];
    return managers is List && managers.isNotEmpty;
  }

  String? _selectionWarning(AppLocalizations l10n) {
    switch (_preferences.installerMethod) {
      case InstallerMethod.system:
        return null;
      case InstallerMethod.shizuku:
        final shizuku = _shizuku;
        if (shizuku == null || shizuku['ready'] == true) return null;
        final state = shizuku['state'];
        final detail = state is String ? _shizukuMessage(l10n, state) : null;
        if (detail != null) return l10n.installShizukuNotReadyDetail(detail);
        return l10n.installShizukuNotReady;
      case InstallerMethod.root:
        if (_root == null || _rootAvailable) return null;
        return l10n.installRootNotReady;
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Keep alive while scrolled off a lazy list.
    final l10n = AppLocalizations.of(context);
    final narrow = narrowWindow(context);
    final shizukuState = _shizuku?['state'];
    final shizukuReady = _shizuku?['ready'] == true;
    final canRequestShizuku =
        shizukuState == 'permission_required' ||
        shizukuState == 'permission_denied';
    final warning = _selectionWarning(l10n);
    return Column(
      key: AppKeys.installationSettings,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 8),
        GroupedCard(
          children: <Widget>[
            ListTile(
              key: AppKeys.installerMethodTile,
              leading: narrow
                  ? null
                  : const Icon(Icons.install_mobile_outlined),
              title: Text(l10n.installMethodTitle),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    SegmentedButton<InstallerMethod>(
                      direction: narrow ? Axis.vertical : Axis.horizontal,
                      showSelectedIcon: false,
                      segments: <ButtonSegment<InstallerMethod>>[
                        for (final method in InstallerMethod.values)
                          ButtonSegment<InstallerMethod>(
                            value: method,
                            label: Text(_methodLabel(l10n, method)),
                          ),
                      ],
                      selected: <InstallerMethod>{_preferences.installerMethod},
                      onSelectionChanged: (value) => _setMethod(value.first),
                    ),
                    const SizedBox(height: 8),
                    Text(_methodBody(l10n, _preferences.installerMethod)),
                  ],
                ),
              ),
            ),
            if (warning != null)
              ListTile(
                key: AppKeys.installerWarning,
                leading: Icon(
                  Icons.warning_amber_outlined,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(warning),
              ),
            SwitchListTile(
              key: AppKeys.autoDeleteStagedSwitch,
              secondary: narrow ? null : const Icon(Icons.auto_delete_outlined),
              title: Text(l10n.installAutoDelete),
              subtitle: Text(l10n.installAutoDeleteBody),
              value: _preferences.autoDeleteStagedArtifact,
              onChanged: _setAutoDelete,
            ),
          ],
        ),
        SectionHeader(l10n.installAvailability),
        GroupedCard(
          children: <Widget>[
            ListTile(
              key: AppKeys.shizukuStatusTile,
              leading: narrow ? null : const Icon(Icons.security_outlined),
              title: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(l10n.installShizukuTitle),
                  StatusBadge(
                    key: AppKeys.shizukuStatusBadge,
                    label: shizukuState is String
                        ? _shizukuStateLabel(l10n, shizukuState)
                        : l10n.statusUnknown,
                    tone: shizukuReady
                        ? StatusTone.primary
                        : StatusTone.neutral,
                  ),
                ],
              ),
              subtitle: Text(
                shizukuState is String
                    ? (_shizukuMessage(l10n, shizukuState) ??
                          l10n.installShizukuUnavailable)
                    : l10n.installShizukuUnavailable,
              ),
              trailing: canRequestShizuku
                  ? TextButton(
                      key: AppKeys.shizukuRequestPermission,
                      onPressed: _requestingShizuku ? null : _requestShizuku,
                      child: Text(
                        _requestingShizuku
                            ? l10n.backgroundWaiting
                            : l10n.installGrant,
                      ),
                    )
                  : null,
            ),
            ListTile(
              key: AppKeys.rootStatusTile,
              leading: narrow
                  ? null
                  : const Icon(Icons.admin_panel_settings_outlined),
              title: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(l10n.installRootTitle),
                  StatusBadge(
                    key: AppKeys.rootStatusBadge,
                    label: _root == null
                        ? l10n.statusUnknown
                        : _rootAvailable
                        ? l10n.statusAvailableLabel
                        : l10n.statusUnavailableLabel,
                    tone: _rootAvailable
                        ? StatusTone.primary
                        : StatusTone.neutral,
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

String _methodLabel(AppLocalizations l10n, InstallerMethod method) =>
    switch (method) {
      InstallerMethod.system => l10n.installMethodSystem,
      InstallerMethod.shizuku => l10n.installMethodShizuku,
      InstallerMethod.root => l10n.installMethodRoot,
    };

String _methodBody(AppLocalizations l10n, InstallerMethod method) =>
    switch (method) {
      InstallerMethod.system => l10n.installMethodSystemBody,
      InstallerMethod.shizuku => l10n.installMethodShizukuBody,
      InstallerMethod.root => l10n.installMethodRootBody,
    };

String _shizukuStateLabel(AppLocalizations l10n, String state) =>
    switch (state) {
      'ready' => l10n.statusReady,
      'permission_required' => l10n.statusPermissionRequired,
      'permission_denied' => l10n.statusPermissionDenied,
      'not_running' => l10n.statusNotRunning,
      'not_installed' => l10n.statusNotInstalled,
      _ => l10n.statusUnknown,
    };

/// Localized explanation of a Shizuku state. The host's English `message`
/// is only used for states this app does not know about.
String? _shizukuMessage(AppLocalizations l10n, String state) => switch (state) {
  'ready' => l10n.shizukuReady,
  'permission_required' => l10n.shizukuPermissionRequired,
  'permission_denied' => l10n.shizukuPermissionDenied,
  'not_running' => l10n.shizukuNotRunning,
  'not_installed' => l10n.shizukuNotInstalled,
  _ => null,
};
