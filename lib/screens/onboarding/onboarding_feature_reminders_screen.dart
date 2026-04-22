import 'package:billtracker/screens/onboarding/onboarding_feature_slide.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Tour 2 — reminders before due dates.
class OnboardingFeatureRemindersScreen extends StatelessWidget {
  const OnboardingFeatureRemindersScreen({
    super.key,
    required this.onContinue,
    required this.onSkipToForms,
  });

  final VoidCallback onContinue;
  final VoidCallback onSkipToForms;

  @override
  Widget build(BuildContext context) {
    return OnboardingFeatureSlide(
      icon: LucideIcons.bell,
      pageIndex: 1,
      title: 'Never miss a due date',
      body: 'Smart reminders nudge you days before bills are due, so you\'re always on time.',
      onNext: onContinue,
      onSkipToForms: onSkipToForms,
    );
  }
}
