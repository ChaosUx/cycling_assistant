import 'package:flutter/material.dart';
import 'package:cycling_assistant/core/ble/sensor_type.dart';
import 'package:cycling_assistant/core/models/sensor_device.dart';

class SensorTile extends StatelessWidget {
  const SensorTile({
    super.key,
    required this.sensor,
    required this.onConnect,
    required this.onDisconnect,
  });

  final SensorDevice sensor;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isConnected =
        sensor.connectionState == SensorConnectionState.connected;
    final isLoading =
        sensor.connectionState == SensorConnectionState.connecting ||
            sensor.connectionState == SensorConnectionState.disconnecting;

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isConnected
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            _leadingIcon,
            color: isConnected
                ? theme.colorScheme.onPrimaryContainer
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
        title: Text(
          sensor.name,
          style: theme.textTheme.titleSmall,
        ),
        subtitle: Text(
          '${sensor.sensorTypes.map((t) => t.label).join(', ')} • ${sensor.rssi} dBm',
          style: theme.textTheme.bodySmall,
        ),
        trailing: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : FilledButton.tonal(
                onPressed: isConnected ? onDisconnect : onConnect,
                child: Text(isConnected ? 'Disconnect' : 'Connect'),
              ),
      ),
    );
  }

  IconData get _leadingIcon {
    if (sensor.sensorTypes.contains(SensorType.heartRate)) {
      return Icons.favorite;
    }
    if (sensor.sensorTypes.contains(SensorType.cadence)) {
      return Icons.rotate_right;
    }
    return Icons.speed;
  }
}
