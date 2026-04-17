import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// First-touch welcome: sets emotional tone before any data collection.
///
/// We keep this screen lightweight (single CTA) so non-technical users aren’t overwhelmed.
class OnboardingWelcomeScreen extends StatelessWidget {
  const OnboardingWelcomeScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingScreen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Center(
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [AppColors.headerGradientStart, AppColors.headerGradientEnd]),
                boxShadow: [
                  BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 32, spreadRadius: 2),
                ],
              ),
              // Phosphor duotone (vs Material receipt) matches the rest of Billie’s finance UI.
              child: PhosphorIcon(
                PhosphorIconsDuotone.receipt,
                size: 56,
                color: Colors.white,
                duotoneSecondaryColor: AppColors.secondary,
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text('Welcome to Billie', textAlign: TextAlign.center, style: t.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text(
            'Track your bills, never miss a due date',
            textAlign: TextAlign.center,
            style: t.titleMedium?.copyWith(color: Colors.white70, height: 1.35),
          ),
          const Spacer(),
          FilledButton(
            onPressed: onContinue,
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text('Get started'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
