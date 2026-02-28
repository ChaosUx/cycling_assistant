import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cycling_assistant/core/background/foreground_service_manager.dart';
import 'package:cycling_assistant/features/sensors/providers/sensor_providers.dart';
import 'package:cycling_assistant/features/settings/providers/settings_providers.dart';

/// Listens to connected sensors and run-in-background setting, and starts/stops
/// the foreground service so connections persist when the app is in background.
/// Service is only running when needed; options are tuned for battery.
class ForegroundServiceBinder extends ConsumerStatefulWidget {
  const ForegroundServiceBinder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ForegroundServiceBinder> createState() =>
      _ForegroundServiceBinderState();
}

class _ForegroundServiceBinderState extends ConsumerState<ForegroundServiceBinder> {
  bool _initialUpdateDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      initForegroundTask();
      requestForegroundTaskPermissions();
    });
  }

  void _updateService() {
    final runInBackground = ref.read(runInBackgroundProvider);
    final connected = ref.read(connectedDevicesProvider);

    if (runInBackground && connected.isNotEmpty) {
      startForegroundService(sensorCount: connected.length);
    } else {
      stopForegroundService();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(connectedDevicesProvider, (prev, next) {
      _updateService();
    });
    ref.listen(runInBackgroundProvider, (prev, next) {
      _updateService();
    });
    if (!_initialUpdateDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_initialUpdateDone) {
          _initialUpdateDone = true;
          _updateService();
        }
      });
    }
    return widget.child;
  }
}
