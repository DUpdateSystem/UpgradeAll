import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'widgets.dart';
import 'window_size.dart';

/// Widest content column of a single-pane page.
const double kPageContentWidth = 840;

/// Widest content column of a short form or a focused add flow.
const double kFormContentWidth = 720;

/// Space on each side of a centered content column of [maxContentWidth].
double pageGutter(double available, double maxContentWidth) =>
    math.max(0, (available - maxContentWidth) / 2);

/// App bar whose back button, title and actions share the edges of the page's
/// centered content column (see [ReadableWidth]).
///
/// The bar's surface still spans the whole window, so the scrolled-under tint
/// and the status bar area stay continuous. On windows narrower than
/// [maxContentWidth] it is a plain [AppBar].
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({
    super.key,
    this.title,
    this.actions,
    this.topLevel = false,
    this.maxContentWidth = kPageContentWidth,
  });

  final Widget? title;
  final List<Widget>? actions;

  /// Top-level destinations use the larger page title.
  final bool topLevel;
  final double maxContentWidth;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = pageGutter(
          constraints.maxWidth - MediaQuery.paddingOf(context).horizontal,
          maxContentWidth,
        );
        return AppBar(
          leading: _leading(context, gutter),
          leadingWidth: gutter > 0 ? gutter + kToolbarHeight : null,
          titleSpacing: _hasLeading(context)
              ? null
              : gutter + NavigationToolbar.kMiddleSpacing,
          title: title,
          titleTextStyle: topLevel ? topLevelTitleTextStyle(context) : null,
          actions: actions,
          actionsPadding: EdgeInsets.only(right: gutter),
        );
      },
    );
  }

  static bool _hasLeading(BuildContext context) =>
      ModalRoute.of(context)?.impliesAppBarDismissal ?? false;

  /// Only needed when the button has to move in to the content column;
  /// otherwise the [AppBar] implies the same button itself.
  static Widget? _leading(BuildContext context, double gutter) {
    if (gutter <= 0 || !_hasLeading(context)) return null;
    final route = ModalRoute.of(context);
    final fullscreen = route is PageRoute<dynamic> && route.fullscreenDialog;
    return Padding(
      padding: EdgeInsets.only(left: gutter),
      child: Center(
        child: fullscreen ? const CloseButton() : const BackButton(),
      ),
    );
  }
}

/// Sliver counterpart of a top-level [PageAppBar].
///
/// Phones in portrait get the collapsing Material medium bar (large title that
/// shrinks while scrolling); wide or short windows get a single-row bar on the
/// content column.
class SliverPageAppBar extends StatelessWidget {
  const SliverPageAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
  });

  final String title;
  final List<Widget>? actions;

  /// Set while the bar shows a temporary mode such as selection; it then
  /// stays a single row on every window.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final roomy =
        windowSizeClassOf(context).usesNavigationBar &&
        MediaQuery.sizeOf(context).height >= 480;
    if (roomy && leading == null) {
      return SliverAppBar.medium(title: Text(title), actions: actions);
    }
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final gutter = pageGutter(
          constraints.crossAxisExtent,
          kPageContentWidth,
        );
        return SliverAppBar(
          pinned: true,
          leading: leading == null
              ? null
              : Padding(
                  padding: EdgeInsets.only(left: gutter),
                  child: leading,
                ),
          leadingWidth: leading == null ? null : gutter + kToolbarHeight,
          title: Text(title),
          titleSpacing: leading == null
              ? gutter + NavigationToolbar.kMiddleSpacing
              : null,
          titleTextStyle: topLevelTitleTextStyle(context),
          actions: actions,
          actionsPadding: EdgeInsets.only(right: gutter),
        );
      },
    );
  }
}
