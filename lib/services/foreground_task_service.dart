import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// Top-level callback required by flutter_foreground_task.
/// Must be a top-level (non-closure) function.
@pragma('vm:entry-point')
void startForegroundCallback() {
  FlutterForegroundTask.setTaskHandler(SessionForegroundHandler());
}

/// Handles lifecycle events while the foreground service is running.
class SessionForegroundHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {
    // Periodic tick — no-op; timer lives in the main isolate.
  }

  @override
  Future<void> onDestroy(DateTime timestamp) async {}

  @override
  void onReceiveData(Object data) {}

  @override
  void onNotificationButtonPressed(String id) {}

  @override
  void onNotificationDismissed() {}
}

/// Manages starting and stopping the foreground service.
class ForegroundSessionService {
  ForegroundSessionService._();
  static final ForegroundSessionService instance =
      ForegroundSessionService._();

  bool _running = false;

  /// Call once at app startup to register the service options.
  static void init() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'mantrasession',
        channelName: 'Active Session',
        channelDescription:
            'Keeps your mantra session running when the screen is off',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        // Fire onRepeatEvent every 60 seconds to update notification text
        eventAction: ForegroundTaskEventAction.repeat(60000),
        autoRunOnBoot: false,
        allowWifiLock: false,
      ),
    );
  }

  Future<void> start({
    required String mantraName,
    required int achieved,
    required int target,
  }) async {
    if (_running) {
      await update(mantraName: mantraName, achieved: achieved, target: target);
      return;
    }

    final result = await FlutterForegroundTask.startService(
      serviceId: 256,
      notificationTitle: mantraName,
      notificationText: '$achieved / $target',
      callback: startForegroundCallback,
    );

    _running = result is ServiceRequestSuccess;
  }

  Future<void> update({
    required String mantraName,
    required int achieved,
    required int target,
  }) async {
    if (!_running) return;
    await FlutterForegroundTask.updateService(
      notificationTitle: mantraName,
      notificationText: '$achieved / $target recitations',
    );
  }

  Future<void> stop() async {
    if (!_running) return;
    await FlutterForegroundTask.stopService();
    _running = false;
  }
}
