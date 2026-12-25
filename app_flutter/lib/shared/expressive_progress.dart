import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import 'package_display.dart';

/// User-facing visual lifecycle state inspired by the latest Google Play
/// preparing / downloading / installing progression.
enum TaskVisualPhase {
  queued,
  preparing,
  downloading,
  verifying,
  installing,
  waitingUser,
  paused,
  completed,
  failed,
  canceled,
}

/// Maps a [RuntimeTaskSnapshot] (and optional local pre-submit phase) to its
/// Google Play–style [TaskVisualPhase].
TaskVisualPhase resolveTaskVisualPhase(
  RuntimeTaskSnapshot? task, {
  bool checkingLocally = false,
  bool failedLocally = false,
}) {
  if (task == null) {
    if (failedLocally) return TaskVisualPhase.failed;
    return checkingLocally ? TaskVisualPhase.preparing : TaskVisualPhase.queued;
  }

  final status = task.status.toLowerCase();
  final category = task.phase.category.toLowerCase();

  switch (status) {
    case 'completed':
    case 'succeeded':
      return TaskVisualPhase.completed;
    case 'failed':
      return TaskVisualPhase.failed;
    case 'canceled':
    case 'cancelled':
      return TaskVisualPhase.canceled;
    case 'paused':
      return TaskVisualPhase.paused;
    case 'queued':
      return TaskVisualPhase.queued;
  }

  switch (category) {
    case 'queued':
    case 'pending':
      return TaskVisualPhase.queued;
    case 'prepare':
    case 'preparing':
    case 'connecting':
      return TaskVisualPhase.preparing;
    case 'verify':
    case 'verifying':
      return TaskVisualPhase.verifying;
    case 'install':
    case 'installing':
      return TaskVisualPhase.installing;
    case 'waiting_user':
      return TaskVisualPhase.waitingUser;
    case 'download':
    case 'downloading':
      final normalized = normalizeTaskProgress(task.progress);
      if (normalized == null || normalized.isIndeterminate) {
        return TaskVisualPhase.preparing;
      }
      return TaskVisualPhase.downloading;
    default:
      return TaskVisualPhase.preparing;
  }
}

bool isTaskVisualPhaseIndeterminate(TaskVisualPhase phase) => switch (phase) {
  TaskVisualPhase.queued ||
  TaskVisualPhase.preparing ||
  TaskVisualPhase.verifying ||
  TaskVisualPhase.installing => true,
  _ => false,
};

bool isTaskVisualPhaseActive(TaskVisualPhase phase) => switch (phase) {
  TaskVisualPhase.queued ||
  TaskVisualPhase.preparing ||
  TaskVisualPhase.downloading ||
  TaskVisualPhase.verifying ||
  TaskVisualPhase.installing ||
  TaskVisualPhase.waitingUser ||
  TaskVisualPhase.paused => true,
  TaskVisualPhase.completed ||
  TaskVisualPhase.failed ||
  TaskVisualPhase.canceled => false,
};

String taskVisualPhaseLabel(TaskVisualPhase phase, AppLocalizations l10n) =>
    switch (phase) {
      TaskVisualPhase.queued => l10n.pending,
      TaskVisualPhase.preparing => l10n.preparing,
      TaskVisualPhase.downloading => l10n.downloading,
      TaskVisualPhase.verifying => l10n.verifying,
      TaskVisualPhase.installing => l10n.installing,
      TaskVisualPhase.waitingUser => l10n.waitingUser,
      TaskVisualPhase.paused => l10n.paused,
      TaskVisualPhase.completed => l10n.done,
      TaskVisualPhase.failed => l10n.failed,
      TaskVisualPhase.canceled => l10n.cancelled,
    };

/// Material 3 Expressive wavy circular progress indicator with rounded caps,
/// track gap, and Google Play–style indeterminate preparing rotation.
///
/// Honors [MediaQuery.maybeDisableAnimationsOf] and [TickerMode.of].
class ExpressiveCircularProgress extends StatefulWidget {
  const ExpressiveCircularProgress({
    super.key,
    required this.value,
    this.size = 48,
    this.strokeWidth = 3.5,
    this.waveAmplitude,
    this.wavelength = 16,
    this.trackGap = 4,
    this.color,
    this.trackColor,
    this.animate = true,
    this.child,
  });

  /// Fraction in `[0.0, 1.0]`, or `null` for indeterminate preparing state.
  final double? value;
  final double size;
  final double strokeWidth;

