import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide scroll behavior that also lets a mouse (and trackpad) drag
/// scrollables, so horizontal chip bars can be dragged on desktop and web.
///
/// Flutter's default [ScrollBehavior.dragDevices] only contains touch-like
/// devices, which leaves mouse drags on Linux/Windows/macOS/web inert.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const <PointerDeviceKind>{
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.unknown,
  };
}

/// Horizontally scrollable strip (filter chips, toolbars) that also scrolls
/// with a vertical mouse wheel.
///
/// A horizontal [Scrollable] only reacts to the horizontal component of a
/// [PointerScrollEvent]; a plain vertical wheel reports `dx == 0`, so without
/// this wrapper the wheel does nothing over the strip. When the event is
/// mostly vertical it is translated into a horizontal scroll, clamped to the
/// scroll extents. Mostly horizontal events (trackpads, tilt wheels,
/// Shift+wheel) keep the default horizontal handling.
class HorizontalScrollStrip extends StatefulWidget {
  const HorizontalScrollStrip({
    super.key,
    required this.child,
    this.padding,
    this.scrollKey,
    this.height,
  });

  /// Builds a strip whose [children] are laid out in a [Row].
  HorizontalScrollStrip.row({
    super.key,
    required List<Widget> children,
    this.padding,
    this.scrollKey,
    this.height,
  }) : child = Row(children: children);

  final Widget child;
  final EdgeInsetsGeometry? padding;

  /// Key placed on the inner scroll view (for example a [PageStorageKey]).
  final Key? scrollKey;

  /// Optional fixed height for chip bars.
  final double? height;

  @override
  State<HorizontalScrollStrip> createState() => _HorizontalScrollStripState();
}

class _HorizontalScrollStripState extends State<HorizontalScrollStrip> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || !_controller.hasClients) return;
    final delta = event.scrollDelta;
    if (delta.dy == 0 || delta.dy.abs() <= delta.dx.abs()) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;
    final target = (position.pixels + delta.dy).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (target == position.pixels) return;
    GestureBinding.instance.pointerSignalResolver.register(event, (
      PointerSignalEvent resolved,
    ) {
      if (!_controller.hasClients) return;
      final p = _controller.position;
      final next = (p.pixels + delta.dy).clamp(
        p.minScrollExtent,
        p.maxScrollExtent,
      );
      if (next == p.pixels) return;
      p.pointerScroll(next - p.pixels);
      resolved.respond(allowPlatformDefault: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget strip = Listener(
      onPointerSignal: _onPointerSignal,
      child: SingleChildScrollView(
        key: widget.scrollKey,
        controller: _controller,
        scrollDirection: Axis.horizontal,
        padding: widget.padding,
        child: widget.child,
      ),
    );
    if (widget.height != null) {
      strip = SizedBox(height: widget.height, child: strip);
    }
    return strip;
  }
}
