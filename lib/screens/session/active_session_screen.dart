import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/mantra.dart';
import '../../providers/session_provider.dart';
import '../../providers/preferences_provider.dart';
import '../../providers/voice_provider.dart';
import '../../router/app_router.dart';
import 'mic_permission_screen.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({super.key, required this.mantra});

  final Mantra mantra;

  @override
  ConsumerState<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _pulseController;
  late Animation<double> _ringAnim;
  late Animation<double> _pulseAnim;

  bool _sessionStarted = false;
  bool _showPermissionScreen = false;

  @override
  void initState() {
    super.initState();

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _ringAnim = CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeOut,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    if (_sessionStarted) return;
    _sessionStarted = true;

    // Start session
    await ref
        .read(activeSessionProvider.notifier)
        .startSession(widget.mantra);

    // Wake lock
    final prefs = ref.read(preferencesProvider).value;
    if (prefs?.screenWakeLock ?? true) {
      await WakelockPlus.enable();
    }

    // Show microphone permission screen if not yet resolved
    if (mounted) {
      setState(() => _showPermissionScreen = true);
    }
  }

  @override
  void dispose() {
    _ringController.dispose();
    _pulseController.dispose();
    WakelockPlus.disable();
    ref.read(voiceControllerProvider.notifier).stop();
    super.dispose();
  }

  // ── Permission callbacks ────────────────────────────────────────────────────

  Future<void> _onPermissionGranted() async {
    if (!mounted) return;
    setState(() => _showPermissionScreen = false);
    final prefs = ref.read(preferencesProvider).value;
    await ref.read(voiceControllerProvider.notifier).startForMantra(
          widget.mantra.text,
          prefs?.matchThreshold,
        );
  }

  void _onPermissionSkipped() {
    if (!mounted) return;
    setState(() => _showPermissionScreen = false);
    // voiceController stays in uninitialized — manual count only
  }

  // ── Session actions ─────────────────────────────────────────────────────────

  void _handleManualCount() {
    ref.read(activeSessionProvider.notifier).incrementCount();
    _animateRing();
  }

  void _animateRing() {
    _ringController.forward(from: 0);
  }

  Future<void> _endSession() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End Session?'),
        content: const Text(
          'Your progress will be saved as a partial session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('End Session'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await ref.read(voiceControllerProvider.notifier).stop();
      await ref.read(activeSessionProvider.notifier).endSession();
      if (mounted) context.go(AppRoutes.home);
    }
  }

  // ── Build ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(activeSessionProvider);
    final voiceState = ref.watch(voiceControllerProvider);

    // Detect completion and navigate
    if (sessionState != null &&
        sessionState.achievedCount >= sessionState.targetCount &&
        sessionState.achievedCount > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final router = GoRouter.of(context);
        await ref.read(voiceControllerProvider.notifier).stop();
        final sess =
            await ref.read(activeSessionProvider.notifier).endSession();
        if (mounted && sess != null) {
          router.go(AppRoutes.completion, extra: sess);
        }
      });
    }

    // Pulse controller follows listening state
    if (voiceState.isListening && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!voiceState.isListening && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.animateTo(0);
    }

    if (sessionState == null) {
      return const Scaffold(
        backgroundColor: AppColors.bgCream,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Main session UI ──────────────────────────────────────────────
            Column(
              children: [
                _TopBar(
                  mantraName: widget.mantra.name,
                  onPause: () async {
                    final router = GoRouter.of(context);
                    await ref.read(voiceControllerProvider.notifier).pause();
                    ref.read(activeSessionProvider.notifier).pauseSession();
                    if (mounted) router.push(AppRoutes.pauseSession);
                  },
                  onStop: _endSession,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 24),

                          // Count ring
                          _CountRing(
                            progress: sessionState.progress,
                            count: sessionState.achievedCount,
                            remaining: sessionState.remaining,
                            ringAnim: _ringAnim,
                          ),

                          const SizedBox(height: 24),

                          // Progress bar
                          _ProgressBar(progress: sessionState.progress),

                          const SizedBox(height: 20),

                          // Listening / microphone status
                          _ListeningIndicator(
                            voiceState: voiceState,
                            pulseAnim: _pulseAnim,
                          ),

                          // Last transcript (debug/UX feedback)
                          if (voiceState.lastTranscript.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _TranscriptChip(
                              transcript: voiceState.lastTranscript,
                              score: voiceState.lastScore,
                            ),
                          ],

                          const SizedBox(height: 20),
                          const Divider(color: AppColors.border),
                          const SizedBox(height: 16),

                          // Mantra text reference
                          Text(
                            widget.mantra.text,
                            style: AppTextStyles.mantraText.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 15,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 6,
                            overflow: TextOverflow.ellipsis,
                          ),

                          const SizedBox(height: 20),

                          // Manual count button
                          OutlinedButton.icon(
                            onPressed: _handleManualCount,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Count Manually'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Microphone permission overlay ────────────────────────────────
            if (_showPermissionScreen)
              Positioned.fill(
                child: MicPermissionScreen(
                  onGranted: _onPermissionGranted,
                  onSkipped: _onPermissionSkipped,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ── Top Bar ───────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.mantraName,
    required this.onPause,
    required this.onStop,
  });

  final String mantraName;
  final VoidCallback onPause;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              mantraName,
              style: AppTextStyles.bodyMedium.copyWith(
                fontSize: 17,
                fontFamily: 'NotoSerifDevanagari',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.pause, size: 22),
            tooltip: 'Pause',
            color: AppColors.textSecondary,
            onPressed: onPause,
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 22),
            tooltip: 'End session',
            color: AppColors.textSecondary,
            onPressed: onStop,
          ),
        ],
      ),
    );
  }
}

