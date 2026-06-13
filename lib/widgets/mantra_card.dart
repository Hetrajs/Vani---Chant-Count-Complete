import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/mantra.dart';
import '../../providers/mantra_provider.dart';

class MantraCard extends ConsumerWidget {
  const MantraCard({
    super.key,
    required this.mantra,
    required this.onTap,
    required this.onLongPress,
  });

  final Mantra mantra;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lastCompletedAsync = ref.watch(
      mantraLastCompletedProvider(mantra.id),
    );

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: AnimatedScale(
        scale: 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Left accent bar
                  Container(
                    width: 4,
                    color: AppColors.primary,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  mantra.name,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontFamily: 'NotoSerifDevanagari',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySoft,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${mantra.targetCount}×',
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5),
                          // Mantra text preview
                          Text(
                            mantra.text,
                            style: AppTextStyles.mantraPreview,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          // Last completed status
                          lastCompletedAsync.when(
                            loading: () => const SizedBox(height: 16),
                            error: (err, st) => const SizedBox(height: 16),
                            data: (lastDate) => _StatusRow(lastDate: lastDate),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Chevron
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({this.lastDate});
  final DateTime? lastDate;

  @override
  Widget build(BuildContext context) {
    if (lastDate == null) {
      return Row(
        children: [
          const Icon(Icons.radio_button_unchecked,
              size: 12, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text('Never completed', style: AppTextStyles.caption),
        ],
      );
    }

    final now = DateTime.now();
    final isToday = lastDate!.year == now.year &&
        lastDate!.month == now.month &&
        lastDate!.day == now.day;
    final isYesterday = lastDate!.year == now.year &&
        lastDate!.month == now.month &&
        lastDate!.day == now.day - 1;

    String label;
    if (isToday) {
      label = 'Today ${DateFormat('h:mm a').format(lastDate!)}';
    } else if (isYesterday) {
      label = 'Yesterday';
    } else {
      label = DateFormat('MMM d').format(lastDate!);
    }

    return Row(
      children: [
        const Icon(Icons.check_circle_outline,
            size: 12, color: AppColors.success),
        const SizedBox(width: 4),
        Text(
          'Completed $label',
          style: AppTextStyles.caption.copyWith(color: AppColors.success),
        ),
      ],
    );
  }
}
