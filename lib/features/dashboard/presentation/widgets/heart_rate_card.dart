import 'package:flutter/material.dart';

/// Compact heart rate display: large number, zone color, no gauge arc.
/// Fits between Speed and Cadence in cluster; readable and clean.
class HeartRateCard extends StatelessWidget {
  const HeartRateCard({
    super.key,
    required this.bpm,
    this.animate = true,
  });

  final double bpm;
  final bool animate;

  static const double _minBpm = 40;
  static const double _maxBpm = 200;

  Color _zoneColor(double value) {
    if (value <= 0) return Colors.white.withValues(alpha: 0.5);
    if (value < 100) return const Color(0xFF4ADE80); // green
    if (value < 140) return const Color(0xFFFACC15); // yellow
    return const Color(0xFFEF4444); // red
  }

  @override
  Widget build(BuildContext context) {
    final value = bpm.clamp(_minBpm, _maxBpm);
    final color = _zoneColor(value);
    final displayText = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, color: color, size: 22),
              const SizedBox(width: 8),
              Text(
                displayText,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'bpm',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.6),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
