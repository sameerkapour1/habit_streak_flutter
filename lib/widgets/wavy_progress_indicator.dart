import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Material 3 Expressive circular progress indicator with a flowing sinusoidal
/// active arc, rounded caps, and a clean track gap.
///
/// The wave amplitude smoothly flattens to 0 near 0% and 100%, matching Google's
/// M3 Expressive specification.
class WavyCircularProgressIndicator extends StatefulWidget {
  const WavyCircularProgressIndicator({
    super.key,
    required this.value,
    this.size = 112,
    this.strokeWidth = 8,
    this.amplitude = 3.2,
    this.wavelength = 24,
    this.gap = 6,
    this.color,
    this.trackColor,
    this.animateWave = true,
  });

  final double value;
  final double size;
  final double strokeWidth;
  final double amplitude;
  final double wavelength;
  final double gap;
  final Color? color;
  final Color? trackColor;
  final bool animateWave;

  @override
  State<WavyCircularProgressIndicator> createState() =>
      _WavyCircularProgressIndicatorState();
}

class _WavyCircularProgressIndicatorState
    extends State<WavyCircularProgressIndicator>
    with TickerProviderStateMixin {
  late final AnimationController _phaseController;
  late final AnimationController _valueController;
  double _fromValue = 0;

  @override
  void initState() {
    super.initState();
    _fromValue = widget.value.clamp(0.0, 1.0);
    _phaseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _valueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
      value: 1.0,
    );
    _syncWaveAnimation();
  }

  @override
  void didUpdateWidget(WavyCircularProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldTarget = oldWidget.value.clamp(0.0, 1.0);
    final newTarget = widget.value.clamp(0.0, 1.0);
    if ((newTarget - oldTarget).abs() > 0.001) {
      _fromValue = _currentValue();
      _valueController.forward(from: 0.0);
    }
    _syncWaveAnimation();
  }

  void _syncWaveAnimation() {
    final target = widget.value.clamp(0.0, 1.0);
    final shouldWave = widget.animateWave && target > 0.02 && target < 0.98;
    if (shouldWave) {
      if (!_phaseController.isAnimating) {
        _phaseController.repeat();
      }
    } else {
      if (_phaseController.isAnimating) {
        _phaseController.stop();
      }
    }
  }

  double _currentValue() {
    final curved = Curves.easeOutCubic.transform(_valueController.value);
    final target = widget.value.clamp(0.0, 1.0);
    return _fromValue + (target - _fromValue) * curved;
  }

  @override
  void dispose() {
    _phaseController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activeColor = widget.color ?? scheme.primary;
    final inactiveColor = widget.trackColor ?? scheme.surfaceContainerHighest;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_phaseController, _valueController]),
        builder: (context, _) {
          return CustomPaint(
            painter: _WavyCircularPainter(
              progress: _currentValue(),
              phase: _phaseController.value * math.pi * 2,
              strokeWidth: widget.strokeWidth,
              maxAmplitude: widget.amplitude,
              wavelength: widget.wavelength,
              gap: widget.gap,
              activeColor: activeColor,
              trackColor: inactiveColor,
            ),
          );
        },
      ),
    );
  }
}

