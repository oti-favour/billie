import 'package:billtracker/screens/onboarding/onboarding_all_set_screen.dart';
import 'package:billtracker/screens/onboarding/onboarding_currency_screen.dart';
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

/// Coordinates the 10-step onboarding story using a non-swipeable [PageView].
///
/// Individual steps live in separate files so each screen stays easy to edit in isolation.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({super.key});

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final PageController _controller = PageController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    FocusScope.of(context).unfocus();
    _controller.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  void _back() {
    FocusScope.of(context).unfocus();
    _controller.previousPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.background, AppColors.surface, AppColors.headerGradientDeep],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: PageView(
            controller: _controller,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              OnboardingWelcomeScreen(onContinue: _next),
              OnboardingFeatureTrackScreen(onContinue: _next, onBack: _back),
              OnboardingFeatureRemindersScreen(onContinue: _next, onBack: _back),
              OnboardingFeatureInsightsScreen(onContinue: _next, onBack: _back),
              OnboardingNameScreen(onContinue: _next, onBack: _back),
              OnboardingCurrencyScreen(onContinue: _next, onBack: _back),
              OnboardingIncomeScreen(onContinue: _next, onBack: _back),
              OnboardingFirstBillScreen(onContinue: _next, onBack: _back),
              OnboardingNotificationsScreen(onContinue: _next, onBack: _back),
              OnboardingAllSetScreen(onFinish: () {
                // `MaterialApp` rebuilds from `appPrefsProvider` — no manual navigation needed.
              }),
            ],
          ),
        ),
      ),
    );
  }
}
