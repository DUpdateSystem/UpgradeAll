import 'package:material_ui/material_ui.dart';

/// Applies a saved order to [current]: saved ids that still exist keep their
/// saved relative order, and ids missing from the saved order go at the end
/// in their [current] order.
List<String> applySavedOrder(List<String> current, List<String>? saved) {
  if (saved == null || saved.isEmpty) return List<String>.of(current);
  final remaining = current.toSet();
  final result = <String>[];
  for (final id in saved) {
    if (remaining.remove(id)) result.add(id);
  }
  for (final id in current) {
    if (remaining.remove(id)) result.add(id);
  }
  return result;
}

/// Moves the item at [oldIndex] to [newIndex] as reported by
/// [ReorderableListView.onReorderItem] (already adjusted for the removal).
List<String> reorderIds(List<String> ids, int oldIndex, int newIndex) {
  final next = List<String>.of(ids);
  final moved = next.removeAt(oldIndex);
  next.insert(newIndex.clamp(0, next.length), moved);
  return next;
}

/// A vertical list whose items can be reordered by long-press drag on any
/// platform, built on Flutter's [ReorderableListView]. Meant to be nested in
/// an outer scroll view.
///
/// When [dragHandleOnly] is set, each item is not draggable as a whole; the
/// builder receives a wrapper that makes the part it wraps (for example a
/// group header) the long-press drag handle. This lets nested reorderable
/// lists coexist.
class ReorderableSection extends StatelessWidget {
  const ReorderableSection({
    super.key,
    required this.ids,
    required this.itemBuilder,
    required this.onReorder,
    this.dragHandleOnly = false,
    this.enabled = true,
  });

  final List<String> ids;
  final Widget Function(
    BuildContext context,
    String id,
    int index,
    Widget Function(Widget child) dragHandle,
  )
  itemBuilder;

  /// Called with the full new order of [ids].
  final ValueChanged<List<String>> onReorder;
  final bool dragHandleOnly;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      buildDefaultDragHandles: false,
      itemCount: ids.length,
      onReorderItem: (oldIndex, newIndex) {
        if (oldIndex == newIndex) return;
        onReorder(reorderIds(ids, oldIndex, newIndex));
      },
      itemBuilder: (context, index) {
        final id = ids[index];
        Widget handle(Widget child) => ReorderableDelayedDragStartListener(
          index: index,
          enabled: enabled,
          child: child,
        );
        final item = itemBuilder(context, id, index, handle);
        return KeyedSubtree(
          key: ValueKey<String>('reorder.$id'),
          child: dragHandleOnly || !enabled ? item : handle(item),
        );
      },
    );
  }
}
