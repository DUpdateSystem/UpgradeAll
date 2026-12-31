import 'package:material_ui/material_ui.dart';

import '../app/app_keys.dart';
import 'upgradeall_logo.dart';

/// Keys used by the launch transition (and its tests).
abstract final class LaunchLogoKeys {
  static const Key surface = ValueKey<String>('launch.surface');
  static const Key logo = ValueKey<String>('launch.logo');
  static const Key refreshLogo = ValueKey<String>('updates.refresh_logo');
}

enum _LaunchPhase { waiting, flying, done }

/// Shows the spinning UpgradeAll logo while the app is genuinely starting up
/// or loading its initial snapshot, then flies the logo into the Updates
/// page's refresh button.
///
/// No artificial delay is added: the flight starts as soon as the initial
/// load completes. If the refresh button is not on screen (another start
/// destination) or animations are disabled, the app is revealed immediately.
class LaunchLogoController extends ChangeNotifier {
  _LaunchPhase _phase = _LaunchPhase.waiting;
  final GlobalKey refreshTargetKey = GlobalKey(
    debugLabel: 'launchRefreshTarget',
  );

  /// The initial snapshot finished loading (successfully or with an error).
  bool initialLoadDone = false;

  /// Rotation handed over to the refresh button when the flight lands.
  double landedTurns = 0;
  int landingSerial = 0;

  bool get waiting => _phase == _LaunchPhase.waiting;
  bool get flying => _phase == _LaunchPhase.flying;
  bool get finished => _phase == _LaunchPhase.done;

  /// Whether the refresh button's own logo must stay hidden because the
  /// launch overlay is drawing the logo.
  bool get hidesRefreshLogo => _phase != _LaunchPhase.done;

  void markInitialLoadDone() {
    if (initialLoadDone) return;
    initialLoadDone = true;
    notifyListeners();
  }

  void startFlight() {
    if (_phase != _LaunchPhase.waiting) return;
    _phase = _LaunchPhase.flying;
    notifyListeners();
  }

  void finish({double turns = 0}) {
    if (_phase == _LaunchPhase.done) return;
    _phase = _LaunchPhase.done;
    landedTurns = turns;
    landingSerial++;
    notifyListeners();
  }
}

class LaunchLogoScope extends InheritedNotifier<LaunchLogoController> {
  const LaunchLogoScope({
    super.key,
    required LaunchLogoController controller,
    required super.child,
  }) : super(notifier: controller);

  static LaunchLogoController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LaunchLogoScope>()?.notifier;

  static LaunchLogoController? maybeRead(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LaunchLogoScope>()?.notifier;
}

/// Wraps the app content (placed in 'MaterialApp.builder') with the launch
/// overlay.
class LaunchLogoHost extends StatefulWidget {
  const LaunchLogoHost({
    super.key,
    required this.controller,
    required this.startupPending,
    required this.child,
  });

  final LaunchLogoController controller;

  /// True while the platform startup work (e.g. legacy migration) runs.
  final bool startupPending;
  final Widget child;

