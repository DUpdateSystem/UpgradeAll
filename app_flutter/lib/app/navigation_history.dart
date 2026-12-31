import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A [MaterialPageRoute] that knows how to recreate itself so browser-style
/// Forward navigation can re-push a previously popped route.
class HistoryPageRoute<T> extends MaterialPageRoute<T> {
  HistoryPageRoute({
    required super.builder,
    super.settings,
    super.maintainState,
    super.fullscreenDialog,
  });

  HistoryPageRoute<T> recreate() => HistoryPageRoute<T>(
    builder: builder,
    settings: settings,
    maintainState: maintainState,
    fullscreenDialog: fullscreenDialog,
  );
}

sealed class _HistoryEntry {
  const _HistoryEntry();
}

final class _RouteHistoryEntry extends _HistoryEntry {
  const _RouteHistoryEntry(this.recreate);
  final Route<dynamic> Function() recreate;
}

final class _StateHistoryEntry extends _HistoryEntry {
  const _StateHistoryEntry({required this.apply, required this.captureCurrent});
  final VoidCallback apply;
  final _StateHistoryEntry Function() captureCurrent;
}

/// Browser / file-manager style Back & Forward navigation history for UpgradeAll.
class NavigationHistoryController extends ChangeNotifier {
  final List<_StateHistoryEntry> _shellBackStack = <_StateHistoryEntry>[];
  final List<_HistoryEntry> _forwardStack = <_HistoryEntry>[];
  final List<Route<dynamic>> _routeStack = <Route<dynamic>>[];
  bool _replaying = false;

  /// True when a modal dialog, bottom sheet, or popup menu is the top route.
  bool get isPopupRouteOnTop =>
      _routeStack.isNotEmpty && _routeStack.last is PopupRoute;

  late final NavigationHistoryObserver observer = NavigationHistoryObserver(
    this,
  );

  NavigatorState? get _navigator => observer.navigator;

  bool get canGoBack =>
      (_navigator?.canPop() ?? false) || _shellBackStack.isNotEmpty;

  bool get canGoForward => _forwardStack.isNotEmpty;

  /// Records a reversible in-shell selection change (e.g. selecting a package
  /// in the desktop split pane).
  void recordShellSelection<T>({
    required T previous,
    required T next,
    required void Function(T value) apply,
  }) {
    if (_replaying || previous == next) return;
    _StateHistoryEntry makeEntry(T restoreValue, T oppositeValue) {
      return _StateHistoryEntry(
        apply: () => apply(restoreValue),
        captureCurrent: () => makeEntry(oppositeValue, restoreValue),
      );
    }

    _shellBackStack.add(makeEntry(previous, next));
    _forwardStack.clear();
    notifyListeners();
  }

