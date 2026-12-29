import '../app/app.dart';
import 'linux_getter_adapter.dart';

Future<UpgradeAllApp> linuxApp() async {
  final settings = LinuxAppSettings();
  await settings.restore();
  return UpgradeAllApp(
    getter: LinuxGetterAdapter(),
    settings: settings,
    hostBridge: null,
  );
}
