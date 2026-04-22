import 'package:billtracker/providers/app_prefs_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/screens/onboarding/onboarding_shell.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Final celebration before entering the app shell.
class OnboardingAllSetScreen extends ConsumerWidget {
  const OnboardingAllSetScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = ref.watch(userProfileProvider)?.firstName.trim() ?? '';
    final who = first.isEmpty ? 'there' : first;

    return OnboardingGlowShell(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.successGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.45),
                    blurRadius: 50,
                    offset: const Offset(0, 20),
                  ),
                ],
              ),
              child: const Icon(LucideIcons.check, size: 52, color: Colors.white),
            ),
            const SizedBox(height: 32),
            Text('You\'re all set!', style: AppText.h1.copyWith(fontSize: 28)),
            const SizedBox(height: 10),
            SizedBox(
              width: 280,
              child: Text(
                'Welcome to Billie, $who. Your dashboard is ready — let\'s take control of your bills.',
                textAlign: TextAlign.center,
                style: AppText.label.copyWith(fontSize: 13, height: 1.6),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(LucideIcons.sparkles, size: 13, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text(
                    '7-day Pro trial unlocked',
                    style: AppText.chip.copyWith(fontSize: 11, color: AppColors.success, letterSpacing: 0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      footer: PillButton(
        label: 'Open dashboard',
        onTap: () async {
          await ref.read(appPrefsProvider.notifier).updateOnboardingCompleted(true);
          onFinish();
        },
      ),
    );
  }
}
