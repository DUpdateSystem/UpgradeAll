import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Official UpgradeAll brand green.
const Color kUpgradeAllLogoGreen = Color(0xFF11A96A);

/// The official UpgradeAll logo (a refresh ring around a check mark over a
/// 3x3 grid of tiles), drawn from the vector paths of
/// 'app/src/main/res/drawable/ic_launcher_foreground.xml' / 'source/icon.svg'
/// (200x200 artwork), so it stays crisp at any [size].
///
/// The ring is black in the official artwork; on dark surfaces it uses the
/// theme's 'onSurface' color so it stays visible. The tiles keep their
/// official translucent light gray and fade out at icon sizes, where they
/// would read as a checkerboard behind the mark.
class UpgradeAllLogo extends StatelessWidget {
  const UpgradeAllLogo({
    super.key,
    this.size = 24,
    this.turns = 0,
    this.semanticLabel,
  });

  final double size;

  /// Clockwise rotation of the refresh glyph in turns (1.0 == 360 degrees).
  /// The background tiles and the check mark remain stationary.
  final double turns;

  final String? semanticLabel;

  /// The stationary background tiles.
  static const backgroundKey = ValueKey<String>('upgradeall_logo_background');

  /// The refresh ring and arrow, which rotate when [turns] changes.
  static const refreshGlyphKey = ValueKey<String>('upgradeall_logo_refresh');

  /// The stationary center check mark.
  static const checkKey = ValueKey<String>('upgradeall_logo_check');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ring = theme.brightness == Brightness.dark
        ? theme.colorScheme.onSurface
        : const Color(0xFF000000);
    Widget logo = SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: <Widget>[
          CustomPaint(
            key: backgroundKey,
            size: Size.square(size),
            painter: _UpgradeAllLogoPainter(
              ring: ring,
              layer: _LogoLayer.background,
            ),
          ),
          Transform.rotate(
            key: refreshGlyphKey,
            angle: (turns % 1.0) * 2 * math.pi,
            child: CustomPaint(
              size: Size.square(size),
              painter: _UpgradeAllLogoPainter(
                ring: ring,
                layer: _LogoLayer.refresh,
              ),
            ),
          ),
          CustomPaint(
            key: checkKey,
            size: Size.square(size),
            painter: _UpgradeAllLogoPainter(
              ring: ring,
              layer: _LogoLayer.check,
            ),
          ),
        ],
      ),
    );
    if (semanticLabel != null) {
      logo = Semantics(label: semanticLabel, image: true, child: logo);
    }
    return ExcludeSemantics(excluding: semanticLabel == null, child: logo);
  }
}

enum _LogoLayer { background, refresh, check }

class _UpgradeAllLogoPainter extends CustomPainter {
  const _UpgradeAllLogoPainter({required this.ring, required this.layer});

  final Color ring;
  final _LogoLayer layer;

  static const double _art = 200;

  static const double _tilesHiddenBelow = 40;
  static const double _tilesFullFrom = 80;

