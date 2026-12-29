import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps desktop window decorations in step with the effective app theme.
///
/// Android and mobile system bars are styled from Dart with
/// [SystemUiOverlayStyle]. Linux decorations are drawn by GTK or the window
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
  bool? _sentDark;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.linux) return;
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (_sentDark == dark) return;
    _sentDark = dark;
    _channel.invokeMethod<void>('setDark', dark).catchError((Object _) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
