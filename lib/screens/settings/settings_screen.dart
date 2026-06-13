import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../providers/preferences_provider.dart';
import '../../router/app_router.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(preferencesProvider);
    final notifier = ref.read(preferencesProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: prefsAsync.when(
        loading: () =>
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) =>
            Center(child: Text('Error loading settings: $e')),
        data: (prefs) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ── Audio ──────────────────────────────────────────────────────────
            _SectionHeader(title: 'AUDIO'),
            _SettingsCard(
              children: [
                _SegmentedRow(
                  label: 'Completion Sound',
                  icon: Icons.volume_up_outlined,
                  options: const ['bell', 'conch', 'om', 'silent'],
                  labels: const ['Bell', 'Conch', 'OM', 'Silent'],
                  selected: prefs.completionSound,
                  onChanged: notifier.setCompletionSound,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Feedback ───────────────────────────────────────────────────────
            _SectionHeader(title: 'FEEDBACK'),
            _SettingsCard(
              children: [
                _SwitchRow(
                  label: 'Haptic on each count',
                  icon: Icons.vibration_outlined,
                  value: prefs.hapticsEnabled,
                  onChanged: notifier.setHapticsEnabled,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Recognition ────────────────────────────────────────────────────
            _SectionHeader(title: 'RECOGNITION'),
            _SettingsCard(
              children: [
                _SegmentedRow(
                  label: 'Mic Sensitivity',
                  icon: Icons.mic_outlined,
                  options: const ['low', 'medium', 'high'],
                  labels: const ['Low', 'Medium', 'High'],
                  selected: prefs.micSensitivity,
                  onChanged: notifier.setMicSensitivity,
                ),
                const Divider(color: AppColors.border, height: 1),
                _SliderRow(
                  label: 'Match Threshold',
                  icon: Icons.tune_outlined,
                  value: prefs.matchThreshold,
                  min: 0.70,
                  max: 0.95,
                  displayValue:
                      '${(prefs.matchThreshold * 100).toInt()}%',
                  onChanged: notifier.setMatchThreshold,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Display ─────────────────────────────────────────────────────────
            _SectionHeader(title: 'DISPLAY'),
            _SettingsCard(
              children: [
                _SwitchRow(
                  label: 'Keep Screen On',
                  icon: Icons.screen_lock_portrait_outlined,
                  value: prefs.screenWakeLock,
                  onChanged: notifier.setScreenWakeLock,
                ),
                const Divider(color: AppColors.border, height: 1),
                _SegmentedRow(
                  label: 'Language',
                  icon: Icons.language_outlined,
                  options: const ['en', 'hi'],
                  labels: const ['English', 'हिंदी'],
                  selected: prefs.uiLanguage,
                  onChanged: notifier.setUiLanguage,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── About ──────────────────────────────────────────────────────────
            _SectionHeader(title: 'ABOUT'),
            _SettingsCard(
              children: [
                _InfoRow(
                  icon: Icons.info_outline,
                  label: 'Version',
                  value: AppConstants.appVersion,
                ),
                const Divider(color: AppColors.border, height: 1),
                _TapRow(
                  icon: Icons.privacy_tip_outlined,
                  label: 'Privacy Policy',
                  onTap: () => context.push(AppRoutes.privacyPolicy),
                ),
                const Divider(color: AppColors.border, height: 1),
                _TapRow(
                  icon: Icons.mail_outline,
                  label: 'Contact Us',
                  onTap: () => context.push(AppRoutes.contactUs),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title, style: AppTextStyles.sectionHeader),
    );
  }
}

// ── Settings Card ─────────────────────────────────────────────────────────────

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }
}

// ── Switch Row ────────────────────────────────────────────────────────────────

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final bool value;
  final Future<void> Function(bool) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Switch.adaptive(
            value: value,
            onChanged: (v) => onChanged(v),
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// ── Segmented Row ─────────────────────────────────────────────────────────────

class _SegmentedRow extends StatelessWidget {
  const _SegmentedRow({
    required this.label,
    required this.icon,
    required this.options,
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final List<String> options;
  final List<String> labels;
  final String selected;
  final Future<void> Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              Text(label, style: AppTextStyles.body),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(options.length, (i) {
              final isSelected = options[i] == selected;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(options[i]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: EdgeInsets.only(
                      left: i == 0 ? 0 : 4,
                      right: i == options.length - 1 ? 0 : 4,
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.bgCream,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      labels[i],
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Slider Row ────────────────────────────────────────────────────────────────

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.min,
    required this.max,
    required this.displayValue,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final double value;
  final double min;
  final double max;
  final String displayValue;
  final Future<void> Function(double) onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 10),
              Text(label, style: AppTextStyles.body),
              const Spacer(),
              Text(displayValue, style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primary,
              )),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.primary,
              thumbColor: AppColors.primary,
              inactiveTrackColor: AppColors.border,
              overlayColor: AppColors.primary.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: ((max - min) * 100).toInt(),
              onChanged: (v) => onChanged((v * 100).round() / 100),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Info Row ──────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(value, style: AppTextStyles.label),
        ],
      ),
    );
  }
}

// ── Tap Row ───────────────────────────────────────────────────────────────────

class _TapRow extends StatelessWidget {
  const _TapRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textSecondary),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: AppTextStyles.body)),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