  static final List<RRect> _tiles = <RRect>[
    for (final y in const <double>[0, 73.53, 147.06])
      for (final x in const <double>[0, 73.91, 147.83])
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, 52.17, 52.94),
          const Radius.circular(1.5),
        ),
  ];

  static final Path _ring = parseSvgPath(
    'M170.24,162.26a87.39,87.39 0,0 0,6.28 -7.12,5.85 5.85 0,0 0,-0.42,-7.7h0'
    'a5.64,5.64 0,0 0,-8.48 0.52,76.19 76.19 0,0 1,-5.43,6.14'
    'a74.93,74.93 0,0 1,-106.7 0.22c-29.25,-29.93 -29.18,-78.43 0.23,-108.26'
    'a74.89,74.89 0,0 1,102.67 -4,0.13 0.13,0 0,1 -0.08,0.23H137.37'
    'a1.47,1.47 0,0 0,-1.46 1.48v8.6a1.46,1.46 0,0 0,1.46 1.47H175.8'
    'a1.46,1.46 0,0 0,1.45 -1.47v-39a1.46,1.46 0,0 0,-1.45 -1.47h-8.48'
    'a1.46,1.46 0,0 0,-1.45 1.47V33.11a0.13,0.13 0,0 1,-0.21 0.09'
    'a86.17,86.17 0,0 0,-118,4.69c-33.77,34.26 -33.91,89.9 -0.45,124.36h0'
    'c0.08,0.08 0.16,0.15 0.23,0.23l0.23,0.24h0A86.2,86.2 0,0 0,170.24 162.26Z',
  );

  static final Path _ringHead = parseSvgPath(
    'M177.25,13.4a1.46,1.46 0,0 0,-1.45 -1.47h-8.48a1.46,1.46 0,0 0,-1.45 1.47'
    'V33.11l-.21.09A86.19,86.19 0,0 0,73.79 19.69a5.84,5.84 0,0 0,-1.63 9.38h0'
    'a5.72,5.72 0,0 0,6.46 1.14,74.82 74.82 0,0 1,79.77,11.88l-.08.23H137.37'
    'a1.47,1.47 0,0 0,-1.46 1.48v8.6a1.46,1.46 0,0 0,1.46 1.47H175.8'
    'a1.46,1.46 0,0 0,1.45 -1.47Z',
  );

  static final Path _check = parseSvgPath(
    'M99.07,134.78a7.9,7.9 0,0 1,-5.66 -2.38l-26.9,-27.29'
    'a8.53,8.53 0,0 1,-1.19 -10.76,7.94 7.94 0,0 1,12.19,-1l21.56,21.88'
    'L141.13,72.5a8.06,8.06 0,1 1,11.62 11.17l-48,48.73'
    'A7.9,7.9 0,0 1,99.07 134.78Z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final scale = side / _art;
    final tileOpacity =
        ((side - _tilesHiddenBelow) / (_tilesFullFrom - _tilesHiddenBelow))
            .clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(
      (size.width - _art * scale) / 2,
      (size.height - _art * scale) / 2,
    );
    canvas.scale(scale);
    switch (layer) {
      case _LogoLayer.background:
        final tilePaint = Paint()
          ..color = const Color(0xFFE6E6E6).withValues(alpha: 0.35 * tileOpacity);
        for (final tile in _tiles) {
          canvas.drawRRect(tile, tilePaint);
        }
      case _LogoLayer.refresh:
        canvas.drawPath(_ring, Paint()..color = ring);
        canvas.drawPath(_ringHead, Paint()..color = kUpgradeAllLogoGreen);
      case _LogoLayer.check:
        canvas.drawPath(_check, Paint()..color = kUpgradeAllLogoGreen);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_UpgradeAllLogoPainter oldDelegate) =>
      oldDelegate.ring != ring || oldDelegate.layer != layer;
}

