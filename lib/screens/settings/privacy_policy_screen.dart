import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          // Header card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB8621A), Color(0xFF8B4513)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ॐ',
                  style: TextStyle(
                    fontSize: 36,
                    color: Colors.white,
                    fontFamily: 'NotoSerifDevanagari',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vani — Privacy Policy',
                  style: AppTextStyles.heading2.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Last updated: June 2026',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Privacy highlight banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEDF7F0),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined,
                    color: AppColors.success, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Vani is 100% offline. Your voice, mantras, and session data never leave your device.',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.success,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _PolicySection(
            icon: Icons.mic_outlined,
            title: 'Voice & Microphone',
            body:
                'Vani uses your device\'s microphone solely to detect spoken mantras during an active session. '
                'Voice audio is processed entirely on-device using Android\'s built-in SpeechRecognizer API. '
                'No voice recordings are made, stored, or transmitted to any server — ever.',
          ),

          _PolicySection(
            icon: Icons.storage_outlined,
            title: 'Data Storage',
            body:
                'All data — your mantra library, session history, and preferences — is stored locally in a '
                'SQLite database on your phone. This data is private to you and is never uploaded or shared.',
          ),

          _PolicySection(
            icon: Icons.wifi_off_outlined,
            title: 'No Internet Required',
            body:
                'Vani works completely offline. The app does not require, request, or use an internet connection '
                'for any of its core features. No analytics, crash reporting, or telemetry data is collected.',
          ),

          _PolicySection(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            body:
                'Vani may display local notifications to inform you when a session is complete or when the '
                'session is running in the background. These are generated locally on your device and are '
                'not connected to any external service.',
          ),

          _PolicySection(
            icon: Icons.person_off_outlined,
            title: 'No Accounts or Personal Data',
            body:
                'Vani does not require you to create an account. We do not collect your name, email address, '
                'phone number, or any personally identifiable information. There is no registration, login, '
                'or user profile.',
          ),

          _PolicySection(
            icon: Icons.child_care_outlined,
            title: 'Children\'s Privacy',
            body:
                'Vani does not knowingly collect any data from children under the age of 13. Since no data '
                'is collected from any user, the app is safe for all ages.',
          ),

          _PolicySection(
            icon: Icons.update_outlined,
            title: 'Changes to This Policy',
            body:
                'If this privacy policy changes in the future, we will update the version date above. '
                'Continued use of the app after any changes constitutes acceptance of the updated policy.',
          ),

          const SizedBox(height: 16),

          // Footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Text('🙏', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 8),
                Text(
                  'Your spiritual practice is sacred. We built Vani to honour that.',
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Questions? Contact us at support@vaniapp.in',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Text(
              body,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                height: 1.65,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.border),
        ],
      ),
    );
  }
}