  /// Radial wave amplitude in logical pixels. Defaults to a crisp size-scaled
  /// amplitude (zeroed when disabled or paused).
  final double? waveAmplitude;

  /// Approximate arc wavelength of one sine crest in logical pixels.
  final double wavelength;

  /// Gap separating active arc ends from the inactive track ring.
  final double trackGap;

  final Color? color;
  final Color? trackColor;

  /// Whether wave travel / indeterminate rotation should animate.
  final bool animate;

  /// Optional centered content (e.g. a slightly shrunk app icon).
  final Widget? child;

  @override
  State<ExpressiveCircularProgress> createState() =>
      _ExpressiveCircularProgressState();
}

class _ExpressiveCircularProgressState extends State<ExpressiveCircularProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool _shouldAnimate(BuildContext context) {
    if (!widget.animate) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return false;
    if (widget.value != null && widget.value! >= 1.0) return false;
    return true;
  }

  void _syncAnimation() {
    if (_shouldAnimate(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      if (_controller.isAnimating) _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ExpressiveCircularProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = widget.color ?? scheme.primary;
    final trackColor =
        widget.trackColor ?? scheme.secondaryContainer.withValues(alpha: 0.72);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final effectiveAmplitude =
        widget.waveAmplitude ??
        (widget.size <= 32 ? 1.2 : (widget.size >= 60 ? 2.1 : 1.7));

    return SizedBox.square(
      dimension: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => CustomPaint(
                size: Size.square(widget.size),
                painter: _ExpressiveCircularPainter(
                  value: widget.value?.clamp(0.0, 1.0),
                  animationPhase: _controller.value,
                  strokeWidth: widget.strokeWidth,
                  waveAmplitude: (widget.animate && !reducedMotion)
                      ? effectiveAmplitude
                      : 0,
                  wavelength: widget.wavelength,
                  trackGap: widget.trackGap,
                  color: activeColor,
                  trackColor: trackColor,
                ),
              ),
            ),
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

class _ExpressiveCircularPainter extends CustomPainter {
  const _ExpressiveCircularPainter({
    required this.value,
    required this.animationPhase,
    required this.strokeWidth,
    required this.waveAmplitude,
    required this.wavelength,
    required this.trackGap,
    required this.color,
    required this.trackColor,
  });

  final double? value;
  final double animationPhase;
  final double strokeWidth;
  final double waveAmplitude;
  final double wavelength;
  final double trackGap;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.max(
      1.0,
      (math.min(size.width, size.height) - strokeWidth) / 2 - waveAmplitude,
    );
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final gapAngle = (trackGap + strokeWidth) / radius;
    final twoPi = math.pi * 2;
    final v = value;

    if (v == null) {
      // Google Play–style M3E indeterminate preparing ring: rotating arc with
      // subtle breathing sweep length and soft secondary track.
      final breathe = 0.5 + 0.5 * math.sin(animationPhase * twoPi);
      final sweep = math.pi * (0.42 + 0.52 * breathe);
      final start = -math.pi / 2 + animationPhase * twoPi;

      if (twoPi - sweep > gapAngle * 2) {
        canvas.drawArc(
          rect,
          start + sweep + gapAngle,
          twoPi - sweep - gapAngle * 2,
          false,
          trackPaint,
        );
      }

      _drawWavyArc(
        canvas: canvas,
        center: center,
        radius: radius,
        startAngle: start,
        sweepAngle: sweep,
        amplitude: waveAmplitude * 0.6,
        phaseShift: animationPhase * twoPi * 2,
        paint: activePaint,
      );
      return;
    }

    // Determinate wavy circular progress arc (M3E spec: wave amplitude ramps
    // down smoothly near 0% and 100%).
    final startAngle = -math.pi / 2;
    final activeSweep = (v * twoPi).clamp(0.0, twoPi);

    if (v <= 0.001) {
      canvas.drawArc(rect, 0, twoPi, false, trackPaint);
      return;
    }

    if (v < 0.995 && (twoPi - activeSweep) > gapAngle * 2) {
      canvas.drawArc(
        rect,
        startAngle + activeSweep + gapAngle,
        twoPi - activeSweep - gapAngle * 2,
        false,
        trackPaint,
      );
    }

    final edgeRamp = math.min(
      (v / 0.1).clamp(0.0, 1.0),
      ((1.0 - v) / 0.1).clamp(0.0, 1.0),
    );
    _drawWavyArc(
      canvas: canvas,
      center: center,
      radius: radius,
      startAngle: startAngle,
      sweepAngle: activeSweep,
      amplitude: waveAmplitude * edgeRamp,
      phaseShift: animationPhase * twoPi * 2,
      paint: activePaint,
    );
  }

  void _drawWavyArc({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double startAngle,
    required double sweepAngle,
    required double amplitude,
    required double phaseShift,
    required Paint paint,
  }) {
    if (sweepAngle <= 0.001) return;
    if (amplitude <= 0.05) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
      return;
    }

    final arcLength = radius * sweepAngle;
    final cycles = math.max(1.0, (2 * math.pi * radius) / wavelength).round();
    final segments = math.max(24, (arcLength / 2.2).ceil()).clamp(24, 240);
    final path = Path();

    for (var i = 0; i <= segments; i++) {
      final t = i / segments;
      final angle = startAngle + sweepAngle * t;
      // Smooth envelope at ends so rounded caps meet the track cleanly.
      final envelope = math.sin(t * math.pi).clamp(0.0, 1.0);
      final r =
          radius + amplitude * envelope * math.sin(angle * cycles - phaseShift);
      final point = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ExpressiveCircularPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.animationPhase != animationPhase ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.waveAmplitude != waveAmplitude ||
      oldDelegate.wavelength != wavelength ||
      oldDelegate.trackGap != trackGap ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}

/// Material 3 Expressive wavy linear progress indicator with rounded caps,
/// track gap, and end stop indicator dot.
class ExpressiveLinearProgress extends StatefulWidget {
  const ExpressiveLinearProgress({
    super.key,
    required this.value,
    this.height = 10,
    this.strokeWidth = 4,
    this.waveAmplitude = 2.2,
    this.wavelength = 24,
    this.trackGap = 6,
    this.color,
    this.trackColor,
    this.animate = true,
  });

  /// Fraction in `[0.0, 1.0]`, or `null` for indeterminate preparing state.
  final double? value;
  final double height;
  final double strokeWidth;
  final double waveAmplitude;
  final double wavelength;
  final double trackGap;
  final Color? color;
  final Color? trackColor;
  final bool animate;

  @override
  State<ExpressiveLinearProgress> createState() =>
      _ExpressiveLinearProgressState();
}

class _ExpressiveLinearProgressState extends State<ExpressiveLinearProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  bool _shouldAnimate(BuildContext context) {
    if (!widget.animate) return false;
    if (!TickerMode.valuesOf(context).enabled) return false;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return false;
    if (widget.value != null && widget.value! >= 1.0) return false;
    return true;
  }

  void _syncAnimation() {
    if (_shouldAnimate(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      if (_controller.isAnimating) _controller.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(ExpressiveLinearProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = widget.color ?? scheme.primary;
    final trackColor =
        widget.trackColor ?? scheme.secondaryContainer.withValues(alpha: 0.72);
    final reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return Semantics(
      value: widget.value == null
          ? null
          : '${(widget.value!.clamp(0.0, 1.0) * 100).round()}%',
      child: SizedBox(
        width: double.infinity,
        height: widget.height,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _ExpressiveLinearPainter(
                value: widget.value?.clamp(0.0, 1.0),
                animationPhase: _controller.value,
                strokeWidth: widget.strokeWidth,
                waveAmplitude: (widget.animate && !reducedMotion)
                    ? widget.waveAmplitude
                    : 0,
                wavelength: widget.wavelength,
                trackGap: widget.trackGap,
                color: activeColor,
                trackColor: trackColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpressiveLinearPainter extends CustomPainter {
  const _ExpressiveLinearPainter({
    required this.value,
    required this.animationPhase,
    required this.strokeWidth,
    required this.waveAmplitude,
    required this.wavelength,
    required this.trackGap,
    required this.color,
    required this.trackColor,
  });

  final double? value;
  final double animationPhase;
  final double strokeWidth;
  final double waveAmplitude;
  final double wavelength;
  final double trackGap;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final halfStroke = strokeWidth / 2;
    final maxX = math.max(halfStroke, size.width - halfStroke);
    final usableWidth = math.max(0.0, maxX - halfStroke);
    if (usableWidth <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final v = value;
    if (v == null) {
      // M3E indeterminate linear sweep.
      canvas.drawLine(Offset(halfStroke, y), Offset(maxX, y), trackPaint);
      final segWidth = usableWidth * 0.34;
      final travel = usableWidth + segWidth;
      final head = halfStroke + travel * animationPhase;
      final segStart = (head - segWidth).clamp(halfStroke, maxX);
      final segEnd = head.clamp(halfStroke, maxX);
      if (segEnd - segStart > 1) {
        _drawWavyLine(
          canvas: canvas,
          startX: segStart,
          endX: segEnd,
          centerY: y,
          amplitude: waveAmplitude * 0.55,
          phaseShift: animationPhase * math.pi * 4,
          paint: activePaint,
        );
      }
      return;
    }

    final activeEnd = halfStroke + usableWidth * v;
    final trackStart = activeEnd + trackGap + strokeWidth * 0.5;
    if (v < 0.995 && trackStart < maxX) {
      canvas.drawLine(Offset(trackStart, y), Offset(maxX, y), trackPaint);
    }

    // M3E stop indicator dot at trailing edge of the track.
    if (v < 0.985) {
      canvas.drawCircle(
        Offset(maxX, y),
        strokeWidth * 0.42,
        Paint()
          ..color = color
          ..isAntiAlias = true,
      );
    }

    if (v <= 0.001) return;

    final edgeRamp = math.min(
      (v / 0.08).clamp(0.0, 1.0),
      ((1.0 - v) / 0.08).clamp(0.0, 1.0),
    );
    _drawWavyLine(
      canvas: canvas,
      startX: halfStroke,
      endX: activeEnd,
      centerY: y,
      amplitude: waveAmplitude * edgeRamp,
      phaseShift: animationPhase * math.pi * 2,
      paint: activePaint,
    );
  }

  void _drawWavyLine({
    required Canvas canvas,
    required double startX,
    required double endX,
    required double centerY,
    required double amplitude,
    required double phaseShift,
    required Paint paint,
  }) {
    final width = endX - startX;
    if (width <= 0.5) return;
    if (amplitude <= 0.05) {
      canvas.drawLine(Offset(startX, centerY), Offset(endX, centerY), paint);
      return;
    }

    final steps = math.max(16, (width / 2.2).ceil()).clamp(16, 260);
    final k = (math.pi * 2) / wavelength;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = startX + width * t;
      final env = math.sin(t * math.pi).clamp(0.0, 1.0);
      final y = centerY + amplitude * env * math.sin(x * k - phaseShift);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ExpressiveLinearPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.animationPhase != animationPhase ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.waveAmplitude != waveAmplitude ||
      oldDelegate.wavelength != wavelength ||
      oldDelegate.trackGap != trackGap ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}

/// Google Play–style app icon wrapper that shrinks the icon slightly inside an
/// expressive progress ring while queued, preparing, downloading, verifying,
/// installing, or paused.
class PlayStoreAvatarProgress extends StatelessWidget {
  const PlayStoreAvatarProgress({
    super.key,
    required this.child,
    required this.size,
    required this.phase,
    this.progress,
    this.strokeWidth,
  });

  final Widget child;
  final double size;
  final TaskVisualPhase? phase;

  /// Determinate progress fraction in `[0.0, 1.0]`. Ignored for indeterminate
  /// phases such as preparing / queued / verifying / installing.
  final double? progress;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    final activePhase = phase;
    if (activePhase == null || !isTaskVisualPhaseActive(activePhase)) {
      return SizedBox.square(
        dimension: size,
        child: Center(child: child),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final isQueued = activePhase == TaskVisualPhase.queued;
    final isPaused = activePhase == TaskVisualPhase.paused;
    final isWaiting = activePhase == TaskVisualPhase.waitingUser;
    final isIndeterminate = isTaskVisualPhaseIndeterminate(activePhase);
    final ringValue = isIndeterminate ? null : progress?.clamp(0.0, 1.0);
    final color = isPaused || isQueued
        ? scheme.outline.withValues(alpha: isQueued ? 0.55 : 1.0)
        : isWaiting
        ? scheme.tertiary
        : scheme.primary;
    final trackColor = isPaused || isQueued
        ? scheme.surfaceContainerHighest
        : isWaiting
        ? scheme.tertiaryContainer
        : scheme.secondaryContainer.withValues(alpha: 0.72);
    final effectiveStroke = strokeWidth ?? (size >= 56 ? 3.8 : 3.0);
    final innerScale = size >= 56 ? 0.68 : 0.66;

    return ExpressiveCircularProgress(
      value: ringValue,
      size: size,
      strokeWidth: effectiveStroke,
      color: color,
      trackColor: trackColor,
      animate: !isQueued && !isPaused && !isWaiting,
      child: Transform.scale(
        scale: innerScale,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * 0.24),
          child: child,
        ),
      ),
    );
  }
}
