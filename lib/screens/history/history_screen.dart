import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/session.dart';
import '../../data/repositories/session_repository.dart';

final _historyProvider = FutureProvider<List<Session>>((ref) async {
  final repo = SessionRepository();
  return repo.getHistory();
});

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(_historyProvider);

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        title: const Text('Session History'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: historyAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Text('Could not load history.\n$e',
              style: AppTextStyles.body, textAlign: TextAlign.center),
        ),
        data: (sessions) {
          if (sessions.isEmpty) return _EmptyState();
          return _GroupedList(sessions: sessions);
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📅', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('No sessions yet', style: AppTextStyles.heading2),
            const SizedBox(height: 8),
            Text(
              'Start your first session to\nsee your history here.',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupedList extends StatelessWidget {
  const _GroupedList({required this.sessions});

  final List<Session> sessions;

  Map<String, List<Session>> _group() {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);
    final yesterday = DateFormat('yyyy-MM-dd').format(
      now.subtract(const Duration(days: 1)),
    );

    final Map<String, List<Session>> grouped = {};
    for (final s in sessions) {
      final key = DateFormat('yyyy-MM-dd').format(s.startedAt);
      String label;
      if (key == today) {
        label = 'Today';
      } else if (key == yesterday) {
        label = 'Yesterday';
      } else {
        label = DateFormat('MMMM d, y').format(s.startedAt);
      }
      grouped.putIfAbsent(label, () => []).add(s);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _group();
    final keys = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: keys.length,
      itemBuilder: (ctx, i) {
        final label = keys[i];
        final daySessions = grouped[label]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                label,
                style: AppTextStyles.sectionHeader.copyWith(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            ...daySessions.map((s) => _SessionTile(session: s)),
            const SizedBox(height: 4),
          ],
        );
      },
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final timeStr = DateFormat('h:mm a').format(session.startedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Status indicator
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: session.isCompleted
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.border,
              shape: BoxShape.circle,
            ),
            child: Icon(
              session.isCompleted
                  ? Icons.check_circle_outline
                  : Icons.radio_button_unchecked,
              size: 18,
              color: session.isCompleted ? AppColors.success : AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.mantraName,
                  style: AppTextStyles.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '$timeStr · ${session.formattedDuration}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          // Count badge
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${session.achievedCount}/${session.targetCount}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: session.isCompleted
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
              ),
              if (!session.isCompleted)
                Text('Partial', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}
