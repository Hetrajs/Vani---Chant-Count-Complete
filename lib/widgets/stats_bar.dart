import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../providers/stats_provider.dart';

/// Horizontal stats bar displayed at the top of the home screen.
/// Shows: current streak 🔥 | total sessions | completion rate.
class StatsBar extends ConsumerWidget {
  const StatsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(sessionStatsProvider);

    return statsAsync.when(
      loading: () => const _StatsBarShimmer(),
      error: (err, st) => const SizedBox.shrink(),
      data: (stats) {
        if (stats.totalSessions == 0) return const SizedBox.shrink();

        final rate = stats.totalSessions == 0
            ? 0
            : (stats.completedSessions * 100 ~/ stats.totalSessions);

        return Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatCell(
                emoji: '🔥',
                value: '${stats.currentStreak}',
                label: stats.currentStreak == 1 ? 'day streak' : 'day streak',
              ),
              _Divider(),
              _StatCell(
                emoji: '📿',
                value: '${stats.completedSessions}',
                label: 'completed',
              ),
              _Divider(),
              _StatCell(
                emoji: '✓',
                value: '$rate%',
                label: 'success rate',
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(fontSize: 10),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 32,
      color: AppColors.primary.withValues(alpha: 0.2),
    );
  }
}

/// Shimmer placeholder while stats are loading
class _StatsBarShimmer extends StatefulWidget {
  const _StatsBarShimmer();

  @override
  State<_StatsBarShimmer> createState() => _StatsBarShimmerState();
}

class _StatsBarShimmerState extends State<_StatsBarShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 0.7).animate(_ctrl);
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
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        height: 60,
        decoration: BoxDecoration(
          color: AppColors.border.withValues(alpha: _anim.value),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}
