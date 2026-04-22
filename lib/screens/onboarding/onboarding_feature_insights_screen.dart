import 'package:billtracker/screens/onboarding/onboarding_feature_slide.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Tour 3 — safe to spend / insights framing.
class OnboardingFeatureInsightsScreen extends StatelessWidget {
  const OnboardingFeatureInsightsScreen({
    super.key,
    required this.onContinue,
    required this.onSkipToForms,
  });

  final VoidCallback onContinue;
  final VoidCallback onSkipToForms;

  @override
  Widget build(BuildContext context) {
    return OnboardingFeatureSlide(
      icon: LucideIcons.trendingUp,
      pageIndex: 2,
      title: 'Know what\'s left to spend',
      body: 'See your safe-to-spend balance and where your money actually goes each month.',
      onNext: onContinue,
      onSkipToForms: onSkipToForms,
    );
  }
}
