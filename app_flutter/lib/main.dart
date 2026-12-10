import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'legacy_migration_platform.dart';
import 'native_getter_adapter.dart';

export 'app/app.dart' show UpgradeAllApp;
export 'app/app_keys.dart' show AppKeys;

void main() {
  runApp(
    const UpgradeAllApp(
      getter: MethodChannelGetterAdapter(),
      legacyMigrationPlatform: MethodChannelLegacyMigrationPlatform(),
    ),
  );
}
