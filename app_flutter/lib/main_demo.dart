// Demo entrypoint backed by fixture data (no Rust getter needed).
import 'package:flutter/gestures.dart';
//
//   flutter run -d linux -t lib/main_demo.dart
//
// Screenshot mode (environment variables, desktop only):
//   DEMO_SHOT=/abs/path.png DEMO_W=412 DEMO_H=915 DEMO_DEST=library
//   DEMO_PAGE=detail|settings|add DEMO_LOCALE=zh DEMO_THEME=dark
//   DEMO_REMOTE=1 (add a remote PC getter endpoint "xz-desktop")
//   DEMO_STATE=update_all|manual|manual_checked  (Updates page interaction)
//   DEMO_WAIT_MS=... (extra wait before capture)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_keys.dart';
import 'app/app_settings.dart';
import 'l10n/app_locales.dart';
import 'app/services.dart';
import 'data/proposed_getter_api.dart';
import 'dev/demo_getter_adapter.dart';
import 'features/add_package/add_package_page.dart';
import 'features/package_detail/package_detail_page.dart';
import 'features/settings/settings_page.dart';
import 'getter_adapter.dart';
import 'shared/device_segments.dart';

final _env = Platform.environment;
final _shot = _env['DEMO_SHOT'] ?? '';
final _width = int.tryParse(_env['DEMO_W'] ?? '') ?? 0;
final _height = int.tryParse(_env['DEMO_H'] ?? '') ?? 0;
final _dest = _env['DEMO_DEST'] ?? 'updates';
final _page = _env['DEMO_PAGE'] ?? '';
final _locale = _env['DEMO_LOCALE'] ?? '';
final _theme = _env['DEMO_THEME'] ?? '';
final _remote = (_env['DEMO_REMOTE'] ?? '') == '1';
final _state = _env['DEMO_STATE'] ?? '';
final _waitMs = int.tryParse(_env['DEMO_WAIT_MS'] ?? '') ?? 0;
final _scroll = double.tryParse(_env['DEMO_SCROLL'] ?? '') ?? 0;

Future<void> _wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

Future<void> _tap(Key key) async {
  final element = _findByKey(key);
  if (element == null) {
    stderr.writeln('demo: key $key not found');
    return;
  }
  final box = element.renderObject! as RenderBox;
  final center = box.localToGlobal(box.size.center(Offset.zero));
  GestureBinding.instance.handlePointerEvent(
    PointerDownEvent(position: center),
  );
  GestureBinding.instance.handlePointerEvent(PointerUpEvent(position: center));
  await _wait(500);
}

Element? _findByKey(Key key) {
  Element? found;
  void visit(Element e) {
    if (found != null) return;
    if (e.widget.key == key) {
      found = e;
      return;
    }
    e.visitChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  return found;
}

Future<void> _drag(Offset start, Offset delta) async {
  final binding = GestureBinding.instance;
  binding.handlePointerEvent(PointerDownEvent(position: start));
  const steps = 10;
  for (var i = 1; i <= steps; i++) {
    binding.handlePointerEvent(
      PointerMoveEvent(
        position: start + delta * (i / steps),
        delta: delta / steps.toDouble(),
      ),
    );
    await _wait(16);
  }
  binding.handlePointerEvent(PointerUpEvent(position: start + delta));
  await _wait(600);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final local = DemoGetterAdapter();
  final settings = AppSettings()
    ..themeMode = _theme == 'dark' ? ThemeMode.dark : ThemeMode.light
    ..useDynamicColor = false
    ..localeOverride = parseLocalePreference(_locale);
  final navigatorKey = GlobalKey<NavigatorState>();
  final boundaryKey = GlobalKey();

  final registry = DeviceRegistry(
    DeviceEndpoint(
      device: const DeviceSummary(
        id: kLocalDeviceId,
        displayName: 'Pixel 8',
        endpoint: 'local',
        local: true,
      ),
      getter: local,
    ),
    remotes: <DeviceEndpoint>[
      if (_remote)
        DeviceEndpoint(
          device: const DeviceSummary(
            id: 'pc-1',
            displayName: 'xz-desktop',
            endpoint: 'http://192.168.1.20:7420/rpc',
            local: false,
          ),
          getter: DemoGetterAdapter(remote: true),
        ),
    ],
  );

  final Widget upgradeAll = UpgradeAllApp(
    getter: local,
    settings: settings,
    devices: registry,
    navigatorKey: navigatorKey,
    initialDestination: ShellDestination.values.byName(_dest),
  );
  Widget app = upgradeAll;
  if (_width > 0 && _height > 0) {
    final size = Size(_width.toDouble(), _height.toDouble());
    app = Directionality(
      textDirection: TextDirection.ltr,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size),
            child: RepaintBoundary(key: boundaryKey, child: upgradeAll),
          ),
        ),
      ),
    );
  } else {
    app = RepaintBoundary(key: boundaryKey, child: upgradeAll);
  }
  runApp(app);

  await _wait(900);
  if (_page.isNotEmpty) {
    final nav = navigatorKey.currentState!;
    final snapshot = await local.loadSnapshot();
    final first = snapshot.apps.firstWhere(
      (AppSummary a) => a.updateStatus == 'available' && a.pinVersion == null,
    );
    nav.push<void>(
      MaterialPageRoute<void>(
        builder: (_) => switch (_page) {
          'detail' => PackageDetailPage(app: first),
          'settings' => const SettingsPage(),
          'add' => const AddPackagePage(),
          _ => throw ArgumentError(_page),
        },
      ),
    );
    await _wait(600);
  }

  switch (_state) {
    case 'update_all':
      await _tap(AppKeys.updateAll);
    case 'manual':
      await _tap(AppKeys.selectPackages);
    case 'manual_checked':
      await _tap(AppKeys.selectPackages);
      await _tap(AppKeys.rowCheckbox('android/app/org.schabi.newpipe'));
      await _tap(
        AppKeys.rowCheckbox('android/app/com.google.android.apps.messaging'),
      );
      await _tap(AppKeys.rowCheckbox('android/app/org.fdroid.fdroid'));
  }

  if (_scroll > 0) {
    final start = Offset(
      _width > 0 ? _width / 2 : 200,
      (_height > 0 ? _height : 900) * 0.7,
    );
    await _drag(start, Offset(0, -_scroll));
  }

  if (_shot.isNotEmpty) {
    await _wait(1200 + _waitMs);
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(_shot).writeAsBytes(bytes!.buffer.asUint8List());
    exit(0);
  }
}
