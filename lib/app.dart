import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/screens/main_shell.dart';
import 'package:billtracker/screens/onboarding/onboarding_flow.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root widget: chooses onboarding vs main shell from persisted [AppPrefs].
class BillTrackerApp extends ConsumerWidget {
  const BillTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPrefsProvider);

    return MaterialApp(
      title: 'Billie',
      debugShowCheckedModeBanner: false,
      theme: buildBillieTheme(),
      home: prefs.onboardingCompleted ? const MainShell() : const OnboardingFlow(),
    );
  }
}
