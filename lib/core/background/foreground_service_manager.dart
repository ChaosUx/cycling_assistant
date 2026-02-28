import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:cycling_assistant/core/background/foreground_task_handler.dart';

/// Battery-friendly options: no wake lock, no wifi lock, no auto-run on boot,
/// long event interval so the task rarely runs.
void initForegroundTask() {
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'cycling_assistant_foreground',
      channelName: 'Cycling Assistant',
      channelDescription:
          'Keeps sensor connections active when the app is in background.',
      onlyAlertOnce: true,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.repeat(120000), // 2 min, minimal wake-ups
      autoRunOnBoot: false,
      autoRunOnMyPackageReplaced: false,
      allowWakeLock: false,
      allowWifiLock: false,
    ),
  );
}

/// Request notification permission (Android 13+). Skip battery optimization
/// request to avoid aggressive prompts and save battery by default.
Future<void> requestForegroundTaskPermissions() async {
  if (!Platform.isAndroid) return;
  final permission = await FlutterForegroundTask.checkNotificationPermission();
  if (permission != NotificationPermission.granted) {
    await FlutterForegroundTask.requestNotificationPermission();
  }
}

/// Start foreground service with connectedDevice type. Stops when app is
/// removed from recents (stopWithTask="true" in manifest).
Future<ServiceRequestResult> startForegroundService({
  required int sensorCount,
}) async {
  final title = 'Cycling Assistant';
  final text = sensorCount == 1
      ? '1 sensor connected'
      : '$sensorCount sensors connected';

  if (await FlutterForegroundTask.isRunningService) {
    return FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: text,
    );
  }

  return FlutterForegroundTask.startService(
    serviceId: 256,
    notificationTitle: title,
    notificationText: text,
    notificationIcon: null,
    notificationButtons: null,
    notificationInitialRoute: '/',
    callback: startForegroundTaskCallback,
    serviceTypes: [ForegroundServiceTypes.connectedDevice],
  );
}

Future<ServiceRequestResult> stopForegroundService() {
  return FlutterForegroundTask.stopService();
}
