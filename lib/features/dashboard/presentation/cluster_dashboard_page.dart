import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/ble/sensor_type.dart';
import 'package:cycling_assistant/core/models/sensor_data.dart';
import 'package:cycling_assistant/core/models/sensor_device.dart';
import 'package:cycling_assistant/features/dashboard/providers/dashboard_providers.dart';
import 'package:cycling_assistant/features/dashboard/presentation/widgets/gauge_widget.dart';
import 'package:cycling_assistant/features/dashboard/presentation/widgets/heart_rate_card.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';

/// Cluster-style dashboard: dark theme, semicircular gauges for speed/cadence,
/// mini gauge for HR. Responsive layout (landscape: side-by-side, portrait: stacked).
class ClusterDashboardPage extends ConsumerWidget {
  const ClusterDashboardPage({super.key});

  static const Color _clusterBackground = Color(0xFF0D1117);

  static const _displayTypes = [
    SensorType.speed,
    SensorType.cadence,
    SensorType.heartRate,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(sensorDataProvider);
    final connectedDevices = ref.watch(connectedDevicesProvider);
    final hasConnections = connectedDevices.isNotEmpty;
    final connectedTypes = connectedDevices
        .where((d) => d.connectionState == SensorConnectionState.connected)
        .expand((d) => d.sensorTypes)
        .toSet();
    final orientation = MediaQuery.of(context).orientation;

    return Container(
      color: _clusterBackground,
      child: SafeArea(
        child: !hasConnections
            ? _buildNoSensors(context)
            : orientation == Orientation.landscape
                ? _buildLandscape(context, data, connectedTypes)
                : _buildPortrait(context, data, connectedTypes),
      ),
    );
  }

  Widget _buildSensorStatusIcons(Set<SensorType> connectedTypes) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final type in _displayTypes) ...[
          Icon(
            type.icon,
            size: 18,
            color: connectedTypes.contains(type)
                ? const Color(0xFF4ADE80)
                : Colors.white.withValues(alpha: 0.35),
          ),
          if (type != _displayTypes.last) const SizedBox(width: 16),
        ],
      ],
    );
  }

  Widget _buildNoSensors(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.sensors_off,
              size: 64,
              color: Colors.white.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              'No sensors connected',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Connect sensors in the Sensors tab',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscape(
      BuildContext context, SensorData data, Set<SensorType> connectedTypes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideWidth = constraints.maxWidth * 0.38;
        final centerWidth = constraints.maxWidth * 0.24;
        final height = constraints.maxHeight;

        return Row(
          children: [
            SizedBox(
              width: sideWidth,
              height: height,
              child: GaugeWidget(
                value: data.speedKmh ?? 0,
                minValue: 0,
                maxValue: 60,
                unit: 'km/h',
                sweepAngleDegrees: 240,
                majorTickInterval: 20,
                gradientColors: const [
                  Color(0xFF4ADE80),
                  Color(0xFF22D3EE),
                ],
              ),
            ),
            SizedBox(
              width: centerWidth,
              height: height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSensorStatusIcons(connectedTypes),
                  const SizedBox(height: 12),
                  Text(
                    'HEART RATE',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 10,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  HeartRateCard(
                    bpm: (data.heartRateBpm ?? 0).toDouble(),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: sideWidth,
              height: height,
              child: GaugeWidget(
                value: (data.cadenceRpm ?? 0).toDouble(),
                minValue: 0,
                maxValue: 120,
                unit: 'rpm',
                sweepAngleDegrees: 240,
                majorTickInterval: 30,
                mirrored: true,
                gradientColors: const [
                  Color(0xFF4ADE80),
                  Color(0xFF22D3EE),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPortrait(
      BuildContext context, SensorData data, Set<SensorType> connectedTypes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final gaugeHeight = (h * 0.32).clamp(160.0, 220.0);

        return SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 12),
                child: _buildSensorStatusIcons(connectedTypes),
              ),
              SizedBox(
                width: w,
                height: gaugeHeight,
                child: GaugeWidget(
                  value: data.speedKmh ?? 0,
                  minValue: 0,
                  maxValue: 60,
                  unit: 'km/h',
                  sweepAngleDegrees: 240,
                  majorTickInterval: 20,
                  gradientColors: const [
                    Color(0xFF4ADE80),
                    Color(0xFF22D3EE),
                  ],
                ),
              ),
              SizedBox(
                width: w,
                height: gaugeHeight,
                child: GaugeWidget(
                  value: (data.cadenceRpm ?? 0).toDouble(),
                  minValue: 0,
                  maxValue: 120,
                  unit: 'rpm',
                  sweepAngleDegrees: 240,
                  majorTickInterval: 30,
                  mirrored: true,
                  gradientColors: const [
                    Color(0xFF4ADE80),
                    Color(0xFF22D3EE),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'HEART RATE',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 10,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    HeartRateCard(
                      bpm: (data.heartRateBpm ?? 0).toDouble(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
