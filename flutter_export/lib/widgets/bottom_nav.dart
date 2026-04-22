import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';

class BottomNav extends StatelessWidget {
  final String active;
  const BottomNav({super.key, required this.active});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('home', LucideIcons.home, 'Home'),
      ('bills', LucideIcons.receipt, 'Bills'),
      ('insights', LucideIcons.pieChart, 'Insights'),
      ('settings', LucideIcons.settings, 'Settings'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter, end: Alignment.topCenter,
          colors: [AppColors.background, Colors.transparent],
          stops: [0.7, 1.0],
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: AppColors.primaryLight.withOpacity(0.08)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: items.map((it) {
            final isActive = it.$1 == active;
            final color = isActive ? AppColors.primaryLight : AppColors.textMuted;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isActive)
                  Container(
                    width: 32, height: 4,
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(100)),
                  )
                else
                  const SizedBox(height: 8),
                Icon(it.$2, size: 22, color: color),
                const SizedBox(height: 4),
                Text(it.$3, style: AppText.chip.copyWith(fontSize: 10, color: color, letterSpacing: 0)),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
