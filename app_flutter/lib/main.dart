import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'legacy_migration_platform.dart';
import 'native_getter_adapter.dart';
import 'web/web_cjk_font.dart';
import 'web/web_session_gate.dart';

export 'app/app.dart' show UpgradeAllApp;
export 'app/app_keys.dart' show AppKeys;

Future<void> main() async {
  if (kIsWeb) {
    WidgetsFlutterBinding.ensureInitialized();
    if (WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'zh') {
      await ensureWebCjkFontLoaded();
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
