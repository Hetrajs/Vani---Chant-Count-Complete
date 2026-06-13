import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  static const _email = 'support@vaniapp.in';
  static const _playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.vani.app';

  Future<void> _launchEmail(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: _email,
      queryParameters: {
        'subject': 'Vani App — Support Request',
        'body':
            'Hi Vani Team,\n\nApp Version: ${AppConstants.appVersion}\nDevice: Android\n\n[Describe your issue or feedback here]\n',
      },
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open email app. Please email us directly.'),
          ),
        );
      }
    }
  }

  Future<void> _launchPlayStore(BuildContext context) async {
    final uri = Uri.parse(_playStoreUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _copyEmail(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: _email));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Email address copied to clipboard'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgCream,
      appBar: AppBar(
        title: const Text('Contact Us'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB8621A), Color(0xFF8B4513)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text('🙏', style: TextStyle(fontSize: 44)),
                const SizedBox(height: 12),
                Text(
                  'We\'d love to hear from you',
                  style: AppTextStyles.heading2.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  'Your feedback helps us serve your sadhana better.',
                  style: AppTextStyles.body.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'GET IN TOUCH',
            style: AppTextStyles.sectionHeader,
          ),
          const SizedBox(height: 10),

          // Email card
          _ContactCard(
            icon: Icons.mail_outline_rounded,
            title: 'Email Support',
            subtitle: _email,
            description:
                'For bug reports, feature requests, or any questions about Vani.',
            primaryLabel: 'Send Email',
            onPrimary: () => _launchEmail(context),
            secondaryLabel: 'Copy Address',
            onSecondary: () => _copyEmail(context),
          ),

          const SizedBox(height: 16),

          // Play Store card
          _ContactCard(
            icon: Icons.star_outline_rounded,
            title: 'Rate Vani',
            subtitle: 'Google Play Store',
            description:
                'Enjoying Vani? A 5-star review helps other devotees discover the app.',
            primaryLabel: 'Rate on Play Store',
            onPrimary: () => _launchPlayStore(context),
          ),

          const SizedBox(height: 28),

          Text(
            'RESPONSE TIME',
            style: AppTextStyles.sectionHeader,
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _ResponseRow(
                  icon: Icons.timer_outlined,
                  label: 'General queries',
                  value: 'Within 2–3 business days',
                ),
                const Divider(color: AppColors.border, height: 24),
                _ResponseRow(
                  icon: Icons.bug_report_outlined,
                  label: 'Bug reports',
                  value: 'Within 24–48 hours',
                ),
                const Divider(color: AppColors.border, height: 24),
                _ResponseRow(
                  icon: Icons.language_outlined,
                  label: 'Languages',
                  value: 'English & Hindi',
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Text(
            'APP INFO',
            style: AppTextStyles.sectionHeader,
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _InfoLine(label: 'App Name', value: AppConstants.appName),
                const Divider(color: AppColors.border, height: 20),
                _InfoLine(label: 'Version', value: AppConstants.appVersion),
                const Divider(color: AppColors.border, height: 20),
                _InfoLine(label: 'Package', value: 'com.vani.app'),
                const Divider(color: AppColors.border, height: 20),
                _InfoLine(label: 'Platform', value: 'Android'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Closing note
          Center(
            child: Text(
              'जय श्री राम 🙏',
              style: AppTextStyles.heading2.copyWith(
                color: AppColors.primary,
                fontFamily: 'NotoSerifDevanagari',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Contact Card ──────────────────────────────────────────────────────────────

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String description;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.bodyMedium),
                  Text(
                    subtitle,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onPrimary,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    minimumSize: Size.zero,
                  ),
                  child: Text(primaryLabel,
                      style: const TextStyle(fontSize: 14)),
                ),
              ),
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSecondary,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      minimumSize: Size.zero,
                    ),
                    child: Text(secondaryLabel!,
                        style: const TextStyle(fontSize: 14)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// ── Response Row ──────────────────────────────────────────────────────────────

class _ResponseRow extends StatelessWidget {
  const _ResponseRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: AppTextStyles.body),
        ),
        Text(
          value,
          style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

// ── Info Line ─────────────────────────────────────────────────────────────────

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Text(value, style: AppTextStyles.bodyMedium),
      ],
    );
  }
}
