import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/mantra.dart';
import '../data/models/session.dart';
import '../data/repositories/session_repository.dart';
import '../services/notification_service.dart';
import '../services/foreground_task_service.dart';
import 'preferences_provider.dart';

/// Provides the SessionRepository singleton
final sessionRepositoryProvider = Provider<SessionRepository>(
  (ref) => SessionRepository(),
);

/// Active session state notifier
final activeSessionProvider =
    StateNotifierProvider<ActiveSessionNotifier, ActiveSession?>(
  (ref) => ActiveSessionNotifier(ref),
);

class ActiveSessionNotifier extends StateNotifier<ActiveSession?> {
  ActiveSessionNotifier(this._ref) : super(null);

  final Ref _ref;
  Timer? _timer;
  Timer? _progressNotifTimer;
  SessionRepository get _repo => _ref.read(sessionRepositoryProvider);

  Future<void> startSession(Mantra mantra) async {
    _timer?.cancel();

    final sessionId = await _repo.createSession(
      mantraId: mantra.id,
      targetCount: mantra.targetCount,
    );

    state = ActiveSession(
      sessionId: sessionId,
      mantra: mantra,
      targetCount: mantra.targetCount,
      achievedCount: 0,
      status: SessionStatus.active,
      startedAt: DateTime.now(),
      elapsedSeconds: 0,
    );

    _startTimer();
    _startForegroundService(mantra.name, 0, mantra.targetCount);
  }

  void incrementCount() {
    final current = state;
    if (current == null || current.status != SessionStatus.active) return;

    final prefs = _ref.read(preferencesProvider).value;
    if (prefs?.hapticsEnabled ?? true) {
      HapticFeedback.lightImpact();
    }

    final next = current.copyWith(achievedCount: current.achievedCount + 1);
    state = next;

    // Update the foreground service notification text
    final mantra = current.mantra as Mantra;
    ForegroundSessionService.instance.update(
      mantraName: mantra.name,
      achieved: next.achievedCount,
      target: next.targetCount,
    );
  }

  void pauseSession() {
    _timer?.cancel();
    _progressNotifTimer?.cancel();
    final current = state;
    if (current == null) return;
    state = current.copyWith(
      status: SessionStatus.paused,
      pausedAt: DateTime.now(),
    );
  }

  void resumeSession() {
    final current = state;
    if (current == null) return;
    state = current.copyWith(status: SessionStatus.active);
    _startTimer();
  }

  Future<Session?> endSession() async {
    _timer?.cancel();
    _progressNotifTimer?.cancel();
    final current = state;
    if (current == null) return null;

    final isCompleted = current.achievedCount >= current.targetCount;

    await _repo.finalizeSession(
      sessionId: current.sessionId,
      achievedCount: current.achievedCount,
      isCompleted: isCompleted,
      durationSeconds: current.elapsedSeconds,
    );

    // Show completion notification (fires even if app is backgrounded)
    if (isCompleted) {
      final mantra = current.mantra as Mantra;
      await NotificationService.instance.showCompletion(
        mantraName: mantra.name,
        count: current.achievedCount,
      );
    }

    // Stop foreground service
    await ForegroundSessionService.instance.stop();
    await NotificationService.instance.cancelProgress();

    final mantra = current.mantra as Mantra;
    final saved = Session(
      id: current.sessionId,
      mantraId: mantra.id,
      mantraName: mantra.name,
      startedAt: current.startedAt,
      endedAt: DateTime.now(),
      targetCount: current.targetCount,
      achievedCount: current.achievedCount,
      isCompleted: isCompleted,
      durationSeconds: current.elapsedSeconds,
    );

    state = null;
    return saved;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final current = state;
      if (current != null && current.status == SessionStatus.active) {
        state = current.copyWith(elapsedSeconds: current.elapsedSeconds + 1);
      }
    });

    // Update progress notification every 30 s to avoid battery drain
    _progressNotifTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) {
        final s = state;
        if (s == null) return;
        final mantra = s.mantra as Mantra;
        NotificationService.instance.showProgress(
          mantraName: mantra.name,
          achieved: s.achievedCount,
          target: s.targetCount,
        );
      },
    );
  }

  Future<void> _startForegroundService(
    String name,
    int achieved,
    int target,
  ) async {
    await ForegroundSessionService.instance.start(
      mantraName: name,
      achieved: achieved,
      target: target,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressNotifTimer?.cancel();
    super.dispose();
  }
}
