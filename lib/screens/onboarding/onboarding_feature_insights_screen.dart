import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Feature slide 3: sets expectation for monthly clarity (Dashboard + Insights).
class OnboardingFeatureInsightsScreen extends StatelessWidget {
  const OnboardingFeatureInsightsScreen({super.key, required this.onContinue, required this.onBack});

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
            PhosphorIconsDuotone.chartLineUp,
            size: 72,
            color: AppColors.income,
            duotoneSecondaryColor: AppColors.secondary,
          ),
          const SizedBox(height: 28),
          Text('See exactly what you have left each month', style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'Billie compares your income to upcoming bills so you can plan with confidence.',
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
