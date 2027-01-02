import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'legacy_migration_platform.dart';
import 'linux/entry_stub.dart' if (dart.library.ffi) 'linux/entry.dart';
import 'native_getter_adapter.dart';
import 'telemetry/error_telemetry.dart';
import 'web/web_cjk_font.dart';
import 'web/web_session_gate.dart';

export 'app/app.dart' show UpgradeAllApp;
export 'app/app_keys.dart' show AppKeys;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final telemetryRestored = ErrorTelemetry.instance.restore();
  installTelemetryErrorHandlers();
  await telemetryRestored;
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS)) {
    WidgetsFlutterBinding.ensureInitialized();
    runApp(await desktopApp());
    return;
  }
  if (kIsWeb) {
    WidgetsFlutterBinding.ensureInitialized();
    if (WidgetsBinding.instance.platformDispatcher.locale.languageCode ==
        'zh') {
      await ensureWebCjkFontLoaded();
    } else {
      // Warm offline CJK fallback font in the background so CJK package names
      // in the catalog render cleanly even when the UI locale is English.
      ensureWebCjkFontLoaded();
    }
    runApp(const WebSessionGate());
    return;
  }
  runApp(
    const UpgradeAllApp(
      getter: MethodChannelGetterAdapter(),
      legacyMigrationPlatform: MethodChannelLegacyMigrationPlatform(),
    ),
  );
}
