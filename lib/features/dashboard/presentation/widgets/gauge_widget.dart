import 'dart:math' as math;
import 'package:flutter/material.dart';

class GaugeWidget extends StatefulWidget {
  const GaugeWidget({
    super.key,
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.unit,
    this.label,
    this.sweepAngleDegrees = 240,
    this.gradientColors,
    this.majorTickInterval,
    this.minorTicksPerInterval = 5,
    this.animationDuration = const Duration(milliseconds: 500),
    this.valueFontSize,
    this.mirrored = false,
  });

  final double value;
  final double minValue;
  final double maxValue;
  final String unit;
  final String? label;
  final double sweepAngleDegrees;
  final List<Color>? gradientColors;
  final double? majorTickInterval;
  final int minorTicksPerInterval;
  final Duration animationDuration;
  final double? valueFontSize;
  /// When true, arc sweeps the other way (mirror image), for right-side gauge.
  final bool mirrored;

  static double niceInterval(double range, int targetTicks) {
    if (range <= 0) return 10;
    final rough = range / targetTicks;
    if (rough <= 5) return 5;
    if (rough <= 10) return 10;
    if (rough <= 20) return 20;
    if (rough <= 25) return 25;
    if (rough <= 50) return 50;
    return (rough / 100).ceil() * 100.0;
  }

  @override
  State<GaugeWidget> createState() => _GaugeWidgetState();
}

class _GaugeWidgetState extends State<GaugeWidget> {
  double _animatingFrom = 0;

  double _normalizedFor(double val, double min, double max) {
    if (max <= min) return 0;
    return ((val.clamp(min, max) - min) / (max - min));
  }

  @override
  void didUpdateWidget(GaugeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _animatingFrom = _normalizedFor(
          oldWidget.value, oldWidget.minValue, oldWidget.maxValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final normalized = _normalizedFor(
        widget.value, widget.minValue, widget.maxValue);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _animatingFrom, end: normalized),
      duration: widget.animationDuration,
      curve: Curves.easeOutCubic,
      onEnd: () {
        if (mounted) {
          setState(() => _animatingFrom = normalized);
        }
      },
      builder: (context, animValue, child) {
        return CustomPaint(
          painter: _GaugePainter(
            normalizedValue: animValue,
            minValue: widget.minValue,
            maxValue: widget.maxValue,
            unit: widget.unit,
            label: widget.label,
            sweepAngleDegrees: widget.sweepAngleDegrees,
            gradientColors: widget.gradientColors ??
                [
                  const Color(0xFF4ADE80),
                  const Color(0xFF22D3EE),
                ],
            majorTickInterval: widget.majorTickInterval ??
                GaugeWidget.niceInterval(
                    (widget.maxValue - widget.minValue).abs(), 8),
            minorTicksPerInterval: widget.minorTicksPerInterval,
            mirrored: widget.mirrored,
          ),
          child: child,
        );
      },
      child: _GaugeCenterContent(
        value: widget.value,
        minValue: widget.minValue,
        maxValue: widget.maxValue,
        unit: widget.unit,
        fontSize: widget.valueFontSize,
      ),
    );
  }
}

class _GaugeCenterContent extends StatelessWidget {
  const _GaugeCenterContent({
    required this.value,
    required this.minValue,
    required this.maxValue,
    required this.unit,
    this.fontSize,
  });

  final double value;
  final double minValue;
  final double maxValue;
  final String unit;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final displayValue = value.clamp(minValue, maxValue);
    final isInteger = displayValue == displayValue.roundToDouble();
    final text = isInteger
        ? displayValue.round().toString()
        : displayValue.toStringAsFixed(1);
    final size = fontSize ?? 42;
    final unitSize = (fontSize != null) ? size * 0.35 : 14.0;

