import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Interactive divider between two horizontally arranged panes.
///
/// Draws a 1 px hairline centred in an 8 px hit target, shows the
/// left-right resize cursor, tints on hover and while dragging, and resets
/// the pane to its default size on double-click / double-tap.
class ResizableSplitDivider extends StatefulWidget {
  const ResizableSplitDivider({
    super.key,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    required this.onReset,
    this.semanticLabel,
  });

  /// Width of the interactive hit target.
  static const double hitWidth = 8;

  final VoidCallback onDragStart;

  /// Horizontal drag delta in logical pixels (positive = to the right),
  /// already mirrored for right-to-left layouts.
  final ValueChanged<double> onDragUpdate;
  final VoidCallback onDragEnd;
  final VoidCallback onReset;
  final String? semanticLabel;

  @override
  State<ResizableSplitDivider> createState() => _ResizableSplitDividerState();
}

class _ResizableSplitDividerState extends State<ResizableSplitDivider> {
  bool _hovered = false;
  bool _dragging = false;

  double _direction(BuildContext context) =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = _dragging;
    final highlighted = _hovered || _dragging;
    final lineColor = active
        ? scheme.primary
        : highlighted
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.55),
            scheme.outlineVariant,
          )
        : scheme.outlineVariant;
    return Semantics(
      label: widget.semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: widget.onReset,
          onHorizontalDragStart: (_) {
            setState(() => _dragging = true);
            widget.onDragStart();
          },
          onHorizontalDragUpdate: (details) =>
              widget.onDragUpdate(details.delta.dx * _direction(context)),
          onHorizontalDragEnd: (_) {
            setState(() => _dragging = false);
            widget.onDragEnd();
          },
          onHorizontalDragCancel: () {
            setState(() => _dragging = false);
            widget.onDragEnd();
          },
          child: SizedBox(
            width: ResizableSplitDivider.hitWidth,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                curve: Curves.easeOut,
                width: highlighted ? 3 : 1,
                decoration: BoxDecoration(
                  color: lineColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sizing rules for the side navigation pane.
abstract final class SidebarMetrics {
  /// Labelled sidebar default width.
  static const double expandedDefault = 248;
  static const double expandedMin = 180;
  static const double expandedMax = 360;

  /// Icon-only rail width.
  static const double railWidth = 80;

  /// Dragging the expanded sidebar narrower than this collapses it to the
  /// icon rail; dragging the rail wider than [expandThreshold] expands it.
  static const double collapseThreshold = 156;
  static const double expandThreshold = 180;

  /// Content width kept beside the side navigation.
  static const double minContentWidth = 360;
}

/// Resolved side navigation geometry for the current window.
class SidebarLayout {
  const SidebarLayout({
    required this.width,
    required this.compact,
    required this.labelledByDefault,
  });

  final double width;

  /// Icon-only rail (labels hidden, tooltips kept).
  final bool compact;

  /// Whether the window size class shows the labelled sidebar by default.
  final bool labelledByDefault;
}

/// Resolves the side navigation width from the user's preferred width (null =
/// follow the window size class), the live drag width, and the window width.
///
/// The preferred width is never mutated here, so a narrow window only clamps
/// what is shown and the saved preference comes back when space returns.
SidebarLayout resolveSidebarLayout({
  required double windowWidth,
  required bool labelledByDefault,
  required double? preferredWidth,
  double? dragWidth,
  bool? dragCompact,
}) {
  final maxWidth = math.max(
    SidebarMetrics.railWidth,
    math.min(
      SidebarMetrics.expandedMax,
      windowWidth - SidebarMetrics.minContentWidth,
    ),
  );
  if (dragWidth != null && dragCompact != null) {
    if (dragCompact) {
      return SidebarLayout(
        width: SidebarMetrics.railWidth,
        compact: true,
        labelledByDefault: labelledByDefault,
      );
    }
    final width = dragWidth.clamp(
      math.min(SidebarMetrics.expandedMin, maxWidth),
      maxWidth,
    );
    return SidebarLayout(
      width: width.toDouble(),
      compact: false,
      labelledByDefault: labelledByDefault,
    );
  }
  final preferred = preferredWidth;
  if (preferred == null) {
    if (!labelledByDefault) {
      return SidebarLayout(
        width: SidebarMetrics.railWidth,
        compact: false,
        labelledByDefault: false,
      );
    }
    final width = SidebarMetrics.expandedDefault.clamp(
      SidebarMetrics.expandedMin,
      maxWidth,
    );
    // Not enough room for a labelled sidebar: show the icon rail instead.
    if (maxWidth < SidebarMetrics.expandedMin) {
      return SidebarLayout(
        width: SidebarMetrics.railWidth,
        compact: true,
        labelledByDefault: true,
      );
    }
    return SidebarLayout(
      width: width.toDouble(),
      compact: false,
      labelledByDefault: true,
    );
  }
  if (preferred < SidebarMetrics.collapseThreshold ||
      maxWidth < SidebarMetrics.expandedMin) {
    return SidebarLayout(
      width: SidebarMetrics.railWidth,
      compact: true,
      labelledByDefault: labelledByDefault,
    );
  }
  final width = preferred.clamp(SidebarMetrics.expandedMin, maxWidth);
  return SidebarLayout(
    width: width.toDouble(),
    compact: false,
    labelledByDefault: labelledByDefault,
  );
}

/// Sizing rules for master–detail list panes.
abstract final class ListPaneMetrics {
  static const double minWidth = 280;
  static const double minDetailWidth = 320;
}

/// Clamps the list pane width so both panes keep usable widths.
double resolveListPaneWidth({
  required double availableWidth,
  required double defaultWidth,
  double? preferredWidth,
  double? dragWidth,
}) {
  final maxWidth = math.max(
    ListPaneMetrics.minWidth,
    availableWidth -
        ListPaneMetrics.minDetailWidth -
        ResizableSplitDivider.hitWidth,
  );
  final wanted = dragWidth ?? preferredWidth ?? defaultWidth;
  return wanted.clamp(ListPaneMetrics.minWidth, maxWidth).toDouble();
}
