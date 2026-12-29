import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/host_bridge_client.dart';
import '../../shared/widgets.dart';
import '../../shared/window_size.dart';

/// Persisted background update check preferences (M3), owned by the Android host.
class BackgroundCheckSettings {
  const BackgroundCheckSettings({
    this.available = true,
    this.enabled = true,
    this.intervalHours = 18,
    this.wifiOnly = false,
    this.chargingOnly = false,
    this.requireBatteryNotLow = true,
    this.notifyUpdates = true,
    this.intervalOptions = const <int>[6, 12, 18, 24, 48],
    this.notificationsGranted = true,
    this.canRequestNotifications = false,
    this.lastResultSummary,
  });

  factory BackgroundCheckSettings.fromJson(Map<String, Object?> json) {
    if (json['error_code'] == 'unavailable' || json['enabled'] is! bool) {
      return const BackgroundCheckSettings(available: false);
    }
    final options = <int>[
      if (json['interval_options_hours'] case final List<Object?> list)
        for (final value in list)
          if (value is num) value.toInt(),
    ];
    final notifications = json['notifications'];
    final notificationMap = notifications is Map
        ? notifications.cast<Object?, Object?>()
        : const <Object?, Object?>{};
    final last = json['last_result'];
    String? lastSummary;
    if (last is Map) {
      final count = last['update_count'];
      final checked = last['checked'];
      final error = last['error'];
      if (error is String && error.isNotEmpty && checked == 0) {
        lastSummary = 'Last check failed: $error';
      } else if (count is num && checked is num) {
        lastSummary =
            'Last check: ${count.toInt()} update(s) in ${checked.toInt()} package(s)';
      }
    }
    final interval = json['interval_hours'];
    return BackgroundCheckSettings(
      enabled: json['enabled'] == true,
      intervalHours: interval is num ? interval.toInt() : 18,
      wifiOnly: json['wifi_only'] == true,
      chargingOnly: json['charging_only'] == true,
      requireBatteryNotLow: json['require_battery_not_low'] != false,
      notifyUpdates: json['notify_updates'] != false,
      intervalOptions: options.isEmpty
          ? const <int>[6, 12, 18, 24, 48]
          : options,
      notificationsGranted: notificationMap['granted'] != false,
      canRequestNotifications: notificationMap['can_request'] == true,
      lastResultSummary: lastSummary,
    );
  }

  final bool available;
  final bool enabled;
  final int intervalHours;
  final bool wifiOnly;
  final bool chargingOnly;
  final bool requireBatteryNotLow;
  final bool notifyUpdates;
  final List<int> intervalOptions;
  final bool notificationsGranted;
  final bool canRequestNotifications;
  final String? lastResultSummary;
}

/// Settings → Background & notifications (M3).
class BackgroundSettingsSection extends StatefulWidget {
  const BackgroundSettingsSection({super.key, required this.hostBridge});

  final HostBridgeClient hostBridge;

  @override
  State<BackgroundSettingsSection> createState() =>
      _BackgroundSettingsSectionState();
}

