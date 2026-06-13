import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'match_service.dart';

/// Status of the VoiceService.
enum VoiceStatus {
  /// Not yet initialised (before first call to [initialise])
  uninitialized,
  /// Ready to listen but not currently active
  idle,
  /// Actively listening and processing audio
  listening,
  /// Recognition paused (session paused)
  paused,
  /// Microphone permission denied
  permissionDenied,
  /// STT engine unavailable on this device
  unavailable,
  /// An error occurred (see [lastError])
  error,
}

/// Partial recognition event emitted on each SpeechToText result.
class RecognitionEvent {
  const RecognitionEvent({
    required this.transcript,
    required this.matchResult,
    required this.isFinal,
  });

  final String transcript;
  final MatchResult matchResult;
  final bool isFinal;
}

/// Wraps the `speech_to_text` plugin with:
///  - a stream of [RecognitionEvent]s
///  - integration with [MatchService] (match detection + cooldown)
///  - continuous listening via auto-restart
///
/// **Engine:** Android SpeechRecognizer (offline, using device language model)
/// for v1. Can be replaced by Vosk in v2 by swapping this class.
class VoiceService {
  VoiceService({required MatchService matchService})
      : _matcher = matchService;

  final SpeechToText _stt = SpeechToText();
  final MatchService _matcher;

  final _statusController = StreamController<VoiceStatus>.broadcast();
  final _eventController = StreamController<RecognitionEvent>.broadcast();

  VoiceStatus _status = VoiceStatus.uninitialized;
  String? _lastError;
  bool _shouldListen = false;

  /// Guard flag — prevents overlapping listen() calls that cause
  /// ERROR_RECOGNIZER_BUSY on Android.
  bool _isRestarting = false;

  /// Timestamp of the last listen() call — used to debounce the
  /// 'notListening' status Android fires immediately after listen() starts
  /// while the engine pipeline is still warming up.
  DateTime? _lastListenStart;

  /// Consecutive error count — used for exponential back-off delays.
  int _consecutiveErrors = 0;

  // ── Public streams ─────────────────────────────────────────────────────────

  Stream<VoiceStatus> get statusStream => _statusController.stream;
  Stream<RecognitionEvent> get eventStream => _eventController.stream;

  VoiceStatus get status => _status;
  String? get lastError => _lastError;

  bool get isListening => _status == VoiceStatus.listening;
  bool get isAvailable =>
      _status != VoiceStatus.unavailable &&
      _status != VoiceStatus.permissionDenied &&
      _status != VoiceStatus.uninitialized;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  /// Initialise the STT engine. Returns true on success.
  Future<bool> initialise() async {
    if (_status != VoiceStatus.uninitialized && _status != VoiceStatus.error) {
      return _status != VoiceStatus.unavailable &&
          _status != VoiceStatus.permissionDenied;
    }

    final available = await _stt.initialize(
      onError: _onError,
      onStatus: _onSttStatus,
      debugLogging: false,
    );

    if (!available) {
      _setStatus(VoiceStatus.unavailable);
      return false;
    }

    _setStatus(VoiceStatus.idle);
    return true;
  }

  void setTarget(String mantraText) => _matcher.setTarget(mantraText);

  /// Start continuous listening.
  Future<void> startListening() async {
    if (_status == VoiceStatus.uninitialized) {
      final ok = await initialise();
      if (!ok) return;
    }
    if (_status == VoiceStatus.unavailable ||
        _status == VoiceStatus.permissionDenied) return;

    _shouldListen = true;
    _consecutiveErrors = 0;
    _matcher.resetCooldown();
    await _startListeningCycle();
  }

  /// Stop listening completely.
  Future<void> stopListening() async {
    _shouldListen = false;
    _isRestarting = false;
    if (_stt.isListening) await _stt.stop();
    _setStatus(VoiceStatus.idle);
  }

  /// Pause — keeps session state, stops audio.
  Future<void> pause() async {
    _shouldListen = false;
    _isRestarting = false;
    if (_stt.isListening) await _stt.stop();
    _setStatus(VoiceStatus.paused);
  }

  /// Resume from paused state.
  Future<void> resume() async {
    if (_status != VoiceStatus.paused && _status != VoiceStatus.idle) return;
    _matcher.resetCooldown();
    _shouldListen = true;
    _consecutiveErrors = 0;
    await _startListeningCycle();
  }

