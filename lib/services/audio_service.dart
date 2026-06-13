import 'package:just_audio/just_audio.dart';
import '../core/constants/app_constants.dart';

/// Plays completion sounds (bell, conch, om) using just_audio.
class AudioService {
  AudioService._();

  static final AudioService instance = AudioService._();

  AudioPlayer? _player;

  /// Plays the completion sound [repeatCount] times with [gapMs] milliseconds
  /// between each repetition.
  ///
  /// Default: 3 repeats, 900 ms gap — gives a serene triple-bell effect.
  Future<void> playCompletion(
    String soundKey, {
    int repeatCount = 3,
    int gapMs = 900,
  }) async {
    if (soundKey == 'silent') return;

    final assetPath = _assetPath(soundKey);
    if (assetPath == null) return;

    try {
      _player ??= AudioPlayer();

      // Load the asset once — seek to start on each repeat to avoid reloading
      await _player!.setAsset(assetPath);

      for (int i = 0; i < repeatCount; i++) {
        await _player!.seek(Duration.zero);
        await _player!.play();

        // Wait for playback to finish before the gap
        await _player!.playerStateStream.firstWhere(
          (s) =>
              s.processingState == ProcessingState.completed ||
              s.processingState == ProcessingState.idle,
        );

        // Gap between repeats (skip gap after the last one)
        if (i < repeatCount - 1) {
          await Future<void>.delayed(Duration(milliseconds: gapMs));
        }
      }
    } catch (e) {
      // Audio failure is non-fatal — just log
      // ignore: avoid_print
      print('[AudioService] playCompletion error: $e');
    }
  }

  Future<void> dispose() async {
    await _player?.dispose();
    _player = null;
  }

  String? _assetPath(String key) {
    switch (key) {
      case 'bell':
        return AppConstants.audioBell;
      case 'conch':
        return AppConstants.audioConch;
      case 'om':
        return AppConstants.audioOm;
      default:
        return null;
    }
  }
}
