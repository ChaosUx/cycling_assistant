import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';

/// Runs auto-connect on startup and schedules reconnect when signal is lost.
class AutoConnectBinder extends ConsumerStatefulWidget {
  const AutoConnectBinder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AutoConnectBinder> createState() => _AutoConnectBinderState();
}

class _AutoConnectBinderState extends ConsumerState<AutoConnectBinder> {
  StreamSubscription<String>? _disconnectSub;
  final _reconnectingIds = <String>{};
  bool _startupDone = false;

  @override
  void initState() {
    super.initState();
  }

  void _runOnce(WidgetRef ref) {
    if (_startupDone) return;
    _startupDone = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(seconds: 2), () async {
        if (!mounted) return;
        final ids = await ref.read(savedSensorIdsProvider.future);
        final repo = ref.read(sensorRepositoryProvider);
        for (final id in ids) {
          if (!mounted) return;
          await repo.tryReconnectDevice(id);
        }
      });
    });
    final repo = ref.read(sensorRepositoryProvider);
    _disconnectSub?.cancel();
    _disconnectSub = repo.onDisconnectedBySignalLost.listen((deviceId) {
      _onDisconnectedBySignalLost(ref, deviceId);
    });
  }

  Future<void> _onDisconnectedBySignalLost(WidgetRef ref, String deviceId) async {
    final ids = await ref.read(savedSensorIdsProvider.future);
    if (!ids.contains(deviceId)) return;
    if (_reconnectingIds.contains(deviceId)) return;
    _reconnectingIds.add(deviceId);
    await Future<void>.delayed(const Duration(seconds: 7));
    _reconnectingIds.remove(deviceId);
    if (!mounted) return;
    await ref.read(sensorRepositoryProvider).tryReconnectDevice(deviceId);
  }

  @override
  void dispose() {
    _disconnectSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _runOnce(ref);
    return widget.child;
  }
}