  @override
  State<LaunchLogoHost> createState() => _LaunchLogoHostState();
}

class _LaunchLogoHostState extends State<LaunchLogoHost>
    with TickerProviderStateMixin {
  static const double _launchSize = 96;
  static const Duration _flightDuration = Duration(milliseconds: 500);

  final GlobalKey _overlayKey = GlobalKey(debugLabel: 'launchOverlay');
  late final LogoSpinController _spin = LogoSpinController(vsync: this);
  late final AnimationController _flight = AnimationController(
    vsync: this,
    duration: _flightDuration,
  );
  Rect? _flightStart;
  Rect? _flightEnd;
  bool _checkScheduled = false;

  LaunchLogoController get _launch => widget.controller;

  @override
  void initState() {
    super.initState();
    _launch.addListener(_onLaunchChanged);
    _flight.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _launch.finish(turns: _spin.turns.value);
      }
    });
  }

  void _onLaunchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _launch.removeListener(_onLaunchChanged);
    _spin.dispose();
    _flight.dispose();
    super.dispose();
  }

  void _scheduleCheck() {
    if (_checkScheduled || _launch.finished) return;
    _checkScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkScheduled = false;
      if (!mounted) return;
      _check();
      // Keep re-checking after every frame while the launch surface waits:
      // the state it inspects (migration recovery page, mounted Updates page,
      // refresh button layout) can change without this host rebuilding.
      if (_launch.waiting) {
        WidgetsBinding.instance.scheduleFrame();
        _scheduleCheck();
      }
    });
  }

  Rect? _targetRect() {
    final target = _launch.refreshTargetKey.currentContext?.findRenderObject();
    final overlay = _overlayKey.currentContext?.findRenderObject();
    if (target is! RenderBox || overlay is! RenderBox) return null;
    if (!target.attached || !overlay.attached || !target.hasSize) return null;
    final topLeft = target.localToGlobal(Offset.zero, ancestor: overlay);
    return topLeft & target.size;
  }

  bool _migrationNeedsAttention() =>
      findDescendant(context, (w) => w.key == AppKeys.migrationRoute);

  void _check() {
    if (!_launch.waiting) return;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (widget.startupPending) {
      // Legacy migration failed and shows its own recovery page: reveal it.
      if (_migrationNeedsAttention()) _launch.finish();
      return;
    }
    if (!_launch.initialLoadDone) {
      // Started on another destination: the Updates page (and its refresh
      // button) is not mounted, so reveal the app as soon as it is shown.
      final updatesMounted = findDescendant(
        context,
        (w) => w.key == AppKeys.homeRoute || w.key == AppKeys.appsRoute,
      );
      if (!updatesMounted) _launch.finish();
      return;
    }
    final target = _targetRect();
    if (target == null || reduceMotion) {
      _launch.finish();
      return;
    }
    final overlay =
        _overlayKey.currentContext!.findRenderObject()! as RenderBox;
    final center = overlay.size.center(Offset.zero);
    _flightStart = Rect.fromCenter(
      center: center,
      width: _launchSize,
      height: _launchSize,
    );
    _flightEnd = target;
    _launch.startFlight();
    _flight.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final phaseWaiting = _launch.waiting;
    _spin.update(
      spinning: !_launch.finished && (phaseWaiting || _launch.flying),
      reduceMotion: reduceMotion,
    );
    _scheduleCheck();

    return LaunchLogoScope(
      controller: _launch,
      child: Directionality(
        textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
        child: Stack(
          key: _overlayKey,
          fit: StackFit.expand,
          children: <Widget>[
            widget.child,
            if (!_launch.finished) _buildOverlay(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_flight, _spin.turns]),
      builder: (context, _) {
        final t = _launch.flying
            ? Curves.easeInOutCubic.transform(_flight.value)
            : 0.0;
        final rect = _launch.flying && _flightStart != null
            ? Rect.lerp(_flightStart, _flightEnd, t)!
            : null;
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            // Opaque while waiting, cross-fading out during the flight.
            // The launch surface is purely visual: it never swallows input.
            IgnorePointer(
              ignoring: true,
              child: Opacity(
                opacity: 1 - t,
                child: ColoredBox(
                  key: LaunchLogoKeys.surface,
                  color: surface,
                  child: rect == null
                      ? Center(
                          child: UpgradeAllLogo(
                            key: LaunchLogoKeys.logo,
                            size: _launchSize,
                            turns: _spin.turns.value,
                          ),
                        )
                      : null,
                ),
              ),
            ),
            if (rect != null)
              Positioned.fromRect(
                rect: rect,
                child: IgnorePointer(
                  child: UpgradeAllLogo(
                    key: LaunchLogoKeys.logo,
                    size: rect.width,
                    turns: _spin.turns.value,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

bool findDescendant(BuildContext context, bool Function(Widget) test) {
  var found = false;
  void visit(Element element) {
    if (found) return;
    if (test(element.widget)) {
      found = true;
      return;
    }
    element.visitChildren(visit);
  }

  context.visitChildElements(visit);
  return found;
}

/// Reports the initial snapshot load completion to the launch overlay.
class InitialLoadReporter extends StatefulWidget {
  const InitialLoadReporter({
    super.key,
    required this.done,
    required this.child,
  });

  final bool done;
  final Widget child;

  @override
  State<InitialLoadReporter> createState() => _InitialLoadReporterState();
}

class _InitialLoadReporterState extends State<InitialLoadReporter> {
  @override
  Widget build(BuildContext context) {
    if (widget.done) {
      final launch = LaunchLogoScope.maybeRead(context);
      if (launch != null && !launch.initialLoadDone) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          launch.markInitialLoadDone();
        });
      }
    }
    return widget.child;
  }
}

/// The Updates page refresh button icon: the UpgradeAll logo, spinning while
/// a refresh is in progress.
class RefreshLogoIcon extends StatefulWidget {
  const RefreshLogoIcon({
    super.key,
    required this.busy,
    this.registerLaunchTarget = true,
  });

  final bool busy;
  final bool registerLaunchTarget;

  @override
  State<RefreshLogoIcon> createState() => _RefreshLogoIconState();
}

class _RefreshLogoIconState extends State<RefreshLogoIcon> {
  LaunchLogoController? _launch;
  int _seenLanding = 0;
  double? _handoffTurns;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final launch = LaunchLogoScope.maybeOf(context);
    if (!identical(launch, _launch)) {
      _launch = launch;
      _seenLanding = launch?.landingSerial ?? 0;
    } else if (launch != null && launch.landingSerial != _seenLanding) {
      _seenLanding = launch.landingSerial;
      _handoffTurns = launch.landedTurns;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hidden = _launch?.hidesRefreshLogo ?? false;
    return SizedBox.square(
      key: widget.registerLaunchTarget ? _launch?.refreshTargetKey : null,
      dimension: 24,
      child: Opacity(
        opacity: hidden ? 0 : 1,
        child: _HandoffSpinLogo(
          key: LaunchLogoKeys.refreshLogo,
          spinning: widget.busy,
          handoffTurns: _handoffTurns,
        ),
      ),
    );
  }
}

/// Like [SpinningUpgradeAllLogo], but can start from a rotation handed over
/// by the launch flight and ease it to rest.
class _HandoffSpinLogo extends StatefulWidget {
  const _HandoffSpinLogo({
    super.key,
    required this.spinning,
    this.handoffTurns,
  });

  final bool spinning;
  final double? handoffTurns;

  @override
  State<_HandoffSpinLogo> createState() => _HandoffSpinLogoState();
}

class _HandoffSpinLogoState extends State<_HandoffSpinLogo>
    with SingleTickerProviderStateMixin {
  late final LogoSpinController _spin = LogoSpinController(vsync: this);
  bool _handoffApplied = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_HandoffSpinLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.handoffTurns != oldWidget.handoffTurns) _handoffApplied = false;
    _sync();
  }

  void _sync() {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final handoff = widget.handoffTurns;
    if (!_handoffApplied && handoff != null) {
      _handoffApplied = true;
      if (!reduce && !widget.spinning && handoff % 1.0 != 0) {
        // Continue from the landed angle, then ease to rest.
        _spin.adoptTurns(handoff);
      }
    }
    _spin.update(spinning: widget.spinning, reduceMotion: reduce);
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _spin.turns,
      builder: (context, _) =>
          UpgradeAllLogo(size: 24, turns: _spin.turns.value),
    );
  }
}