// ── Count Ring ────────────────────────────────────────────────────────────────

class _CountRing extends StatelessWidget {
  const _CountRing({
    required this.progress,
    required this.count,
    required this.remaining,
    required this.ringAnim,
  });

  final double progress;
  final int count;
  final int remaining;
  final Animation<double> ringAnim;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: ringAnim,
            builder: (context, child) => CustomPaint(
              size: const Size(220, 220),
              painter: _RingPainter(progress: progress),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 150),
                transitionBuilder: (child, anim) => ScaleTransition(
                  scale: anim,
                  child: child,
                ),
                child: Text(
                  '$count',
                  key: ValueKey(count),
                  style: AppTextStyles.counterNumber,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$remaining remaining',
                style: AppTextStyles.label,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;
    const strokeWidth = 12.0;

    final bgPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    if (progress > 0) {
      final fgPaint = Paint()
        ..color = progress >= 1.0 ? AppColors.accentGold : AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        fgPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ── Progress Bar ──────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).toInt();
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AppColors.border,
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text(
            '$percent%',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Listening Indicator ───────────────────────────────────────────────────────

class _ListeningIndicator extends StatelessWidget {
  const _ListeningIndicator({
    required this.voiceState,
    required this.pulseAnim,
  });

  final VoiceState voiceState;
  final Animation<double> pulseAnim;

  @override
  Widget build(BuildContext context) {
    if (voiceState.isManualOnly) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.mic_off_outlined,
              size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            'Manual count mode',
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      );
    }

    final isListening = voiceState.isListening;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: pulseAnim,
          builder: (_, child) => Transform.scale(
            scale: isListening ? pulseAnim.value : 1.0,
            child: child,
          ),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isListening
                  ? AppColors.primarySoft
                  : AppColors.border.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isListening ? Icons.mic_outlined : Icons.mic_off_outlined,
              size: 18,
              color: isListening ? AppColors.primary : AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          isListening ? 'Listening...' : 'Mic initialising...',
          style: AppTextStyles.label.copyWith(
            color: isListening ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

// ── Transcript Chip ───────────────────────────────────────────────────────────

class _TranscriptChip extends StatelessWidget {
  const _TranscriptChip({required this.transcript, required this.score});

  final String transcript;
  final double score;

  @override
  Widget build(BuildContext context) {
    final isGood = score >= 0.75;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isGood
            ? AppColors.success.withValues(alpha: 0.08)
            : AppColors.border,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isGood ? AppColors.success.withValues(alpha: 0.3) : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isGood ? Icons.check_circle_outline : Icons.hearing_outlined,
            size: 14,
            color: isGood ? AppColors.success : AppColors.textMuted,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '"$transcript"',
              style: AppTextStyles.caption.copyWith(
                color: isGood ? AppColors.success : AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${(score * 100).toInt()}%',
            style: AppTextStyles.caption.copyWith(
              color: isGood ? AppColors.success : AppColors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
