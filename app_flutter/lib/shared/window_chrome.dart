import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps desktop window decorations in step with the effective app theme.
///
/// Android and mobile system bars are styled from Dart with
/// [SystemUiOverlayStyle]; on Android the host activity is also told whether
/// the app is dark so it can set the bar icon appearance directly. Linux decorations are drawn by GTK or the window
/// manager, so the runner is told whether the app is dark and switches the
/// GTK theme variant. Other platforms ignore this.
class WindowChromeSync extends StatefulWidget {
  const WindowChromeSync({super.key, required this.child});

  final Widget child;

  @override
  State<WindowChromeSync> createState() => _WindowChromeSyncState();
}

class _WindowChromeSyncState extends State<WindowChromeSync> {
  static const _channel = MethodChannel('net.xzos.upgradeall/window_chrome');
  static const _androidChannel = MethodChannel('net.xzos.upgradeall/window');
  bool? _sentDark;
  bool? _sentAndroidDark;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kIsWeb) return;
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (defaultTargetPlatform == TargetPlatform.android) {
      // Keep the Android status / navigation bar icons in contrast with the
      // effective app theme (light icons on dark, dark icons on light), even
      // when the in-app theme differs from the system night mode.
      if (_sentAndroidDark != dark) {
        _sentAndroidDark = dark;
        _androidChannel
            .invokeMethod<void>('setSystemBarsDark', dark)
            .catchError((Object _) {});
      }
      return;
    }
    if (defaultTargetPlatform != TargetPlatform.linux) return;
    if (_sentDark == dark) return;
    _sentDark = dark;
    _channel.invokeMethod<void>('setDark', dark).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
