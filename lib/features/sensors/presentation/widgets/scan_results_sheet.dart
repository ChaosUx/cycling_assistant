import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/models/sensor_device.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';
import 'package:cycling_assistant/features/sensors/presentation/widgets/sensor_tile.dart';

class ScanResultsSheet extends ConsumerStatefulWidget {
  const ScanResultsSheet({super.key});

  @override
  ConsumerState<ScanResultsSheet> createState() => _ScanResultsSheetState();
}

class _ScanResultsSheetState extends ConsumerState<ScanResultsSheet> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final btState = ref.read(bluetoothAdapterStateProvider).valueOrNull;
      if (btState == BluetoothAdapterState.on) {
        ref.read(scanResultsProvider.notifier).startScan();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scanResults = ref.watch(scanResultsProvider);
    final isScanning = ref.watch(isScanningProvider);
    final scanning = isScanning.valueOrNull ?? false;
    final adapterState = ref.watch(bluetoothAdapterStateProvider);
    final btOn = adapterState.valueOrNull == BluetoothAdapterState.on;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Text('Scan Results', style: theme.textTheme.titleLarge),
                  const Spacer(),
                  if (!btOn)
                    Chip(
                      avatar: Icon(Icons.bluetooth_disabled,
                          size: 16, color: theme.colorScheme.error),
                      label: const Text('BT Off'),
                    )
                  else if (scanning)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: () {
                        ref.read(scanResultsProvider.notifier).startScan();
                      },
                    ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: !btOn
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.bluetooth_disabled,
                              size: 48,
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.7)),
                          const SizedBox(height: 16),
                          Text(
                            'Bluetooth is turned off.\nEnable it to scan for sensors.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () async {
                              try {
                                await FlutterBluePlus.turnOn();
                              } catch (_) {}
                            },
                            icon: const Icon(Icons.bluetooth),
                            label: const Text('Turn on'),
                          ),
                        ],
                      ),
                    )
                  : scanResults.isEmpty
                      ? Center(
                          child: Text(
                            scanning
                                ? 'Searching for sensors...'
                                : 'No sensors found.\nMake sure your sensors are active.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: scanResults.length,
                          itemBuilder: (context, index) {
                            final sensor = scanResults[index];
                            return SensorTile(
                              sensor: sensor,
                              onConnect: () => _connectSensor(sensor),
                              onDisconnect: () {},
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _connectSensor(SensorDevice sensor) async {
    final connectedNotifier = ref.read(connectedDevicesProvider.notifier);
    await ref.read(scanResultsProvider.notifier).stopScan();
    try {
      await connectedNotifier.connect(sensor);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to connect: $e')),
        );
      }
    }
  }
}
