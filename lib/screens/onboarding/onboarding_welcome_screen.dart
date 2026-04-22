import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Splash-style welcome: logo, Billie wordmark, primary CTA + sign-in hint.
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return OnboardingGlowShell(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 50,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: const Icon(LucideIcons.wallet, size: 44, color: Colors.white),
                ),
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.success),
                    child: const Icon(LucideIcons.sparkles, size: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text('Billie', style: AppText.h1.copyWith(fontSize: 36)),
            const SizedBox(height: 8),
            SizedBox(
              width: 260,
              child: Text(
                'Track every bill. Know exactly what\'s left to spend.',
                textAlign: TextAlign.center,
                style: AppText.label.copyWith(fontSize: 13, height: 1.5),
              ),
            ),
          ],
        ),
      ),
      footer: Column(
        children: [
          PillButton(label: 'Get started', onTap: onContinue),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Already have an account? ', style: AppText.caption.copyWith(fontSize: 12)),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Sign-in isn\'t available in this build.')),
                  );
                },
                child: Text(
                  'Sign in',
                  style: AppText.body.copyWith(
                    color: AppColors.primaryLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
