import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/host_bridge_client.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/ui_labels.dart';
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
    this.lastResultFailed = false,
    this.lastResultError,
    this.lastResultUpdates,
    this.lastResultChecked,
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
    var lastFailed = false;
    String? lastError;
    int? lastUpdates;
    int? lastChecked;
    if (last is Map) {
      final count = last['update_count'];
      final checked = last['checked'];
      final error = last['error'];
      if (error is String && error.isNotEmpty && checked == 0) {
        lastFailed = true;
        lastError = error;
      } else if (count is num && checked is num) {
        lastUpdates = count.toInt();
        lastChecked = checked.toInt();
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
      lastResultFailed: lastFailed,
      lastResultError: lastError,
      lastResultUpdates: lastUpdates,
      lastResultChecked: lastChecked,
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
  final bool lastResultFailed;
  final String? lastResultError;
  final int? lastResultUpdates;
  final int? lastResultChecked;

  /// Localized summary of the last background check, if there was one.
  String? lastResultSummary(AppLocalizations l10n) {
    if (lastResultFailed) {
      return l10n.backgroundLastCheckFailed(
        userFacingDetail(l10n, lastResultError ?? ''),
      );
    }
    final updates = lastResultUpdates;
    final checked = lastResultChecked;
    if (updates == null || checked == null) return null;
    return l10n.backgroundLastCheck(updates, checked);
  }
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
              ? AppLocalizations.of(context).backgroundRunScheduled
              : AppLocalizations.of(context).backgroundRunUnavailable,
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
    final l10n = AppLocalizations.of(context);
    if (settings == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 8),
          GroupedCard(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(l10n.backgroundLoading),
              ),
            ],
          ),
        ],
      );
    }
    if (!settings.available) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const SizedBox(height: 8),
          GroupedCard(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(l10n.backgroundChecks),
                subtitle: Text(l10n.backgroundAndroidOnly),
              ),
            ],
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
        const SizedBox(height: 8),
        GroupedCard(
          children: <Widget>[
            SwitchListTile(
              key: AppKeys.backgroundChecksSwitch,
              secondary: narrow ? null : const Icon(Icons.schedule),
              title: Text(l10n.backgroundChecks),
              subtitle: Text(
                settings.lastResultSummary(l10n) ?? l10n.backgroundChecksBody,
              ),
              value: settings.enabled,
              onChanged: (value) => _save(
                () =>
                    widget.hostBridge.setBackgroundCheckConfig(enabled: value),
              ),
            ),
            ListTile(
              key: AppKeys.backgroundIntervalTile,
              enabled: settings.enabled,
              leading: narrow ? null : const Icon(Icons.timelapse_outlined),
              title: Text(l10n.backgroundInterval),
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
                      child: Text(l10n.backgroundEveryHours(hours)),
                    ),
                ],
              ),
            ),
            SwitchListTile(
              key: AppKeys.backgroundWifiOnlySwitch,
              secondary: narrow ? null : const Icon(Icons.wifi_outlined),
              title: Text(l10n.backgroundWifiOnly),
              subtitle: Text(l10n.backgroundWifiOnlyBody),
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
              title: Text(l10n.backgroundChargingOnly),
              value: settings.chargingOnly,
              onChanged: settings.enabled
                  ? (value) => _save(
                      () => widget.hostBridge.setBackgroundCheckConfig(
                        chargingOnly: value,
                      ),
                    )
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 20),
        GroupedCard(
          children: <Widget>[
            SwitchListTile(
              key: AppKeys.notifyUpdatesSwitch,
              secondary: narrow
                  ? null
                  : const Icon(Icons.notifications_outlined),
              title: Text(l10n.backgroundNotify),
              subtitle: Text(l10n.backgroundNotifyBody),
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
                  Text(l10n.backgroundNotifications),
                  StatusBadge(
                    key: AppKeys.notificationPermissionBadge,
                    label: settings.notificationsGranted
                        ? l10n.backgroundNotificationsAllowed
                        : l10n.backgroundNotificationsBlocked,
                    tone: settings.notificationsGranted
                        ? StatusTone.primary
                        : StatusTone.neutral,
                  ),
                ],
              ),
              subtitle: Text(
                settings.notificationsGranted
                    ? l10n.backgroundNotificationsAllowedBody
                    : l10n.backgroundNotificationsBlockedBody,
              ),
              trailing: settings.notificationsGranted
                  ? null
                  : TextButton(
                      key: AppKeys.notificationPermissionGrant,
                      onPressed: _requestingPermission
                          ? null
                          : _requestNotifications,
                      child: Text(
                        _requestingPermission
                            ? l10n.backgroundWaiting
                            : l10n.backgroundAllow,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        GroupedCard(
          children: <Widget>[
            ListTile(
              key: AppKeys.backgroundRunNow,
              leading: narrow ? null : const Icon(Icons.play_circle_outline),
              title: Text(l10n.backgroundRunNow),
              subtitle: Text(l10n.backgroundRunNowBody),
              trailing: _runningNow
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onTap: _runningNow ? null : _runNow,
            ),
          ],
        ),
      ],
    );
  }
}
