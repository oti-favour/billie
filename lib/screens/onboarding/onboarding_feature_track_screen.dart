import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Feature slide 1: explains the core value (single place for every bill).
class OnboardingFeatureTrackScreen extends StatelessWidget {
  const OnboardingFeatureTrackScreen({super.key, required this.onContinue, required this.onBack});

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
            PhosphorIconsDuotone.squaresFour,
            size: 72,
            color: AppColors.primary,
            duotoneSecondaryColor: AppColors.secondary,
          ),
          const SizedBox(height: 28),
          Text('Track all your bills in one place', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'Rent, subscriptions, utilities — Billie keeps them organized so you always know what’s coming.',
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
