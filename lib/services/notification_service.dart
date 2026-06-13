import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Wraps flutter_local_notifications for MantraCount.
///
/// Two notification types:
///  - **Completion** (one-shot): "Session Complete 🙏"
///  - **Progress** (updateable): shown while a foreground session is running
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _completionId = 1;
  static const int _progressId = 2;

  static const String _channelId = 'mantracount_session';
  static const String _channelName = 'Session Notifications';
  static const String _channelDesc =
      'Notifications for MantraCount session progress and completion';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialised = false;

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> initialise() async {
    if (_initialised) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    // Create notification channel (Android 8+)
    const androidChannel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDesc,
      importance: Importance.high,
      playSound: false,
      enableVibration: false,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);

    _initialised = true;
  }

  // ── Completion notification ───────────────────────────────────────────────

  Future<void> showCompletion({
    required String mantraName,
    required int count,
  }) async {
    await initialise();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.high,
      priority: Priority.high,
      playSound: false,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    await _plugin.show(
      _completionId,
      'Session Complete 🙏',
      '$count recitations of "$mantraName" — Jai Shree Ram!',
      const NotificationDetails(android: androidDetails),
    );
  }

  // ── Progress notification (live session ticker) ───────────────────────────

  Future<void> showProgress({
    required String mantraName,
    required int achieved,
    required int target,
  }) async {
    await initialise();

    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.low,
      priority: Priority.low,
      playSound: false,
      enableVibration: false,
      ongoing: true,
      showProgress: true,
      maxProgress: target,
      progress: achieved,
      icon: '@mipmap/ic_launcher',
    );

    await _plugin.show(
      _progressId,
      mantraName,
      '$achieved / $target recitations',
      NotificationDetails(android: androidDetails),
    );
  }

  // ── Cancel ────────────────────────────────────────────────────────────────

  Future<void> cancelProgress() async => _plugin.cancel(_progressId);
  Future<void> cancelAll() async => _plugin.cancelAll();
}