    return Center(
      child: Padding(
        padding: EdgeInsets.only(bottom: fontSize != null ? 8 : 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: size,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
            SizedBox(height: fontSize != null ? 2 : 4),
            Text(
              unit,
              style: TextStyle(
                fontSize: unitSize,
                color: Colors.white.withValues(alpha: 0.7),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.normalizedValue,
    required this.minValue,
    required this.maxValue,
    required this.unit,
    this.label,
    required this.sweepAngleDegrees,
    required this.gradientColors,
    required this.majorTickInterval,
    required this.minorTicksPerInterval,
    this.mirrored = false,
  });

  final double normalizedValue;
  final double minValue;
  final double maxValue;
  final String unit;
  final String? label;
  final double sweepAngleDegrees;
  final List<Color> gradientColors;
  final double majorTickInterval;
  final int minorTicksPerInterval;
  final bool mirrored;

  static const double _trackWidth = 12;
  static const double _valueArcWidth = 14;
  static const Color _trackColor = Color(0xFF1F2937);

  @override
  void paint(Canvas canvas, Size size) {
    if (mirrored) {
      canvas.save();
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;

    const startAngleDeg = 150.0;
    final sweepRad = sweepAngleDegrees * math.pi / 180;
    final startRad = (startAngleDeg - 90) * math.pi / 180;

    _drawTrack(canvas, center, radius, startRad, sweepRad);
    _drawTickMarks(canvas, center, radius, startRad, sweepRad);
    _drawValueArc(canvas, center, radius, startRad, sweepRad);

    if (mirrored) {
      canvas.restore();
    }

    _drawTickLabels(canvas, size.width, center, radius, startRad, sweepRad);
  }

  void _drawTrack(Canvas canvas, Offset center, double radius, double startRad,
      double sweepRad) {
    final trackPaint = Paint()
      ..color = _trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _trackWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startRad,
      sweepRad,
      false,
      trackPaint,
    );
  }

  void _drawTickMarks(Canvas canvas, Offset center, double radius, double startRad,
      double sweepRad) {
    final range = (maxValue - minValue).abs();
    if (range <= 0) return;

    final majorStep = majorTickInterval;
    final minorStep = majorStep / minorTicksPerInterval;

    final tickPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (var v = minValue; v <= maxValue; v += minorStep) {
      final t = (v - minValue) / range;
      final angle = startRad + t * sweepRad;
      final isMajor = (v - minValue).abs() % majorStep < minorStep * 0.5;
      final tickLength = isMajor ? 10.0 : 5.0;
      final innerR = radius - _trackWidth / 2;
      final outerR = innerR + tickLength;

      final x0 = center.dx + innerR * math.cos(angle);
      final y0 = center.dy + innerR * math.sin(angle);
      final x1 = center.dx + outerR * math.cos(angle);
      final y1 = center.dy + outerR * math.sin(angle);
      canvas.drawLine(Offset(x0, y0), Offset(x1, y1), tickPaint);
    }
  }

  void _drawTickLabels(Canvas canvas, double width, Offset center, double radius,
      double startRad, double sweepRad) {
    final range = (maxValue - minValue).abs();
    if (range <= 0) return;

    final majorStep = majorTickInterval;
    final minorStep = majorStep / minorTicksPerInterval;

    final labelStyle = TextStyle(
      color: Colors.white.withValues(alpha: 0.6),
      fontSize: 11,
      fontWeight: FontWeight.w500,
    );

    final innerR = radius - _trackWidth / 2;
    final labelR = innerR - 14;

    for (var v = minValue; v <= maxValue; v += minorStep) {
      final isMajor = (v - minValue).abs() % majorStep < minorStep * 0.5;
      if (!isMajor) continue;

      final t = (v - minValue) / range;
      final angle = startRad + t * sweepRad;
      var tx = center.dx + labelR * math.cos(angle);
      final ty = center.dy + labelR * math.sin(angle);
      if (mirrored) {
        tx = width - tx;
      }
      final tp = TextPainter(
        text: TextSpan(text: v.round().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(tx - tp.width / 2, ty - tp.height / 2),
      );
    }
  }

  void _drawValueArc(Canvas canvas, Offset center, double radius, double startRad,
      double sweepRad) {
    if (normalizedValue <= 0) return;

    final valueSweep = normalizedValue.clamp(0.0, 1.0) * sweepRad;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: startRad,
      endAngle: startRad + valueSweep,
      colors: gradientColors,
    );
    final valuePaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = _valueArcWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startRad, valueSweep, false, valuePaint);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) {
    return old.normalizedValue != normalizedValue ||
        old.minValue != minValue ||
        old.maxValue != maxValue ||
        old.mirrored != mirrored;
  }
}