class _WavyCircularPainter extends CustomPainter {
  _WavyCircularPainter({
    required this.progress,
    required this.phase,
    required this.strokeWidth,
    required this.maxAmplitude,
    required this.wavelength,
    required this.gap,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double phase;
  final double strokeWidth;
  final double maxAmplitude;
  final double wavelength;
  final double gap;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        (math.min(size.width, size.height) - strokeWidth) / 2 - maxAmplitude;
    if (radius <= 0) return;

    const startAngle = -math.pi / 2;
    const fullSweep = math.pi * 2;
    final clamped = progress.clamp(0.0, 1.0);
    final activeSweep = clamped * fullSweep;
    final circumference = fullSweep * radius;
    final gapAngle = (gap + strokeWidth) / radius;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw inactive track with M3 Expressive gaps around active arc.
    if (clamped <= 0.005) {
      canvas.drawCircle(center, radius, trackPaint);
      return;
    }

    if (clamped < 0.995) {
      final trackStart = startAngle + activeSweep + gapAngle * 0.7;
      final trackSweep = fullSweep - activeSweep - gapAngle * 1.4;
      if (trackSweep > 0.02) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius),
          trackStart,
          trackSweep,
          false,
          trackPaint,
        );
      }
    }

    // Fade wave amplitude out cleanly near 0% and 100%.
    final edgeFade =
        math.min(1.0, math.min(clamped / 0.12, (1.0 - clamped) / 0.10));
    final effectiveAmp = maxAmplitude * edgeFade;

    if (effectiveAmp < 0.15) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        activeSweep,
        false,
        activePaint,
      );
      return;
    }

    final waveCount = math.max(6.0, (circumference / wavelength).roundToDouble());
    final steps = math.max(24, (activeSweep / fullSweep * 140).ceil());
    final path = Path();

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final angle = startAngle + activeSweep * t;
      // Taper ends slightly so caps align cleanly with the track.
      final capTaper = math.sin(t * math.pi).clamp(0.0, 1.0);
      final localAmp = effectiveAmp * math.pow(capTaper, 0.35);
      final r = radius + math.sin(waveCount * angle - phase) * localAmp;
      final point = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(path, activePaint);
  }

  @override
  bool shouldRepaint(_WavyCircularPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Material 3 Expressive horizontal wavy progress bar with track gap and stop dot.
class WavyLinearProgressIndicator extends StatefulWidget {
  const WavyLinearProgressIndicator({
    super.key,
    required this.value,
    this.height = 12,
    this.strokeWidth = 5,
    this.amplitude = 2.4,
    this.wavelength = 22,
    this.gap = 5,
    this.color,
    this.trackColor,
    this.animateWave = true,
  });

  final double value;
  final double height;
  final double strokeWidth;
  final double amplitude;
  final double wavelength;
  final double gap;
  final Color? color;
  final Color? trackColor;
  final bool animateWave;

  @override
  State<WavyLinearProgressIndicator> createState() =>
      _WavyLinearProgressIndicatorState();
}

class _WavyLinearProgressIndicatorState
    extends State<WavyLinearProgressIndicator> with TickerProviderStateMixin {
  late final AnimationController _phaseController;
  late final AnimationController _valueController;
  double _fromValue = 0;

  @override
  void initState() {
    super.initState();
    _fromValue = widget.value.clamp(0.0, 1.0);
    _phaseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _valueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
    _syncWave();
  }

  @override
  void didUpdateWidget(WavyLinearProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.value - oldWidget.value).abs() > 0.001) {
      _fromValue = _currentValue();
      _valueController.forward(from: 0.0);
    }
    _syncWave();
  }

  void _syncWave() {
    final target = widget.value.clamp(0.0, 1.0);
    if (widget.animateWave && target > 0.02 && target < 0.98) {
      if (!_phaseController.isAnimating) _phaseController.repeat();
    } else if (_phaseController.isAnimating) {
      _phaseController.stop();
    }
  }

  double _currentValue() {
    final t = Curves.easeOutCubic.transform(_valueController.value);
    final target = widget.value.clamp(0.0, 1.0);
    return _fromValue + (target - _fromValue) * t;
  }

  @override
  void dispose() {
    _phaseController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = widget.color ?? scheme.primary;
    final track = widget.trackColor ?? scheme.surfaceContainerHighest;

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: Listenable.merge([_phaseController, _valueController]),
        builder: (context, _) {
          return CustomPaint(
            painter: _WavyLinearPainter(
              progress: _currentValue(),
              phase: _phaseController.value * math.pi * 2,
              strokeWidth: widget.strokeWidth,
              maxAmplitude: widget.amplitude,
              wavelength: widget.wavelength,
              gap: widget.gap,
              activeColor: active,
              trackColor: track,
            ),
          );
        },
      ),
    );
  }
}

class _WavyLinearPainter extends CustomPainter {
  _WavyLinearPainter({
    required this.progress,
    required this.phase,
    required this.strokeWidth,
    required this.maxAmplitude,
    required this.wavelength,
    required this.gap,
    required this.activeColor,
    required this.trackColor,
  });

  final double progress;
  final double phase;
  final double strokeWidth;
  final double maxAmplitude;
  final double wavelength;
  final double gap;
  final Color activeColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final pad = strokeWidth / 2;
    final usableWidth = math.max(0.0, size.width - strokeWidth);
    final clamped = progress.clamp(0.0, 1.0);
    final activeEndX = pad + usableWidth * clamped;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Inactive track + stop indicator dot.
    final trackStartX =
        clamped <= 0.005 ? pad : math.min(size.width - pad, activeEndX + gap + strokeWidth * 0.6);
    if (trackStartX < size.width - pad && clamped < 0.995) {
      canvas.drawLine(
        Offset(trackStartX, cy),
        Offset(size.width - pad, cy),
        trackPaint,
      );
      canvas.drawCircle(
        Offset(size.width - pad, cy),
        strokeWidth * 0.42,
        Paint()..color = activeColor,
      );
    }

    if (clamped <= 0.005) return;

    final edgeFade =
        math.min(1.0, math.min(clamped / 0.14, (1.0 - clamped) / 0.12));
    final amp = maxAmplitude * edgeFade;

    if (amp < 0.15) {
      canvas.drawLine(Offset(pad, cy), Offset(activeEndX, cy), activePaint);
      return;
    }

    final length = activeEndX - pad;
    final steps = math.max(10, (length / 2.5).ceil());
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = pad + length * t;
      final y = cy + math.sin((x / wavelength) * math.pi * 2 - phase) * amp;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, activePaint);
  }

  @override
  bool shouldRepaint(_WavyLinearPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.phase != phase ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor;
  }
}
