import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Top-level callback required by flutter_foreground_task.
@pragma('vm:entry-point')
void startForegroundTaskCallback() {
  FlutterForegroundTask.setTaskHandler(CyclingForegroundTaskHandler());
}

/// Minimal task handler for battery efficiency: no work in onRepeatEvent,
/// no wake lock, long interval. Only keeps the process alive so BLE connections persist.
class CyclingForegroundTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    // No work; service is only for keeping process alive.
  }

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Intentionally empty: avoid waking device or updating notification.
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onReceiveData(Object data) {}

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationPressed() {}

  @override
  void onNotificationDismissed() {}
}