class _BackgroundSettingsSectionState extends State<BackgroundSettingsSection>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  BackgroundCheckSettings? _settings;
  bool _runningNow = false;
  bool _requestingPermission = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The user may toggle notifications in system settings.
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    final json = await widget.hostBridge.backgroundCheckConfig();
    if (!mounted) return;
    setState(() => _settings = BackgroundCheckSettings.fromJson(json));
  }

  Future<void> _save(Future<Map<String, Object?>> Function() save) async {
    final json = await save();
    if (!mounted) return;
    setState(() => _settings = BackgroundCheckSettings.fromJson(json));
  }

  Future<void> _runNow() async {
    setState(() => _runningNow = true);
    final result = await widget.hostBridge.runBackgroundCheckNow();
    if (!mounted) return;
    setState(() => _runningNow = false);
    final scheduled = result['scheduled'] == true;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          scheduled
              ? 'Background check scheduled. Results appear as a notification.'
              : 'Background checks are not available on this platform.',
        ),
      ),
    );
  }

  Future<void> _requestNotifications() async {
    setState(() => _requestingPermission = true);
    await widget.hostBridge.requestNotificationPermission();
    if (!mounted) return;
    setState(() => _requestingPermission = false);
    await _load();
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Keep alive while scrolled off a lazy list.
    final settings = _settings;
    if (settings == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader('Background & notifications'),
          ListTile(
            leading: Icon(Icons.schedule),
            title: Text('Loading background check settings…'),
          ),
        ],
      );
    }
    if (!settings.available) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SectionHeader('Background & notifications'),
          ListTile(
            leading: Icon(Icons.schedule),
            title: Text('Background checks'),
            subtitle: Text(
              'Periodic background checks and notifications are available on Android.',
            ),
          ),
        ],
      );
    }
    final narrow = narrowWindow(context);
    final options = <int>{
      ...settings.intervalOptions,
      settings.intervalHours,
    }.toList()..sort();
    return Column(
      key: AppKeys.backgroundSettings,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SectionHeader('Background & notifications'),
        SwitchListTile(
          key: AppKeys.backgroundChecksSwitch,
          secondary: narrow ? null : const Icon(Icons.schedule),
          title: const Text('Background checks'),
          subtitle: Text(
            settings.lastResultSummary ??
                'Periodically check tracked packages for updates.',
          ),
          value: settings.enabled,
          onChanged: (value) => _save(
            () => widget.hostBridge.setBackgroundCheckConfig(enabled: value),
          ),
        ),
        ListTile(
          key: AppKeys.backgroundIntervalTile,
          enabled: settings.enabled,
          leading: narrow ? null : const Icon(Icons.timelapse_outlined),
          title: const Text('Check interval'),
          subtitle: DropdownButton<int>(
            isExpanded: true,
            key: AppKeys.backgroundIntervalDropdown,
            value: settings.intervalHours,
            onChanged: settings.enabled
                ? (value) {
                    if (value == null) return;
                    _save(
                      () => widget.hostBridge.setBackgroundCheckConfig(
                        intervalHours: value,
                      ),
                    );
                  }
                : null,
            items: <DropdownMenuItem<int>>[
              for (final hours in options)
                DropdownMenuItem<int>(
                  value: hours,
                  child: Text('Every $hours h'),
                ),
            ],
          ),
        ),
        SwitchListTile(
          key: AppKeys.backgroundWifiOnlySwitch,
          secondary: narrow ? null : const Icon(Icons.wifi_outlined),
          title: const Text('Wi-Fi only'),
          subtitle: const Text(
            'Only run background checks on unmetered networks.',
          ),
          value: settings.wifiOnly,
          onChanged: settings.enabled
              ? (value) => _save(
                  () => widget.hostBridge.setBackgroundCheckConfig(
                    wifiOnly: value,
                  ),
                )
              : null,
        ),
        SwitchListTile(
          key: AppKeys.backgroundChargingOnlySwitch,
          secondary: narrow
              ? null
              : const Icon(Icons.battery_charging_full_outlined),
          title: const Text('Only while charging'),
          value: settings.chargingOnly,
          onChanged: settings.enabled
              ? (value) => _save(
                  () => widget.hostBridge.setBackgroundCheckConfig(
                    chargingOnly: value,
                  ),
                )
              : null,
        ),
        SwitchListTile(
          key: AppKeys.notifyUpdatesSwitch,
          secondary: narrow ? null : const Icon(Icons.notifications_outlined),
          title: const Text('Notify about updates'),
          subtitle: const Text(
            'Show a notification when a background check finds updates.',
          ),
          value: settings.notifyUpdates,
          onChanged: (value) => _save(
            () => widget.hostBridge.setBackgroundCheckConfig(
              notifyUpdates: value,
            ),
          ),
        ),
        ListTile(
          key: AppKeys.notificationPermissionTile,
          leading: narrow
              ? null
              : const Icon(Icons.notifications_active_outlined),
          title: Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              const Text('Notifications'),
              StatusBadge(
                key: AppKeys.notificationPermissionBadge,
                label: settings.notificationsGranted ? 'allowed' : 'blocked',
                tone: settings.notificationsGranted
                    ? StatusTone.primary
                    : StatusTone.neutral,
              ),
            ],
          ),
          subtitle: Text(
            settings.notificationsGranted
                ? 'UpgradeAll can show update and download notifications.'
                : 'Notifications are blocked. Background checks still run, but no notification is shown.',
          ),
          trailing: settings.notificationsGranted
              ? null
              : TextButton(
                  key: AppKeys.notificationPermissionGrant,
                  onPressed: _requestingPermission
                      ? null
                      : _requestNotifications,
                  child: Text(_requestingPermission ? 'Waiting…' : 'Allow'),
                ),
        ),
        ListTile(
          key: AppKeys.backgroundRunNow,
          leading: const Icon(Icons.play_circle_outline),
          title: const Text('Run check now'),
          subtitle: const Text('Schedule a one-time background update check.'),
          trailing: _runningNow
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
          onTap: _runningNow ? null : _runNow,
        ),
      ],
    );
  }
}
