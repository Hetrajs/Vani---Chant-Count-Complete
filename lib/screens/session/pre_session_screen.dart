import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/mantra_provider.dart';
import '../../providers/preferences_provider.dart';
import '../../router/app_router.dart';

class PreSessionScreen extends ConsumerWidget {
  const PreSessionScreen({super.key, required this.mantraId});

  /// We receive only the ID so the screen always reads the latest
  /// version of the mantra from the provider (live updates after edits).
  final String mantraId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mantrasAsync = ref.watch(mantraListProvider);
    final prefsAsync  = ref.watch(preferencesProvider);
    final soundLabel  = prefsAsync.value?.completionSound ?? 'bell';

    return mantrasAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        body: Center(child: Text('Error: $e')),
      ),
      data: (mantras) {
        // Look up the live mantra by ID every time the provider updates
        final mantra = mantras.where((m) => m.id == mantraId).firstOrNull;

        if (mantra == null) {
          // Mantra was deleted — pop back gracefully
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.canPop()) context.pop();
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.bgCream,
          appBar: AppBar(
            title: Text(
              mantra.name,
              style: AppTextStyles.appName.copyWith(fontSize: 18),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                tooltip: 'Edit Mantra',
                onPressed: () => context.push(AppRoutes.editMantra, extra: mantra),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mantra text card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    mantra.text,
                    style: AppTextStyles.mantraText,
                  ),
                ),

                const SizedBox(height: 24),

                // Target info row
                _InfoRow(
                  icon: Icons.repeat,
                  label: 'Target',
                  value: '${mantra.targetCount} repetitions',
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.mic_outlined,
                  label: 'Microphone',
                  value: 'Ready',
                  valueColor: AppColors.success,
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.volume_up_outlined,
                  label: 'Completion sound',
                  value: _soundName(soundLabel),
                ),

                const SizedBox(height: 32),
                const Divider(color: AppColors.border),
                const SizedBox(height: 32),

                // Start button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        context.push(AppRoutes.activeSession, extra: mantra),
                    icon: const Icon(Icons.play_arrow_rounded, size: 24),
                    label: const Text('Start Session'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        context.push(AppRoutes.editMantra, extra: mantra),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Edit Mantra'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _soundName(String key) {
    switch (key) {
      case 'bell':
        return 'Bell tone';
      case 'conch':
        return 'Conch shell';
      case 'om':
        return 'OM tone';
      case 'silent':
        return 'Silent';
      default:
        return 'Bell tone';
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 10),
        Text(
          '$label: ',
          style: AppTextStyles.label,
        ),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
