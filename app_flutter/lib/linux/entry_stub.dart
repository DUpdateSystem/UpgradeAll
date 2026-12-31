import '../app/app.dart';

Future<UpgradeAllApp> desktopApp() =>
    throw UnsupportedError('Desktop runtime requires FFI');

Future<UpgradeAllApp> linuxApp() => desktopApp();