  Future<void> dispose() async {
    _shouldListen = false;
    _isRestarting = false;
    await _stt.stop();
    await _statusController.close();
    await _eventController.close();
  }

  // ── Private ────────────────────────────────────────────────────────────────

  Future<void> _startListeningCycle() async {
    if (!_shouldListen) return;

    // ── GUARD: block concurrent calls ─────────────────────────────────────
    // Without this, a rapid 'notListening' + error combo triggers two
    // concurrent listen() calls → ERROR_RECOGNIZER_BUSY → infinite loop.
    if (_isRestarting) return;
    if (_stt.isListening) return;

    _isRestarting = true;
    try {
      _setStatus(VoiceStatus.listening);
      _lastListenStart = DateTime.now();

      await _stt.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(
          listenFor: const Duration(seconds: 30),
          // Increased from 3 s → 5 s: mantra recitation has natural pauses
          // between words; 3 s caused premature finalisation mid-sentence.
          pauseFor: const Duration(seconds: 5),
          partialResults: true,
          localeId: 'hi_IN',
          cancelOnError: false,
          listenMode: ListenMode.dictation,
        ),
      );
    } finally {
      _isRestarting = false;
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    final transcript = result.recognizedWords.trim();
    if (transcript.isEmpty) return;

    _consecutiveErrors = 0; // successful recognition resets back-off

    final matchResult = _matcher.evaluate(transcript);
    _eventController.add(RecognitionEvent(
      transcript: transcript,
      matchResult: matchResult,
      isFinal: result.finalResult,
    ));

    if (result.finalResult && _shouldListen) {
      Future.delayed(const Duration(milliseconds: 200), _startListeningCycle);
    }
  }

  void _onError(SpeechRecognitionError error) {
    _lastError = '${error.errorMsg} (permanent: ${error.permanent})';

    // ── Classify errors as transient or fatal ─────────────────────────────
    //
    // Android SpeechRecognizer error strings (from SDK source):
    //   error_network_timeout, error_network, error_audio,
    //   error_server, error_client, error_speech_timeout,
    //   error_no_match, error_recognizer_busy, error_insufficient_permissions
    //
    // Errors that should ALWAYS retry (even if plugin marks permanent=true):
    final msg = error.errorMsg.toLowerCase();
    final isAlwaysTransient = msg.contains('busy') ||    // engine occupied
        msg.contains('client') ||                        // plugin glitch
        msg.contains('timeout') ||                       // silence timeout
        msg.contains('no_match') ||                      // no speech matched
        msg.contains('network');                         // offline — retry

    final shouldRetry =
        _shouldListen && (!error.permanent || isAlwaysTransient);

    if (shouldRetry) {
      _consecutiveErrors++;
      // Exponential back-off: 300 → 800 → 1500 → 2000 ms cap
      final delayMs = switch (_consecutiveErrors) {
        1 => 300,
        2 => 800,
        3 => 1500,
        _ => 2000,
      };
      Future.delayed(Duration(milliseconds: delayMs), _startListeningCycle);
      return;
    }

    // Genuinely permanent error (e.g. permission revoked mid-session)
    _setStatus(VoiceStatus.error);
  }

  void _onSttStatus(String status) {
    // ── DEBOUNCE: ignore premature 'notListening' ─────────────────────────
    //
    // Android fires 'notListening' immediately after listen() is called
    // while the audio pipeline is still initialising (takes ~200–600 ms).
    // If we restart here, we call listen() again while the engine is still
    // starting → ERROR_RECOGNIZER_BUSY on the next cycle.
    //
    // Fix: ignore 'notListening' that arrives within 800 ms of listen().
    if (status == 'notListening' && _shouldListen) {
      final since = _lastListenStart == null
          ? const Duration(seconds: 99)
          : DateTime.now().difference(_lastListenStart!);

      if (since.inMilliseconds < 800) {
        // Engine still warming up — this 'notListening' is spurious, skip it
        return;
      }

      // Genuine end-of-session 'notListening' — restart the cycle
      Future.delayed(const Duration(milliseconds: 300), _startListeningCycle);
    }
  }

  void _setStatus(VoiceStatus s) {
    _status = s;
    _statusController.add(s);
  }
}
