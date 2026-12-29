import 'dart:math' as math;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the navigator and its overlays in the largest unobstructed pane.
class AdaptiveWindow extends StatefulWidget {
  const AdaptiveWindow({super.key, required this.child});

  final Widget child;

  @override
  State<AdaptiveWindow> createState() => _AdaptiveWindowState();
}

class _AdaptiveWindowState extends State<AdaptiveWindow> {
  static const _channel = MethodChannel('net.xzos.upgradeall/window');
  Size? _size;
  bool _round = false;
  int _request = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.sizeOf(context);
    if (_size == size) return;
    _size = size;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _readShape(++_request);
    }
  }

  Future<void> _readShape(int request) async {
    bool round;
    try {
      round = await _channel.invokeMethod<bool>('isScreenRound') ?? false;
    } on MissingPluginException {
      round = false;
    } on PlatformException {
      round = false;
    }
    if (mounted && request == _request && _round != round) {
      setState(() => _round = round);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final size = media.size;
    final bounds = Offset.zero & size;
    // Edge to edge on every side: the navigator fills the window, so each
    // page's own background, app bar and navigation bar paint behind the
    // transparent system bars. System-bar and cutout insets stay in
    // MediaQuery; pages keep their interactive content inside them with
    // AppBar / NavigationBar / SafeArea (see [SafeSystemInsets]). Reserving
    // those insets here used to leave strips around the app that showed the
    // black window background, or a flat fill that would seam against a
    // future custom background.
    // Only physical obstructions (round watch faces, hinges, folds) carve
    // out the window.
    var safe = bounds;
    if (_round) {
      safe = media.padding.deflateRect(bounds);
      // The corners of this square lie on the physical circle.
      final side = size.shortestSide / math.sqrt2;
      safe = safe.intersect(
        Rect.fromCenter(center: bounds.center, width: side, height: side),
      );
    }
    final panes = DisplayFeatureSubScreen.subScreensInBounds(
      safe,
      DisplayFeatureSubScreen.avoidBounds(media),
    );
    final pane = panes.reduce(
      (a, b) => a.width * a.height >= b.width * b.height ? a : b,
    );
    final content = Padding(
      padding: EdgeInsets.fromLTRB(
        pane.left,
        pane.top,
        size.width - pane.right,
        size.height - pane.bottom,
      ),
      child: MediaQuery(
        data: media.removeDisplayFeatures(pane).copyWith(size: pane.size),
        child: widget.child,
      ),
    );
    // Nothing is painted behind the reserved obstruction area: a fill there
    // would be a fixed color, and the area is outside the visible circle or
    // covered by the hinge.
    return content;
  }
}

/// Keeps [child] (interactive page content) clear of the system bars, display
/// cutouts and side navigation bars, while the page's own background keeps
/// painting edge to edge behind the transparent bars.
///
/// The top inset is left alone by default because an [AppBar] already insets
/// its content and extends its own surface behind the status bar. Pass
/// [top] for pages without an app bar.
class SafeSystemInsets extends StatelessWidget {
  const SafeSystemInsets({super.key, required this.child, this.top = false});

  final Widget child;
  final bool top;

  @override
  Widget build(BuildContext context) => SafeArea(top: top, child: child);
}

bool narrowWindow(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 320;

bool usesNavigationMenu(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return narrowWindow(context) || (size.width < 600 && size.height < 360);
}

bool usesShellFab(BuildContext context) =>
    windowSizeClassOf(context).usesNavigationBar &&
    !usesNavigationMenu(context);

/// Scroll actions with the form when the keyboard or a short window leaves
/// too little space for a fixed dialog footer.
Widget windowDialog(
  BuildContext context, {
  Widget? icon,
  required Widget title,
  required Widget content,
  required List<Widget> actions,
}) {
  final height =
      MediaQuery.sizeOf(context).height -
      MediaQuery.viewInsetsOf(context).bottom;
  if (!narrowWindow(context) && height >= 400) {
    // Callers pass useSafeArea: false so the fullscreen variant can paint
    // behind the system bars; keep the floating dialog inside them here.
    return SafeArea(
      child: AlertDialog(
        icon: icon,
        title: title,
        content: content,
        scrollable: true,
        actions: actions,
      ),
    );
  }
  return Dialog.fullscreen(
    child: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DefaultTextStyle(
              style: Theme.of(context).textTheme.titleMedium!,
              child: title,
            ),
            const SizedBox(height: 12),
            content,
            Wrap(alignment: WrapAlignment.end, children: actions),
          ],
        ),
      ),
    ),
  );
}

/// Material 3 window size classes (width).
/// https://m3.material.io/foundations/layout/applying-layout
enum WindowSizeClass { compact, medium, expanded, large, extraLarge }

WindowSizeClass windowSizeClassOf(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 600) return WindowSizeClass.compact;
  if (width < 840) return WindowSizeClass.medium;
  if (width < 1200) return WindowSizeClass.expanded;
  if (width < 1600) return WindowSizeClass.large;
  return WindowSizeClass.extraLarge;
}

extension WindowSizeClassX on WindowSizeClass {
  bool get usesNavigationBar => this == WindowSizeClass.compact;
  bool get usesExtendedRail =>
      this == WindowSizeClass.large || this == WindowSizeClass.extraLarge;
  bool get usesSplitPane =>
      this == WindowSizeClass.expanded ||
      this == WindowSizeClass.large ||
      this == WindowSizeClass.extraLarge;
}

/// Bottom padding for scrollable lists on pages that show the extended
/// "Add package" FAB, so the last rows / device dividers can scroll clear of it.
///
/// FAB height (56) + FAB margin (16) + gap (16) + bottom safe-area inset.
/// On wider windows the FAB lives in the rail, so only a small gap is needed.
double listBottomPaddingForFab(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).bottom;
  if (!usesShellFab(context)) return 32 + safe;
  return 56 + 16 + 16 + safe;
}
