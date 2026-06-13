import 'dart:async';
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import '../../core/theme/app_theme.dart';
import '../../services/match_service.dart';

/// A self-contained widget that listens for 10 seconds and shows the
/// live transcript + match score against the saved mantra text.
///
/// Placed at the bottom of the Add/Edit Mantra screen.
class TestRecitationWidget extends StatefulWidget {
  const TestRecitationWidget({
    super.key,
    required this.mantraText,
    required this.threshold,
  });

  final String mantraText;
  final double threshold;

  @override
  State<TestRecitationWidget> createState() => _TestRecitationWidgetState();
}

class _TestRecitationWidgetState extends State<TestRecitationWidget> {
  final SpeechToText _stt = SpeechToText();
  late final MatchService _matcher;

  bool _isListening = false;
  bool _initialised = false;
  String _transcript = '';
  double _score = 0.0;
  int _secondsLeft = 10;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _matcher = MatchService(threshold: widget.threshold);
    _matcher.setTarget(widget.mantraText);
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _stt.stop();
    super.dispose();
  }

  Future<void> _start() async {
    if (!_initialised) {
      final ok = await _stt.initialize();
      if (!ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Speech recognition unavailable on this device.',
              ),
            ),
          );
        }
        return;
      }
      _initialised = true;
    }

    setState(() {
      _isListening = true;
      _transcript = '';
      _score = 0.0;
      _secondsLeft = 10;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        t.cancel();
        _stop();
      }
    });

    await _stt.listen(
      onResult: (result) {
        if (!mounted) return;
        final text = result.recognizedWords;
        final match = _matcher.evaluate(text);
        setState(() {
          _transcript = text;
          _score = match.score;
        });
      },
      listenOptions: SpeechListenOptions(
        listenFor: const Duration(seconds: 10),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'hi_IN',
        listenMode: ListenMode.dictation,
      ),
    );
  }

  Future<void> _stop() async {
    _countdownTimer?.cancel();
    await _stt.stop();
    if (mounted) setState(() => _isListening = false);
  }

  Color get _scoreColor {
    if (_score >= widget.threshold) return AppColors.success;
    if (_score >= widget.threshold * 0.7) return AppColors.accentGold;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Test Recitation',
            style: AppTextStyles.labelMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status row
              Row(
                children: [
                  if (_isListening) ...[
                    _PulsingDot(),
                    const SizedBox(width: 8),
                    Text(
                      'Listening... ${_secondsLeft}s',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ] else ...[
                    const Icon(Icons.mic_none_outlined,
                        size: 18, color: AppColors.textMuted),
                    const SizedBox(width: 8),
                    Text(
                      'Press the button and recite your mantra',
                      style: AppTextStyles.label,
                    ),
                  ],
                ],
              ),

              if (_transcript.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Divider(color: AppColors.border, height: 1),
                const SizedBox(height: 12),
                Text(
                  'Heard:',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 4),
                Text(
                  _transcript,
                  style: AppTextStyles.mantraText.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 12),
                // Score bar
                Row(
                  children: [
                    Text('Match score: ', style: AppTextStyles.label),
                    Text(
                      '${(_score * 100).toInt()}%',
                      style: AppTextStyles.bodyMedium
                          .copyWith(color: _scoreColor),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: _score.clamp(0.0, 1.0),
                          minHeight: 6,
                          backgroundColor: AppColors.border,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(_scoreColor),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _score >= widget.threshold
                      ? '✓ This mantra will be detected successfully'
                      : 'Speak more clearly or lower the match threshold in Settings',
                  style: AppTextStyles.caption.copyWith(color: _scoreColor),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isListening ? _stop : _start,
            icon: Icon(
              _isListening ? Icons.stop_outlined : Icons.mic_outlined,
              size: 18,
            ),
            label: Text(_isListening ? 'Stop Test' : 'Test Recitation 🎙️'),
          ),
        ),
      ],
    );
  }
}

/// Animated pulsing recording dot
class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.5, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: _anim.value),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
