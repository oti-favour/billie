import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';

/// Shared “tour” slide: hero icon, title, body, dots, Skip + Next (export layout).
class OnboardingFeatureSlide extends StatelessWidget {
  const OnboardingFeatureSlide({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.pageIndex,
    required this.onNext,
    required this.onSkipToForms,
  });

  final IconData icon;
  final String title;
  final String body;
  /// 0-based index of three dots (0 = first pill active).
  final int pageIndex;
  final VoidCallback onNext;
  final VoidCallback onSkipToForms;

  @override
  Widget build(BuildContext context) {
    return OnboardingGlowShell(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: AppColors.primaryLight.withValues(alpha: 0.25)),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, size: 34, color: Colors.white),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: 280,
              child: Text(title, textAlign: TextAlign.center, style: AppText.h1.copyWith(fontSize: 24)),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 280,
              child: Text(body, textAlign: TextAlign.center, style: AppText.label.copyWith(fontSize: 13, height: 1.6)),
            ),
          ],
        ),
      ),
      footer: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == pageIndex ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == pageIndex ? AppColors.primary : AppColors.cardElevated,
                  borderRadius: BorderRadius.circular(100),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: PillButton(label: 'Skip', primary: false, onTap: onSkipToForms)),
              const SizedBox(width: 12),
              Expanded(child: PillButton(label: 'Next', onTap: onNext)),
            ],
          ),
        ],
      ),
    );
  }
}
