import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/bottom_nav.dart';

class BillsScreen extends StatelessWidget {
  const BillsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = [
      ('UTILITIES', AppColors.warning, [
        ('Electricity', 'Apr 25', 84.20, LucideIcons.zap, 'UNPAID', AppColors.primaryLight),
        ('Water', 'Apr 27', 32.10, LucideIcons.droplet, 'UNPAID', AppColors.primaryLight),
        ('Internet', 'Apr 28', 59.99, LucideIcons.wifi, 'UNPAID', AppColors.primaryLight),
      ]),
      ('SUBSCRIPTIONS', AppColors.primaryLight, [
        ('Netflix', 'Apr 15', 15.49, LucideIcons.tv, 'OVERDUE', AppColors.danger),
        ('Spotify', 'Apr 10', 9.99, LucideIcons.music, 'PAID', AppColors.success),
        ('Gym', 'Apr 18', 29.00, LucideIcons.dumbbell, 'PAID', AppColors.success),
      ]),
      ('HOUSING', AppColors.success, [
        ('Rent', 'May 01', 1200.00, LucideIcons.home, 'UNPAID', AppColors.primaryLight),
        ('Phone Plan', 'Apr 30', 45.00, LucideIcons.phone, 'UNPAID', AppColors.primaryLight),
        ('Credit Card', 'May 04', 342.50, LucideIcons.creditCard, 'UNPAID', AppColors.primaryLight),
      ]),
    ];

    final tabs = ['All', 'Unpaid', 'Paid', 'Overdue'];
    const activeTab = 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Bills', style: AppText.h1.copyWith(fontSize: 26)),
                  Container(
                    width: 40, height: 40,
                    decoration: const BoxDecoration(color: AppColors.card, shape: BoxShape.circle),
                    child: const Icon(LucideIcons.search, size: 16, color: AppColors.primaryLight),
                  ),
                ]),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(100)),
                  child: Row(children: List.generate(tabs.length, (i) {
                    final isActive = i == activeTab;
                    return Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          gradient: isActive ? AppColors.primaryGradient : null,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        alignment: Alignment.center,
                        child: Text(tabs[i], style: AppText.chip.copyWith(
                          fontSize: 12, letterSpacing: 0,
                          color: isActive ? Colors.white : AppColors.textSecondary,
                        )),
                      ),
                    );
                  })),
                ),
              ]),
            ),

            ...groups.map((g) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Row(children: [
                    Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: g.$2)),
                    const SizedBox(width: 8),
                    Text(g.$1, style: AppText.chip.copyWith(fontSize: 12, letterSpacing: 1, color: AppColors.textSecondary)),
                  ]),
                  Text('${g.$3.length} bills', style: AppText.caption.copyWith(fontSize: 11, color: AppColors.textMuted)),
                ]),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
                  child: Column(children: List.generate(g.$3.length, (i) {
                    final b = g.$3[i];
                    return Container(
                      decoration: BoxDecoration(
                        border: i == 0 ? null : Border(top: BorderSide(color: Colors.white.withOpacity(0.04))),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          CategoryIcon(icon: b.$4, color: g.$2, size: 40),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(b.$1, style: AppText.body),
                            const SizedBox(height: 2),
                            Text('Due ${b.$2}', style: AppText.caption),
                          ])),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text('\$${b.$3.toStringAsFixed(2)}', style: AppText.title.copyWith(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 4),
                            StatusChip(label: b.$5, color: b.$6),
                          ]),
                        ]),
                      ),
                    );
                  })),
                ),
              ]),
            )),
          ],
        ),
        const Align(alignment: Alignment.bottomCenter, child: BottomNav(active: 'bills')),
      ]),
    );
  }
}
