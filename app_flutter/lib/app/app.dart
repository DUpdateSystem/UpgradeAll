import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_host_client.dart';
import '../data/host_bridge_client.dart';
import '../data/source_permission_grants.dart';
import '../features/onboarding/migration_page.dart';
import '../getter_adapter.dart';
import '../l10n/app_locales.dart';
import '../l10n/gen/app_localizations.dart';
import '../legacy_migration_platform.dart';
import '../shared/device_segments.dart';
import '../shared/horizontal_chip_bar.dart';
import '../shared/launch_logo.dart';
import '../shared/window_chrome.dart';
import '../shared/window_size.dart';
import 'app_settings.dart';
import 'app_shell.dart';
import 'navigation_history.dart';
import 'dynamic_color_scope.dart';
import 'runtime_tasks_store.dart';
import 'services.dart';
import 'theme.dart';

class UpgradeAllApp extends StatefulWidget {
  const UpgradeAllApp({
    super.key,
    this.getter = const FakeGetterAdapter(),
    this.legacyMigrationPlatform = const NoopLegacyMigrationPlatform(),
    this.settings,
    this.devices,
    this.grants,
    this.hostBridge = const MethodChannelHostBridgeClient(),
    this.initialDestination = ShellDestination.library,
    this.navigatorKey,
    this.initialFocusPackageId,
    this.onSignOut,
  });

  final GetterAdapter getter;
  final LegacyMigrationPlatform legacyMigrationPlatform;

  /// Optional externally owned settings (tests, demo entrypoint).
  final AppSettings? settings;

  /// Optional device registry (remote getter endpoints).
  final DeviceRegistry? devices;

  /// Optional grant store (tests). Defaults to an empty store: nothing is
  /// pre-granted, including built-in sources.
  final SourcePermissionGrantStore? grants;

  /// Android host bridge used by install actions.
  final HostBridgeClient? hostBridge;

  final ShellDestination initialDestination;
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Package to pre-select in the Library list–detail pane.
  final String? initialFocusPackageId;

  /// Optional sign-out callback used by the browser-hosted Web UI.
  final VoidCallback? onSignOut;

  @override
  State<UpgradeAllApp> createState() => _UpgradeAllAppState();
}

