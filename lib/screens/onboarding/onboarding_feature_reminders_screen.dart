import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Feature slide 2: primes users for the notification permission step later.
class OnboardingFeatureRemindersScreen extends StatelessWidget {
  const OnboardingFeatureRemindersScreen({super.key, required this.onContinue, required this.onBack});

  final VoidCallback onContinue;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              onPressed: onBack,
              icon: PhosphorIcon(PhosphorIconsRegular.arrowLeft, color: AppColors.textPrimary, size: 26),
            ),
          ),
          const SizedBox(height: 24),
          PhosphorIcon(
            PhosphorIconsDuotone.bellRinging,
            size: 72,
            color: AppColors.accentMint,
            duotoneSecondaryColor: AppColors.success,
          ),
          const SizedBox(height: 28),
          Text('Get reminded before due dates', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'Friendly nudges on your phone — no bank linking, no spam. You stay in control.',
            style: t.bodyLarge?.copyWith(color: Colors.white70, height: 1.4),
          ),
          const Spacer(),
          FilledButton(onPressed: onContinue, child: const Text('Next')),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
