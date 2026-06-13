import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/theme/app_theme.dart';

/// Shown before the OS microphone permission dialog.
/// Explains WHY the app needs the microphone — per Google Play policy.
class MicPermissionScreen extends ConsumerStatefulWidget {
  const MicPermissionScreen({
    super.key,
    required this.onGranted,
    required this.onSkipped,
  });

  /// Called when permission is granted (or was already granted).
  final VoidCallback onGranted;

  /// Called when user taps "Use Manual Count Only" — session runs without voice.
  final VoidCallback onSkipped;

  @override
  ConsumerState<MicPermissionScreen> createState() =>
      _MicPermissionScreenState();
}

class _MicPermissionScreenState extends ConsumerState<MicPermissionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  bool _requesting = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeIn,
    );
    _animController.forward();
    _checkExisting();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkExisting() async {
    final status = await Permission.microphone.status;
    if (status.isGranted && mounted) {
      widget.onGranted();
    }
  }

  Future<void> _requestPermission() async {
    setState(() => _requesting = true);
    final status = await Permission.microphone.request();
    if (!mounted) return;
    setState(() => _requesting = false);

    if (status.isGranted) {
      widget.onGranted();
    } else if (status.isPermanentlyDenied) {
      // Show dialog to open settings
      final open = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Microphone Access Required'),
          content: const Text(
            'You have permanently denied microphone access. '
            'Please open Settings and grant the permission to use voice counting.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      if (open == true) {
        await openAppSettings();
      } else {
        widget.onSkipped();
      }
    } else {
      widget.onSkipped();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        color: AppColors.bgCream,
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic_outlined,
                size: 48,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Microphone Access',
              style: AppTextStyles.heading2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Vani needs your microphone to hear your recitations. '
              'Voice counting is fully on-device — nothing is ever recorded or sent anywhere.',
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outlined,
                      size: 18, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your voice is processed entirely on your device. '
                      'Nothing is recorded or sent anywhere.',
                      style: AppTextStyles.caption.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _requesting ? null : _requestPermission,
                icon: _requesting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.mic, size: 20),
                label: const Text('Allow Microphone Access'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: widget.onSkipped,
              child: Text(
                'Use Manual Count Only',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textMuted,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
