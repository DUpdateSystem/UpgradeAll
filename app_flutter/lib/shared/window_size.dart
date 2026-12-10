import 'package:material_ui/material_ui.dart';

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
  bool get usesNavigationBar =>
      this == WindowSizeClass.compact || this == WindowSizeClass.medium;
  bool get usesExtendedRail =>
      this == WindowSizeClass.large || this == WindowSizeClass.extraLarge;
  bool get usesSplitPane =>
      this == WindowSizeClass.expanded ||
      this == WindowSizeClass.large ||
      this == WindowSizeClass.extraLarge;
}
