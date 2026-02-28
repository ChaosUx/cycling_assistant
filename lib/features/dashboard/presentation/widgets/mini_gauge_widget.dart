import 'package:flutter/material.dart';
import 'package:cycling_assistant/features/dashboard/presentation/widgets/gauge_widget.dart';

/// Compact gauge for heart rate: smaller size, 40–200 bpm range, green→yellow→red gradient.
class MiniGaugeWidget extends StatelessWidget {
  const MiniGaugeWidget({
    super.key,
    required this.value,
    this.animationDuration = const Duration(milliseconds: 400),
  });

  final double value;
  final Duration animationDuration;

  static const double minBpm = 40;
  static const double maxBpm = 200;

  static const List<Color> _hrGradient = [
    Color(0xFF4ADE80), // green
    Color(0xFFFACC15), // yellow
    Color(0xFFEF4444), // red
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 100,
      child: GaugeWidget(
        value: value,
        minValue: minBpm,
        maxValue: maxBpm,
        unit: 'bpm',
        sweepAngleDegrees: 180,
        gradientColors: _hrGradient,
        majorTickInterval: 40,
        minorTicksPerInterval: 4,
        animationDuration: animationDuration,
        valueFontSize: 22,
      ),
    );
  }
}
