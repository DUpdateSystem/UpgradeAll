import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

enum _Density { normal, compact, minimal }

class _LayoutParentData extends ContainerBoxParentData<RenderBox> {}

/// Keeps the empty-state action above the FAB when there is room on the screen.
/// The original order and spacing are preserved whenever they fit.
class AdaptiveUpdatesEmptyState extends StatelessWidget {
  const AdaptiveUpdatesEmptyState({
    super.key,
    required this.diagnostics,
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    this.emptyKey,
  });

  final Widget diagnostics;
  final IconData icon;
  final String title;
  final String body;
  final Widget action;
  final Key? emptyKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: _Section(
          key: emptyKey,
          availableHeight:
              constraints.viewportMainAxisExtent -
              constraints.precedingScrollExtent,
          children: <Widget>[
            diagnostics,
            Icon(icon, size: 48, color: theme.colorScheme.onSurfaceVariant),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            action,
          ],
        ),
      ),
    );
  }
}

class _Section extends MultiChildRenderObjectWidget {
  const _Section({
    super.key,
    required super.children,
    required this.availableHeight,
  });

  final double availableHeight;

  @override
  _RenderSection createRenderObject(BuildContext context) =>
      _RenderSection(availableHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderSection renderObject) {
    if (renderObject.availableHeight != availableHeight) {
      renderObject.availableHeight = availableHeight;
      renderObject.markNeedsLayout();
    }
  }
}

class _RenderSection extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _LayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _LayoutParentData> {
  _RenderSection(this.availableHeight);

  double availableHeight;
  bool _emptyFirst = false;
  _Density _density = _Density.normal;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _LayoutParentData) {
      child.parentData = _LayoutParentData();
    }
  }

  @override
  void performLayout() {
    final children = getChildrenAsList();
    final diagnostics = children.first;
    final content = children.sublist(1);
    final width = constraints.maxWidth;
    diagnostics.layout(
      BoxConstraints.tightFor(width: width),
      parentUsesSize: true,
    );
    final contentWidth = math.min(420.0, math.max(0.0, width - 64));
    for (final child in content) {
      child.layout(
        BoxConstraints(maxWidth: contentWidth),
        parentUsesSize: true,
      );
    }

    double actionBottom(_Density density) {
      final normal = density == _Density.normal;
      final minimal = density == _Density.minimal;
      var y = normal ? 56.0 : 8.0;
      final gaps = normal
          ? const <double>[16, 8, 20]
          : const <double>[8, 4, 12];
      for (var i = 0; i < content.length; i++) {
        if (i == 0 && minimal) continue;
        y += content[i].size.height;
        if (i < gaps.length) y += gaps[i];
      }
      return y;
    }

    final diagnosticHeight = diagnostics.size.height;
    final candidates = <(_Density, bool)>[
      (_Density.normal, false),
      (_Density.compact, false),
      if (diagnosticHeight > 0) (_Density.normal, true),
      if (diagnosticHeight > 0) (_Density.compact, true),
      (_Density.minimal, true),
    ];
    var chosen = candidates.last;
    for (final candidate in candidates) {
      final bottom =
          (candidate.$2 ? 0 : diagnosticHeight) + actionBottom(candidate.$1);
      if (bottom <= availableHeight) {
        chosen = candidate;
        break;
      }
    }

    _density = chosen.$1;
    _emptyFirst = chosen.$2;
    final normal = _density == _Density.normal;
    final minimal = _density == _Density.minimal;
    var y = _emptyFirst ? 0.0 : diagnosticHeight;
    y += normal ? 56 : 8;
    final gaps = normal ? const <double>[16, 8, 20] : const <double>[8, 4, 12];
    for (var i = 0; i < content.length; i++) {
      final child = content[i];
      (child.parentData! as _LayoutParentData).offset = Offset(
        (width - child.size.width) / 2,
        y,
      );
      if (i == 0 && minimal) continue;
      y += child.size.height;
      if (i < gaps.length) y += gaps[i];
    }
    y += normal ? 32 : 8;
    (diagnostics.parentData! as _LayoutParentData).offset = Offset(
      0,
      _emptyFirst ? y : 0,
    );
    size = constraints.constrain(
      Size(width, y + (_emptyFirst ? diagnosticHeight : 0)),
    );
  }

  Iterable<RenderBox> _orderedChildren() {
    final children = getChildrenAsList();
    if (children.isEmpty) return const <RenderBox>[];
    final content = children.sublist(_density == _Density.minimal ? 2 : 1);
    return _emptyFirst
        ? <RenderBox>[...content, children.first]
        : <RenderBox>[children.first, ...content];
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    _orderedChildren().forEach(visitor);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in _orderedChildren().toList().reversed) {
      final data = child.parentData! as _LayoutParentData;
      if (result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, position) =>
            child.hitTest(result, position: position),
      )) {
        return true;
      }
    }
    return false;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in _orderedChildren()) {
      context.paintChild(
        child,
        offset + (child.parentData! as _LayoutParentData).offset,
      );
    }
  }
}
