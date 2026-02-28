import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/ble/sensor_type.dart';
import 'package:cycling_assistant/features/dashboard/providers/dashboard_providers.dart';
import 'package:cycling_assistant/features/dashboard/presentation/widgets/metric_card.dart';
import 'package:cycling_assistant/features/dashboard/presentation/widgets/heart_rate_chart.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final data = ref.watch(sensorDataProvider);
    final connectedDevices = ref.watch(connectedDevicesProvider);
    final hasConnections = connectedDevices.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          if (hasConnections)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Chip(
                avatar: Icon(
                  Icons.bluetooth_connected,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                label: Text('${connectedDevices.length} connected'),
              ),
            ),
        ],
      ),
      body: !hasConnections
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.sensors_off,
                      size: 80,
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No sensors connected',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Go to the Sensors tab to connect\nyour Bluetooth devices.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                MetricCard(
                  label: SensorType.speed.label,
                  value: data.speedKmh?.toStringAsFixed(1) ?? '--',
                  unit: SensorType.speed.unit,
                  icon: SensorType.speed.icon,
                ),
                const SizedBox(height: 12),
                MetricCard(
                  label: SensorType.cadence.label,
                  value: data.cadenceRpm?.toString() ?? '--',
                  unit: SensorType.cadence.unit,
                  icon: SensorType.cadence.icon,
                ),
                const SizedBox(height: 12),
                MetricCard(
                  label: SensorType.heartRate.label,
                  value: data.heartRateBpm?.toString() ?? '--',
                  unit: SensorType.heartRate.unit,
                  icon: SensorType.heartRate.icon,
                  iconColor: Colors.red,
                ),
                const SizedBox(height: 12),
                const HeartRateChart(),
              ],
            ),
    );
  }
}
