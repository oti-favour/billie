import 'package:billtracker/screens/onboarding/onboarding_all_set_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_feature_insights_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_feature_reminders_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_feature_track_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_first_bill_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_income_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_name_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_notifications_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_welcome_screen.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Billie onboarding: welcome → 3 feature slides → name → income → first bill → notifications → all set.
///
/// Matches `flutter_export` screen order and chrome (radial glow, [PillButton], step labels).
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final PageController _controller = PageController();

  /// Page index of [OnboardingNameScreen] (after 3 feature slides).
  static const int _namePageIndex = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _controller.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  void _skipToForms() {
    FocusScope.of(context).unfocus();
    _controller.jumpToPage(_namePageIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: PageView(
        controller: _controller,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          OnboardingWelcomeScreen(onContinue: _next),
          OnboardingFeatureTrackScreen(onContinue: _next, onSkipToForms: _skipToForms),
          OnboardingFeatureRemindersScreen(onContinue: _next, onSkipToForms: _skipToForms),
          OnboardingFeatureInsightsScreen(onContinue: _next, onSkipToForms: _skipToForms),
          OnboardingNameScreen(onContinue: _next),
          OnboardingIncomeScreen(onContinue: _next),
          OnboardingFirstBillScreen(onContinue: _next),
          OnboardingNotificationsScreen(onContinue: _next),
          OnboardingAllSetScreen(onFinish: () {
            // `MaterialApp` rebuilds from `appPrefsProvider` — no manual navigation needed.
          }),
        ],
      ),
    );
  }
}
