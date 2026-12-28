import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/host_bridge_client.dart';
import '../../data/task_install.dart';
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

  String? get _selectionWarning {
    switch (_preferences.installerMethod) {
      case InstallerMethod.system:
        return null;
      case InstallerMethod.shizuku:
        final shizuku = _shizuku;
        if (shizuku == null || shizuku['ready'] == true) return null;
        final message = shizuku['message'];
        if (message is String && message.isNotEmpty) {
          return 'Shizuku installer selected, but Shizuku is not ready: '
              '$message';
        }
        return 'Shizuku installer selected, but Shizuku is not ready.';
      case InstallerMethod.root:
        if (_root == null || _rootAvailable) return null;
        return 'Root installer selected, but root is not available. '
            'Installs will fail until root access is granted.';
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Keep alive while scrolled off a lazy list.
    final narrow = narrowWindow(context);
    final shizukuState = _shizuku?['state'];
    final shizukuReady = _shizuku?['ready'] == true;
    final canRequestShizuku =
        shizukuState == 'permission_required' ||
        shizukuState == 'permission_denied';
    final warning = _selectionWarning;
    return Column(
      key: AppKeys.installationSettings,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionHeader('Installation'),
        ListTile(
          key: AppKeys.installerMethodTile,
          leading: narrow ? null : const Icon(Icons.install_mobile_outlined),
          title: const Text('APK installer'),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: SegmentedButton<InstallerMethod>(
              direction: narrow ? Axis.vertical : Axis.horizontal,
              showSelectedIcon: false,
              segments: <ButtonSegment<InstallerMethod>>[
                for (final method in InstallerMethod.values)
                  ButtonSegment<InstallerMethod>(
                    value: method,
                    label: Text(method.label),
                  ),
              ],
              selected: <InstallerMethod>{_preferences.installerMethod},
              onSelectionChanged: (value) => _setMethod(value.first),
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
        ListTile(
          key: AppKeys.shizukuStatusTile,
          leading: narrow ? null : const Icon(Icons.security_outlined),
          title: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const Text('Shizuku'),
              StatusBadge(
                key: AppKeys.shizukuStatusBadge,
                label: shizukuState is String
                    ? shizukuState.replaceAll('_', ' ')
                    : 'unknown',
                tone: shizukuReady ? StatusTone.primary : StatusTone.neutral,
              ),
            ],
          ),
          subtitle: Text(
            _shizuku?['message'] is String
                ? _shizuku!['message']! as String
                : 'Shizuku status is unavailable on this platform.',
          ),
          trailing: canRequestShizuku
              ? TextButton(
                  key: AppKeys.shizukuRequestPermission,
                  onPressed: _requestingShizuku ? null : _requestShizuku,
                  child: Text(_requestingShizuku ? 'Waiting…' : 'Grant'),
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
              const Text('Root'),
              StatusBadge(
                key: AppKeys.rootStatusBadge,
                label: _root == null
                    ? 'unknown'
                    : _rootAvailable
                    ? 'available'
                    : 'unavailable',
                tone: _rootAvailable ? StatusTone.primary : StatusTone.neutral,
              ),
            ],
          ),
        ),
        SwitchListTile(
          key: AppKeys.autoDeleteStagedSwitch,
          secondary: narrow ? null : const Icon(Icons.auto_delete_outlined),
          title: const Text('Delete downloaded file after install'),
          subtitle: const Text(
            'Only files staged by getter inside the app download cache are '
            'removed, and only after a successful install.',
          ),
          value: _preferences.autoDeleteStagedArtifact,
          onChanged: _setAutoDelete,
        ),
      ],
    );
  }
}
