import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/session.dart';
import '../../providers/mantra_provider.dart';
import '../../router/app_router.dart';

class CompletionScreen extends ConsumerStatefulWidget {
  const CompletionScreen({super.key, required this.session});

  final Session session;

  @override
  ConsumerState<CompletionScreen> createState() => _CompletionScreenState();
}

class _CompletionScreenState extends ConsumerState<CompletionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _celebController;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _celebController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = CurvedAnimation(
      parent: _celebController,
      curve: Curves.elasticOut,
    );
    _fadeAnim = CurvedAnimation(
      parent: _celebController,
      curve: Curves.easeIn,
    );
    _celebController.forward();
  }

  @override
  void dispose() {
    _celebController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.session;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFDF8EC), Color(0xFFFAF0D5)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Prayer hands
                    ScaleTransition(
                      scale: _scaleAnim,
                      child: const Text(
                        '🙏',
                        style: TextStyle(fontSize: 72),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Jai Shree Ram!',
                      style: AppTextStyles.heading1.copyWith(
                        color: AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Session Complete',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Stats card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentGold.withValues(alpha: 0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            s.mantraName,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontFamily: 'NotoSerifDevanagari',
                              fontSize: 18,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${s.achievedCount} / ${s.targetCount}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.success,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(color: AppColors.border),
                          const SizedBox(height: 12),
                          _StatLine(
                            label: 'Duration',
                            value: s.formattedDuration,
                          ),
                          const SizedBox(height: 6),
                          _StatLine(
                            label: 'Date',
                            value: DateFormat('MMM d, y').format(s.startedAt),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // Look up the mantra and start a fresh session
                          final mantras = ref.read(mantraListProvider).value ?? [];
                          final mantra = mantras.firstWhere(
                            (m) => m.id == s.mantraId,
                            orElse: () => throw StateError('Mantra not found'),
                          );
                          context.go(AppRoutes.activeSession, extra: mantra);
                        },
                        icon: const Icon(Icons.replay, size: 20),
                        label: const Text('Repeat Session'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => context.go(AppRoutes.home),
                        icon: const Icon(Icons.home_outlined, size: 20),
                        label: const Text('Back to Library'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatLine extends StatelessWidget {
  const _StatLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.label),
        Text(value, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}
