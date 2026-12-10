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

/// Bottom padding for scrollable lists on pages that show the extended
/// "Add package" FAB, so the last rows / device dividers can scroll clear of it.
///
/// FAB height (56) + FAB margin (16) + gap (16) + bottom safe-area inset.
/// On wider windows the FAB lives in the rail, so only a small gap is needed.
double listBottomPaddingForFab(BuildContext context) {
  final safe = MediaQuery.paddingOf(context).bottom;
  if (windowSizeClassOf(context) != WindowSizeClass.compact) return 32 + safe;
  return 56 + 16 + 16 + safe;
}