/// Minimal SVG path parser supporting the commands used by the official logo
/// (M/L/H/V/C/A/Z, absolute and relative).
@visibleForTesting
Path parseSvgPath(String data) {
  final path = Path();
  final tokens = RegExp(
    r'[MmLlHhVvCcAaZz]|[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?',
  ).allMatches(data).map((m) => m.group(0)!).toList();
  var i = 0;
  var cx = 0.0;
  var cy = 0.0;
  var sx = 0.0;
  var sy = 0.0;
  String? command;
  double number() => double.parse(tokens[i++]);
  bool isCommand(String t) => RegExp(r'^[A-Za-z]$').hasMatch(t);

  while (i < tokens.length) {
    if (isCommand(tokens[i])) {
      command = tokens[i++];
    } else if (command == 'M') {
      command = 'L';
    } else if (command == 'm') {
      command = 'l';
    }
    final cmd = command!;
    final relative = cmd == cmd.toLowerCase();
    final ox = relative ? cx : 0.0;
    final oy = relative ? cy : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        cx = number() + ox;
        cy = number() + oy;
        sx = cx;
        sy = cy;
        path.moveTo(cx, cy);
      case 'L':
        cx = number() + ox;
        cy = number() + oy;
        path.lineTo(cx, cy);
      case 'H':
        cx = number() + ox;
        path.lineTo(cx, cy);
      case 'V':
        cy = number() + oy;
        path.lineTo(cx, cy);
      case 'C':
        final x1 = number() + ox;
        final y1 = number() + oy;
        final x2 = number() + ox;
        final y2 = number() + oy;
        cx = number() + ox;
        cy = number() + oy;
        path.cubicTo(x1, y1, x2, y2, cx, cy);
      case 'A':
        final rx = number();
        final ry = number();
        final rotation = number();
        final largeArc = number() != 0;
        final sweep = number() != 0;
        cx = number() + ox;
        cy = number() + oy;
        path.arcToPoint(
          Offset(cx, cy),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: largeArc,
          clockwise: sweep,
        );
      case 'Z':
        path.close();
        cx = sx;
        cy = sy;
      default:
        throw FormatException('Unsupported SVG path command: $cmd');
    }
  }
  return path;
}

/// Drives a logo rotation that runs only while [spinning] is true.
///
/// When spinning stops, the rotation eases forward to the next upright
/// resting angle (a whole turn) and the [AnimationController] is stopped, so
/// nothing keeps scheduling frames while idle. With reduced motion
/// ([MediaQueryData.disableAnimations]) the logo never rotates.
class LogoSpinController {
  LogoSpinController({required TickerProvider vsync})
    : _controller = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 1200),
      );

  final AnimationController _controller;
  bool _spinning = false;
  bool _reduceMotion = false;
  bool _disposed = false;

  Animation<double> get turns => _controller;
  bool get isAnimating => _controller.isAnimating;

  void update({required bool spinning, required bool reduceMotion}) {
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _spinning = false;
      if (_controller.isAnimating) _controller.stop();
      if (_controller.value != 0) _controller.value = 0;
      return;
    }
    if (spinning) {
      if (!_spinning || !_controller.isAnimating) {
        _spinning = true;
        _controller.repeat();
      }
      return;
    }
    if (_spinning) {
      _spinning = false;
      _settle();
    }
  }

  /// Continues from [turns] (e.g. handed over by the launch flight); if the
  /// logo is idle afterwards it eases on to its upright resting angle.
  void adoptTurns(double turns) {
    if (_reduceMotion || _disposed) return;
    _controller.stop();
    _controller.value = turns % 1.0;
    _spinning = true;
  }

  void _settle() {
    final value = _controller.value;
    _controller.stop();
    if (value == 0) return;
    final remaining = 1.0 - value;
    _controller
        .animateTo(
          1.0,
          duration: Duration(milliseconds: (150 + 450 * remaining).round()),
          curve: Curves.easeOutCubic,
        )
        .whenCompleteOrCancel(() {
          if (_disposed || _spinning || _reduceMotion) return;
          if (!_controller.isAnimating) _controller.value = 0;
        });
  }

  void dispose() {
    _disposed = true;
    _controller.dispose();
  }
}

/// [UpgradeAllLogo] that spins while [spinning] is true and eases back to its
/// upright resting angle when it stops.
class SpinningUpgradeAllLogo extends StatefulWidget {
  const SpinningUpgradeAllLogo({
    super.key,
    required this.spinning,
    this.size = 24,
  });

  final bool spinning;
  final double size;

  @override
  State<SpinningUpgradeAllLogo> createState() => _SpinningUpgradeAllLogoState();
}

class _SpinningUpgradeAllLogoState extends State<SpinningUpgradeAllLogo>
    with SingleTickerProviderStateMixin {
  late final LogoSpinController _spin = LogoSpinController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(SpinningUpgradeAllLogo oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    _spin.update(
      spinning: widget.spinning,
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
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
          UpgradeAllLogo(size: widget.size, turns: _spin.turns.value),
    );
  }
}