  bool goBack() {
    final nav = _navigator;
    if (nav != null && nav.canPop()) {
      // Use maybePop so PopScope (e.g. unsaved-changes guard) can intercept.
      nav.maybePop();
      return true;
    }
    if (_shellBackStack.isNotEmpty) {
      final entry = _shellBackStack.removeLast();
      _forwardStack.add(entry.captureCurrent());
      _replaying = true;
      try {
        entry.apply();
      } finally {
        _replaying = false;
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  bool goForward() {
    if (_forwardStack.isEmpty) return false;
    final entry = _forwardStack.removeLast();
    _replaying = true;
    try {
      switch (entry) {
        case _RouteHistoryEntry(:final recreate):
          final nav = _navigator;
          if (nav == null) return false;
          nav.push<dynamic>(recreate());
        case _StateHistoryEntry(:final apply, :final captureCurrent):
          _shellBackStack.add(captureCurrent());
          apply();
      }
    } finally {
      _replaying = false;
    }
    notifyListeners();
    return true;
  }

  void _onRoutePushed(Route<dynamic> route, {required bool isInitial}) {
    _routeStack.add(route);
    if (isInitial || _replaying) return;
    if (_forwardStack.isNotEmpty) {
      _forwardStack.clear();
      notifyListeners();
    }
  }

  void _onRoutePopped(Route<dynamic> route) {
    _routeStack.remove(route);
    if (route is HistoryPageRoute) {
      _forwardStack.add(_RouteHistoryEntry(route.recreate));
      notifyListeners();
    }
  }

  void _onRouteRemoved(Route<dynamic> route) {
    _routeStack.remove(route);
  }

  void _onRouteReplaced({
    Route<dynamic>? newRoute,
    Route<dynamic>? oldRoute,
  }) {
    final idx = oldRoute == null ? -1 : _routeStack.indexOf(oldRoute);
    if (idx >= 0) {
      if (newRoute != null) {
        _routeStack[idx] = newRoute;
      } else {
        _routeStack.removeAt(idx);
      }
    } else if (newRoute != null) {
      _routeStack.add(newRoute);
    }
  }
}

class NavigationHistoryObserver extends NavigatorObserver {
  NavigationHistoryObserver(this.controller);

  final NavigationHistoryController controller;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    controller._onRoutePushed(route, isInitial: previousRoute == null);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    controller._onRoutePopped(route);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    controller._onRouteRemoved(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    controller._onRouteReplaced(newRoute: newRoute, oldRoute: oldRoute);
  }
}

class NavigationHistoryScope
    extends InheritedNotifier<NavigationHistoryController> {
  const NavigationHistoryScope({
    super.key,
    required NavigationHistoryController controller,
    required super.child,
  }) : super(notifier: controller);

  static NavigationHistoryController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<NavigationHistoryScope>()
      ?.notifier;

  static NavigationHistoryController? maybeRead(BuildContext context) => context
      .getInheritedWidgetOfExactType<NavigationHistoryScope>()
      ?.notifier;
}

/// Returns true when an [EditableText] currently owns primary keyboard focus.
bool isEditableTextFocused() {
  final focusContext = FocusManager.instance.primaryFocus?.context;
  if (focusContext == null) return false;
  if (focusContext.widget is EditableText) return true;
  return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Wraps the app with mouse side-button (`kBackMouseButton` /
/// `kForwardMouseButton`) and desktop/web keyboard Back/Forward shortcuts:
/// - `LogicalKeyboardKey.browserBack` / `browserForward` (always active)
/// - `Alt + ArrowLeft` / `Alt + ArrowRight` on non-macOS (skipped when an
///   [EditableText] has primary focus)
/// - `Meta + BracketLeft` (`Cmd + [`) / `Meta + BracketRight` (`Cmd + ]`)
///   on macOS.
class AppNavigationShortcuts extends StatefulWidget {
  const AppNavigationShortcuts({
    super.key,
    required this.controller,
    required this.child,
  });

  final NavigationHistoryController controller;
  final Widget child;

  @override
  State<AppNavigationShortcuts> createState() => _AppNavigationShortcutsState();
}

class _AppNavigationShortcutsState extends State<AppNavigationShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.browserBack) {
      return widget.controller.goBack();
    }
    if (key == LogicalKeyboardKey.browserForward) {
      return widget.controller.goForward();
    }

    if (key == LogicalKeyboardKey.escape) {
      final hw = HardwareKeyboard.instance;
      final noModifiers =
          !hw.isAltPressed &&
          !hw.isControlPressed &&
          !hw.isMetaPressed &&
          !hw.isShiftPressed;
      if (!noModifiers) return false;
      // Let Flutter's default DismissAction close modal dialogs / bottom
      // sheets / popup menus first when a PopupRoute is on top.
      if (widget.controller.isPopupRouteOnTop) return false;
      return widget.controller.goBack();
    }

    final hw = HardwareKeyboard.instance;
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      final metaOnly = hw.isMetaPressed &&
          !hw.isControlPressed &&
          !hw.isAltPressed &&
          !hw.isShiftPressed;
      if (metaOnly && key == LogicalKeyboardKey.bracketLeft) {
        return widget.controller.goBack();
      }
      if (metaOnly && key == LogicalKeyboardKey.bracketRight) {
        return widget.controller.goForward();
      }
      return false;
    }

    final altOnly = hw.isAltPressed &&
        !hw.isControlPressed &&
        !hw.isMetaPressed &&
        !hw.isShiftPressed;
    if (altOnly &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      if (isEditableTextFocused()) {
        return false;
      }
      return key == LogicalKeyboardKey.arrowLeft
          ? widget.controller.goBack()
          : widget.controller.goForward();
    }
    return false;
  }

  void _handlePointerDown(PointerDownEvent event) {
    if ((event.buttons & kBackMouseButton) != 0) {
      widget.controller.goBack();
    } else if ((event.buttons & kForwardMouseButton) != 0) {
      widget.controller.goForward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _handlePointerDown,
      child: widget.child,
    );
  }
}
