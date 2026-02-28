import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/features/dashboard/providers/dashboard_providers.dart';

class HeartRateChart extends ConsumerWidget {
  const HeartRateChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(heartRateHistoryProvider);
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, size: 20, color: Colors.red.shade400),
                const SizedBox(width: 8),
                Text(
                  'Heart Rate History',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (history.isNotEmpty)
                  Text(
                    '${history.last.bpm} bpm',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.red.shade400,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              child: history.length < 2
                  ? Center(
                      child: Text(
                        'Waiting for heart rate data...',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    )
                  : CustomPaint(
                      size: const Size(double.infinity, 140),
                      painter: _HrChartPainter(
                        readings: history,
                        lineColor: Colors.red.shade400,
                        fillColor: Colors.red.shade400.withValues(alpha: 0.12),
                        gridColor: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.4),
                        labelColor: theme.colorScheme.onSurfaceVariant
                            .withValues(alpha: 0.6),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HrChartPainter extends CustomPainter {
  _HrChartPainter({
    required this.readings,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.labelColor,
  });

  final List<HrReading> readings;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color labelColor;

  static const double _leftPadding = 36;
  static const double _rightPadding = 20;
  static const double _bottomPadding = 20;

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.length < 2) return;

    final chartWidth = size.width - _leftPadding - _rightPadding;
    final chartHeight = size.height - _bottomPadding;

    final bpmValues = readings.map((r) => r.bpm);
    final rawMin = bpmValues.reduce(math.min);
    final rawMax = bpmValues.reduce(math.max);

    final minBpm = (rawMin - 5).clamp(30, 250);
    final maxBpm = rawMax + 5;
    final bpmRange = (maxBpm - minBpm).toDouble();

    _drawGrid(canvas, size, chartWidth, chartHeight, minBpm, maxBpm);

    final chartLeft = _leftPadding;
    final points = <Offset>[];
    for (var i = 0; i < readings.length; i++) {
      final x = chartLeft + (i / (readings.length - 1)) * chartWidth;
      final y = chartHeight -
          ((readings[i].bpm - minBpm) / bpmRange) * chartHeight;
      points.add(Offset(x, y));
    }

    // Gradient fill under the curve
    final fillPath = Path()..moveTo(points.first.dx, chartHeight);
    for (final p in points) {
      fillPath.lineTo(p.dx, p.dy);
    }
    fillPath
      ..lineTo(points.last.dx, chartHeight)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillColor, fillColor.withValues(alpha: 0)],
      ).createShader(Rect.fromLTWH(chartLeft, 0, chartWidth, chartHeight));
    canvas.drawPath(fillPath, fillPaint);

    // Smooth line
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final prev = points[i - 1];
      final curr = points[i];
      final cpx = (prev.dx + curr.dx) / 2;
      linePath.cubicTo(cpx, prev.dy, cpx, curr.dy, curr.dx, curr.dy);
    }
    canvas.drawPath(linePath, linePaint);

    // Current value dot
    final dotPaint = Paint()..color = lineColor;
    canvas.drawCircle(points.last, 4, dotPaint);
    final dotGlow = Paint()
      ..color = lineColor.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(points.last, 6, dotGlow);
  }

  void _drawGrid(Canvas canvas, Size size, double chartWidth,
      double chartHeight, int minBpm, int maxBpm) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.5;

    final chartLeft = _leftPadding;
    final chartRight = size.width - _rightPadding;

    final range = maxBpm - minBpm;
    final step = _niceStep(range.toDouble(), 4);
    final firstLine = (minBpm / step).ceil() * step;

    final labelStyle = TextStyle(
      color: labelColor,
      fontSize: 10,
      fontWeight: FontWeight.w500,
    );

    for (var bpm = firstLine; bpm <= maxBpm; bpm += step) {
      final y =
          chartHeight - ((bpm - minBpm) / (maxBpm - minBpm)) * chartHeight;
      canvas.drawLine(
        Offset(chartLeft, y),
        Offset(chartRight, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(text: '$bpm', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(chartLeft - tp.width - 6, y - tp.height / 2));
    }
  }

  int _niceStep(double range, int targetLines) {
    final rough = range / targetLines;
    if (rough <= 5) return 5;
    if (rough <= 10) return 10;
    if (rough <= 20) return 20;
    if (rough <= 25) return 25;
    return (rough / 10).ceil() * 10;
  }

  @override
  bool shouldRepaint(covariant _HrChartPainter oldDelegate) {
    return oldDelegate.readings.length != readings.length ||
        (readings.isNotEmpty &&
            oldDelegate.readings.isNotEmpty &&
            oldDelegate.readings.last.bpm != readings.last.bpm);
  }
}
