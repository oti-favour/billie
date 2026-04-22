import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/bottom_nav.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bills = [
      ('Electricity', 'Due Apr 25', 84.20, LucideIcons.zap, AppColors.warning, 'DUE SOON', AppColors.warning),
      ('Internet', 'Due Apr 28', 59.99, LucideIcons.wifi, AppColors.primaryLight, 'ON TRACK', AppColors.primaryLight),
      ('Netflix', 'Overdue 2d', 15.49, LucideIcons.tv, AppColors.danger, 'OVERDUE', AppColors.danger),
      ('Rent', 'Due May 01', 1200.00, LucideIcons.home, AppColors.success, 'ON TRACK', AppColors.primaryLight),
      ('Credit Card', 'Due May 04', 342.50, LucideIcons.creditCard, AppColors.primary, 'ON TRACK', AppColors.primaryLight),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            // Header with radial glow
            Stack(clipBehavior: Clip.none, children: [
              Positioned(
                top: -80, left: -40,
                child: Container(
                  width: 320, height: 320,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [Color(0x737C3AED), Color(0x1F7C3AED), Colors.transparent], stops: [0, 0.4, 0.7]),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Good morning,', style: AppText.label.copyWith(fontSize: 13)),
                      Text('Alex Morgan', style: AppText.title.copyWith(fontSize: 20, fontWeight: FontWeight.w700)),
                    ]),
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: AppColors.card, shape: BoxShape.circle, border: Border.all(color: AppColors.primaryLight.withOpacity(0.12))),
                      child: const Icon(LucideIcons.bell, size: 18, color: AppColors.primaryLight),
                    ),
                  ]),
                  const SizedBox(height: 32),
                  Text('LEFT AFTER BILLS', style: AppText.kicker.copyWith(fontSize: 12)),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('\$', style: AppText.title.copyWith(fontSize: 20, color: AppColors.textSecondary)),
                    Text('2,847', style: AppText.hero),
                    Text('.60', style: AppText.title.copyWith(fontSize: 24, color: AppColors.textSecondary, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.12), borderRadius: BorderRadius.circular(100)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(LucideIcons.arrowUpRight, size: 12, color: AppColors.success),
                      const SizedBox(width: 4),
                      Text('12% more than last month', style: AppText.chip.copyWith(fontSize: 11, color: AppColors.success, letterSpacing: 0)),
                    ]),
                  ),
                ]),
              ),
            ]),

            // Summary cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: const [
                SummaryCardPurple(label: 'Total bills this month', amount: '1,702', cents: '.18', trailing: '5 bills'),
                SizedBox(height: 12),
                SummaryCardGreen(amount: '2,847', cents: '.60'),
              ]),
            ),

            const SizedBox(height: 28),

            // Upcoming
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                const SectionHeader(title: 'Upcoming bills', trailing: 'See all'),
                ...bills.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: BillRow(name: b.$1, due: b.$2, amount: b.$3, icon: b.$4, color: b.$5, statusLabel: b.$6, statusColor: b.$7),
                )),
              ]),
            ),
          ],
        ),

        // FAB
        Positioned(
          right: 24, bottom: 108,
          child: Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.5), blurRadius: 30, offset: const Offset(0, 10))],
            ),
            child: const Icon(LucideIcons.plus, color: Colors.white, size: 26),
          ),
        ),

        const Align(alignment: Alignment.bottomCenter, child: BottomNav(active: 'home')),
      ]),
    );
  }
}
