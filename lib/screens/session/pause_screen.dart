import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/mantra.dart';
import '../../providers/session_provider.dart';
import '../../providers/voice_provider.dart';
import '../../router/app_router.dart';

class PauseScreen extends ConsumerWidget {
  const PauseScreen({super.key});

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(activeSessionProvider);
    final voiceState = ref.watch(voiceControllerProvider);

    if (session == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(AppRoutes.home);
      });
      return const Scaffold(body: SizedBox());
    }

    final mantra = session.mantra as Mantra;

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Pause icon
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.pause_circle_outline,
                    size: 40,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text('Session Paused', style: AppTextStyles.heading2),
                const SizedBox(height: 8),
                Text(
                  mantra.name,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),

                // Stats card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _StatRow(
                        label: 'Progress',
                        value:
                            '${session.achievedCount} of ${session.targetCount}',
                      ),
                      const SizedBox(height: 8),
                      _StatRow(
                        label: 'Elapsed',
                        value: _formatTime(session.elapsedSeconds),
                      ),
                      const SizedBox(height: 8),
                      // Voice status
                      _StatRow(
                        label: 'Voice',
                        value: voiceState.isManualOnly
                            ? 'Manual mode'
                            : 'Voice counting',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 36),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      // Resume session timer
                      ref.read(activeSessionProvider.notifier).resumeSession();
                      // Resume voice listening
                      await ref.read(voiceControllerProvider.notifier).resume();
                      if (context.mounted) context.pop();
                    },
                    icon: const Icon(Icons.play_arrow_rounded, size: 22),
                    label: const Text('Resume Session'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(voiceControllerProvider.notifier).stop();
                      await ref
                          .read(activeSessionProvider.notifier)
                          .endSession();
                      if (context.mounted) {
                        context.go(AppRoutes.home);
                      }
                    },
                    icon: const Icon(Icons.stop_outlined, size: 20),
                    label: const Text('End Session'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.label),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.primary),
        ),
      ],
    );
  }
}
