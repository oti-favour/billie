import 'package:billtracker/screens/onboarding/onboarding_feature_slide.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Tour 1 — bills in one place.
class OnboardingFeatureTrackScreen extends StatelessWidget {
  const OnboardingFeatureTrackScreen({
    super.key,
    required this.onContinue,
    required this.onSkipToForms,
  });

  final VoidCallback onContinue;
  final VoidCallback onSkipToForms;

  @override
  Widget build(BuildContext context) {
    return OnboardingFeatureSlide(
      icon: LucideIcons.wallet,
      pageIndex: 0,
      title: 'All your bills in one place',
      body: 'Add rent, subscriptions and utilities — Billie groups them by category automatically.',
      onNext: onContinue,
      onSkipToForms: onSkipToForms,
    );
  }
}
