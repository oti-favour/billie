import 'package:billtracker/theme/app_theme.dart';
import 'package:billtracker/widgets/common.dart';
import 'package:flutter/material.dart';

/// Radial glow + safe padding stack used across Billie onboarding (matches `flutter_export`).
class OnboardingGlowShell extends StatelessWidget {
  const OnboardingGlowShell({
    super.key,
    required this.body,
    required this.footer,
    this.glow = true,
  });

  final Widget body;
  final Widget footer;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (glow)
            Positioned(
              top: -80,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Color(0x737C3AED),
                        Color(0x147C3AED),
                        Colors.transparent,
                      ],
                      stops: [0, 0.4, 0.7],
                    ),
                  ),
                ),
              ),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: Column(
                children: [
                  Expanded(child: body),
                  footer,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step header + scrollable body + bottom [PillButton] (export `_FormShell` pattern).
class OnboardingFormShell extends StatelessWidget {
  const OnboardingFormShell({
    super.key,
    required this.step,
    required this.total,
    required this.title,
    required this.sub,
    required this.body,
    required this.ctaLabel,
    required this.onCta,
    this.ctaEnabled = true,
  });

  final int step;
  final int total;
  final String title;
  final String sub;
  final Widget body;
  final String ctaLabel;
  final VoidCallback onCta;
  final bool ctaEnabled;

  @override
  Widget build(BuildContext context) {
    return OnboardingGlowShell(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text('STEP $step OF $total', style: AppText.kicker),
          const SizedBox(height: 6),
          Text(title, style: AppText.h1.copyWith(fontSize: 24)),
          const SizedBox(height: 8),
          Text(sub, style: AppText.label.copyWith(fontSize: 13)),
          const SizedBox(height: 24),
          Expanded(child: body),
        ],
      ),
      footer: IgnorePointer(
        ignoring: !ctaEnabled,
        child: PillButton(label: ctaLabel, onTap: ctaEnabled ? onCta : null),
      ),
    );
  }
}
