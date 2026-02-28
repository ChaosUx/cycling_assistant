import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';
import 'package:cycling_assistant/features/sensors/presentation/widgets/sensor_tile.dart';
import 'package:cycling_assistant/features/sensors/presentation/widgets/scan_results_sheet.dart';

class SensorsPage extends ConsumerWidget {
  const SensorsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final connectedDevices = ref.watch(connectedDevicesProvider);
    final adapterState = ref.watch(bluetoothAdapterStateProvider);
    final btOn =
        adapterState.valueOrNull == BluetoothAdapterState.on;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensors'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(
              btOn ? Icons.bluetooth : Icons.bluetooth_disabled,
              color: btOn
                  ? theme.colorScheme.primary
                  : theme.colorScheme.error,
            ),
          ),
        ],
      ),
      body: !btOn
          ? _BluetoothOffBody(theme: theme)
          : connectedDevices.isEmpty
              ? _NoSensorsBody(theme: theme)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: connectedDevices.length,
                  itemBuilder: (context, index) {
                    final sensor = connectedDevices[index];
                    return SensorTile(
                      sensor: sensor,
                      onConnect: () {},
                      onDisconnect: () {
                        ref
                            .read(connectedDevicesProvider.notifier)
                            .disconnect(sensor.id);
                      },
                    );
                  },
                ),
      floatingActionButton: btOn
          ? FloatingActionButton.extended(
              onPressed: () => _showScanSheet(context),
              icon: const Icon(Icons.bluetooth_searching),
              label: const Text('Scan'),
            )
          : null,
    );
  }

  void _showScanSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const ScanResultsSheet(),
    );
  }
}

class _BluetoothOffBody extends StatelessWidget {
  const _BluetoothOffBody({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bluetooth_disabled,
              size: 80,
              color: theme.colorScheme.error.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 24),
            Text(
              'Bluetooth is off',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Turn on Bluetooth in your device settings\nto scan for sensors.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () async {
                try {
                  await FlutterBluePlus.turnOn();
                } catch (_) {}
              },
              icon: const Icon(Icons.bluetooth),
              label: const Text('Turn on Bluetooth'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoSensorsBody extends StatelessWidget {
  const _NoSensorsBody({required this.theme});
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bluetooth_searching,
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
              'Tap the scan button to find nearby\nBluetooth sensors.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