class _UpgradeAllAppState extends State<UpgradeAllApp>
    with WidgetsBindingObserver {
  late bool _starting =
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      widget.legacyMigrationPlatform is MethodChannelLegacyMigrationPlatform &&
      widget.settings == null;
  late final AppSettings _settings = widget.settings ?? AppSettings();
  late final ShellController _shell = ShellController(
    widget.getter,
    initial: widget.initialDestination,
    focusPackageId: widget.initialFocusPackageId,
    devices: widget.devices,
  );
  late final RuntimeTasksStore _tasks = RuntimeTasksStore(
    widget.getter,
    hostBridge: widget.hostBridge,
  )..start();
  final LaunchLogoController _launch = LaunchLogoController();
  final NavigationHistoryController _navHistory = NavigationHistoryController();
  late final SourcePermissionGrantStore _grants =
      widget.grants ?? SourcePermissionGrantStore();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreRemoteDevices();
    _applyLaunchDestination();
  }

  Future<void> _finishStartup() async {
    await _settings.restore();
    if (mounted) setState(() => _starting = false);
  }

  /// Restores persisted remote getter endpoints (Android host preferences).
  Future<void> _restoreRemoteDevices() async {
    if (kIsWeb || widget.devices != null || widget.hostBridge == null) return;
    final registry = _shell.devices;
    registry.persistence ??= HostDevicePersistence(
      const MethodChannelDataHostClient(),
    );
    try {
      await registry.loadPersisted();
    } catch (_) {
      // Persistence is optional; keep the in-memory list.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _applyLaunchDestination();
  }

  /// Switches to the tab requested by a notification tap (M3).
  Future<void> _applyLaunchDestination() async {
    if (kIsWeb) return;
    String? destination;
    try {
      destination = await widget.hostBridge?.consumeLaunchDestination();
    } catch (_) {
      return;
    }
    if (!mounted || destination == null) return;
    switch (destination) {
      case 'updates':
        _shell.select(ShellDestination.updates);
      case 'tasks':
        _shell.select(ShellDestination.tasks);
    }
  }

  @override
  void didUpdateWidget(UpgradeAllApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    _tasks.updateGetter(widget.getter);
    if (oldWidget.hostBridge != widget.hostBridge) {
      _tasks.hostBridge = widget.hostBridge;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (widget.settings == null) _settings.dispose();
    if (widget.grants == null) _grants.dispose();
    _shell.dispose();
    _tasks.dispose();
    _launch.dispose();
    _navHistory.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppServices(
      getter: widget.getter,
      legacyMigrationPlatform: widget.legacyMigrationPlatform,
      tasks: _tasks,
      grants: _grants,
      hostBridge: widget.hostBridge,
      onSignOut: widget.onSignOut,
      child: AppSettingsScope(
        settings: _settings,
        child: NavigationHistoryScope(
          controller: _navHistory,
          child: ShellScope(
            controller: _shell,
            child: DynamicColorScope(
              builder: (context, dynamicLight, dynamicDark) {
                return ListenableBuilder(
                  listenable: _settings,
                  builder: (context, _) {
                    final useDynamic = _settings.useDynamicColor;
                    return MaterialApp(
                      navigatorKey: widget.navigatorKey,
                      navigatorObservers: <NavigatorObserver>[
                        _navHistory.observer,
                      ],
                      // The launch overlay lives above the navigator so the
                      // spinning logo can fly into the Updates refresh button.
                      builder: (context, child) =>
                          AnnotatedRegion<SystemUiOverlayStyle>(
                            value: systemOverlayStyleFor(
                              _effectiveBrightness(context),
                            ),
                            child: WindowChromeSync(
                              child: AdaptiveWindow(
                                child: _WideSnackBars(
                                  child: AppNavigationShortcuts(
                                    controller: _navHistory,
                                    child: LaunchLogoHost(
                                      controller: _launch,
                                      startupPending: _starting,
                                      child: child!,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      onGenerateTitle: (context) =>
                          AppLocalizations.of(context).appTitle,
                      debugShowCheckedModeBanner: false,
                      scrollBehavior: const AppScrollBehavior(),
                      theme: buildUpgradeAllTheme(
                        brightness: Brightness.light,
                        dynamicScheme: useDynamic ? dynamicLight : null,
                      ),
                      darkTheme: buildUpgradeAllTheme(
                        brightness: Brightness.dark,
                        dynamicScheme: useDynamic ? dynamicDark : null,
                      ),
                      themeMode: _settings.themeMode,
                      locale: _settings.localeOverride,
                      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
                        AppLocalizations.delegate,
                        ...GlobalMaterialLocalizations.delegates,
                      ],
                      supportedLocales: AppLocalizations.supportedLocales,
                      localeListResolutionCallback: resolveAppLocale,
                      home: _starting
                          ? MigrationPage(
                              getter: widget.getter,
                              legacyMigrationPlatform:
                                  widget.legacyMigrationPlatform,
                              onStartupComplete: _finishStartup,
                            )
                          : AppShell(onSignOut: widget.onSignOut),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Brightness of the theme [MaterialApp] actually shows for [context].
///
/// Resolved from the theme mode and the platform brightness instead of
/// `Theme.of`, so the system bar icons always match the visible theme.
Brightness _effectiveBrightness(BuildContext context) {
  final mode = AppSettingsScope.of(context).themeMode;
  return switch (mode) {
    ThemeMode.dark => Brightness.dark,
    ThemeMode.light => Brightness.light,
    ThemeMode.system => MediaQuery.platformBrightnessOf(context),
  };
}

/// Stores remote device records (never tokens) in Android host preferences.
class HostDevicePersistence implements DevicePersistence {
  const HostDevicePersistence(this.host);

  final DataHostClient host;

  @override
  Future<List<RemoteDeviceRecord>?> load() => host.remoteDevices();

  @override
  Future<void> save(List<RemoteDeviceRecord> devices) async {
    await host.saveRemoteDevices(devices);
  }
}

/// Keeps messages at a readable width instead of spanning a wide window.
class _WideSnackBars extends StatelessWidget {
  const _WideSnackBars({required this.child});

  static const double _width = 480;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          width: wide ? _width : null,
        ),
      ),
      child: child,
    );
  }
}
