import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/voice_service.dart';
import '../services/match_service.dart';
import '../services/audio_service.dart';
import 'session_provider.dart';
import 'preferences_provider.dart';

// ── Match service provider ─────────────────────────────────────────────────────

final matchServiceProvider = Provider<MatchService>((ref) {
  final prefs = ref.watch(preferencesProvider).value;
  return MatchService(
    threshold: prefs?.matchThreshold ?? 0.80,
    cooldownMs: 1500,
  );
});

// ── Voice service provider ─────────────────────────────────────────────────────

final voiceServiceProvider = Provider<VoiceService>((ref) {
  final matcher = ref.watch(matchServiceProvider);
  final service = VoiceService(matchService: matcher);
  ref.onDispose(service.dispose);
  return service;
});

// ── Voice controller ──────────────────────────────────────────────────────────

final voiceControllerProvider =
    StateNotifierProvider<VoiceController, VoiceState>(
  (ref) => VoiceController(ref),
);

/// State exposed to the UI.
class VoiceState {
  const VoiceState({
    this.status = VoiceStatus.uninitialized,
    this.lastTranscript = '',
    this.lastScore = 0.0,
    this.isManualOnly = false,
    this.errorMessage,
  });

  final VoiceStatus status;
  final String lastTranscript;
  final double lastScore;
  final bool isManualOnly; // true when mic permission denied
  final String? errorMessage;

  bool get isListening => status == VoiceStatus.listening;

  VoiceState copyWith({
    VoiceStatus? status,
    String? lastTranscript,
    double? lastScore,
    bool? isManualOnly,
    String? errorMessage,
  }) {
    return VoiceState(
      status: status ?? this.status,
      lastTranscript: lastTranscript ?? this.lastTranscript,
      lastScore: lastScore ?? this.lastScore,
      isManualOnly: isManualOnly ?? this.isManualOnly,
      errorMessage: errorMessage,
    );
  }
}

class VoiceController extends StateNotifier<VoiceState> {
  VoiceController(this._ref) : super(const VoiceState());

  final Ref _ref;
  StreamSubscription<VoiceStatus>? _statusSub;
  StreamSubscription<RecognitionEvent>? _eventSub;

  VoiceService get _voice => _ref.read(voiceServiceProvider);

  /// Initialise, set the mantra target, and start listening.
  Future<void> startForMantra(String mantraText, double? threshold) async {
    // threshold is configured at MatchService construction time via
    // matchServiceProvider watching preferencesProvider — no extra action needed.
    _voice.setTarget(mantraText);

    // Subscribe to streams
    _statusSub?.cancel();
    _eventSub?.cancel();

    _statusSub = _voice.statusStream.listen(_onStatus);
    _eventSub = _voice.eventStream.listen(_onEvent);

    final ok = await _voice.initialise();
    if (!ok) {
      state = state.copyWith(
        status: VoiceStatus.permissionDenied,
        isManualOnly: true,
      );
      return;
    }

    await _voice.startListening();
  }

  /// Pause voice recognition (call when session is paused).
  Future<void> pause() async {
    await _voice.pause();
  }

  /// Resume voice recognition (call when session is resumed).
  Future<void> resume() async {
    await _voice.resume();
  }

  /// Stop voice recognition (call when session ends).
  Future<void> stop() async {
    _statusSub?.cancel();
    _eventSub?.cancel();
    await _voice.stopListening();
  }

  void _onStatus(VoiceStatus status) {
    String? error;
    bool manualOnly = state.isManualOnly;

    if (status == VoiceStatus.permissionDenied ||
        status == VoiceStatus.unavailable) {
      manualOnly = true;
      error = status == VoiceStatus.permissionDenied
          ? 'Microphone permission denied. Using manual count mode.'
          : 'Speech recognition unavailable on this device.';
    }

    state = state.copyWith(
      status: status,
      isManualOnly: manualOnly,
      errorMessage: error,
    );
  }

  void _onEvent(RecognitionEvent event) {
    state = state.copyWith(
      lastTranscript: event.transcript,
      lastScore: event.matchResult.score,
    );

    if (event.matchResult.isMatch) {
      // Increment the session count
      _ref.read(activeSessionProvider.notifier).incrementCount();
      // Check if session is now complete
      _checkCompletion();
    }
  }

  Future<void> _checkCompletion() async {
    final session = _ref.read(activeSessionProvider);
    if (session == null) return;

    if (session.achievedCount >= session.targetCount) {
      await stop();

      final prefs = _ref.read(preferencesProvider).value;
      if (prefs == null) return;

      // Play completion sound 3 times with 900ms gap between each
      // and fire a haptic pulse in sync with each sound
      const repeatCount = 3;
      const gapMs = 900;

      for (int i = 0; i < repeatCount; i++) {
        if (prefs.hapticsEnabled) {
          HapticFeedback.heavyImpact();
        }
        if (i == 0) {
          // Start audio on first iteration (AudioService handles all repeats)
          AudioService.instance.playCompletion(
            prefs.completionSound,
            repeatCount: repeatCount,
            gapMs: gapMs,
          ); // intentionally not awaited — runs in background
        }
        if (i < repeatCount - 1) {
          await Future<void>.delayed(const Duration(milliseconds: gapMs));
        }
      }
    }
  }

  @override
  void dispose() {
    _statusSub?.cancel();
    _eventSub?.cancel();
    super.dispose();
  }
}
