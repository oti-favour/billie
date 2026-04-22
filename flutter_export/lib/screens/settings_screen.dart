import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/bottom_nav.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(children: [
        ListView(padding: const EdgeInsets.only(bottom: 120), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Text('Settings', style: AppText.h1.copyWith(fontSize: 26)),
          ),
          // Profile card
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.card, Color(0xFF2A1A4A)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.primaryLight.withOpacity(0.15)),
              ),
              child: Row(children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: Text('AM', style: AppText.title.copyWith(fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Alex Morgan', style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('alex.morgan@email.com', style: AppText.caption.copyWith(fontSize: 11)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primaryLight.withOpacity(0.18), borderRadius: BorderRadius.circular(100)),
                    child: Text('PRO MEMBER', style: AppText.chip.copyWith(color: AppColors.primaryLight, fontSize: 9, letterSpacing: 0.5)),
                  ),
                ])),
              ]),
            ),
          ),

          _section('PROFILE', const [
            ChevronRow(icon: LucideIcons.user, label: 'Full name', value: 'Alex Morgan'),
            ChevronRow(icon: LucideIcons.mail, label: 'Email', value: 'alex.morgan@email.com'),
            ChevronRow(icon: LucideIcons.dollarSign, label: 'Monthly income', value: '\$4,550.00', color: AppColors.success),
          ]),
          _section('REMINDERS', const [
            ChevronRow(icon: LucideIcons.bell, label: 'Push notifications', toggle: true, on: true),
            ChevronRow(icon: LucideIcons.clock, label: 'Remind me', value: '2 days before due', color: AppColors.warning),
            ChevronRow(icon: LucideIcons.calendar, label: 'Weekly summary', toggle: true, on: true, color: AppColors.primary),
          ]),
          _section('DATA', const [
            ChevronRow(icon: LucideIcons.download, label: 'Export data', value: 'CSV or JSON'),
            ChevronRow(icon: LucideIcons.trash2, label: 'Clear history', color: AppColors.danger),
            ChevronRow(icon: LucideIcons.logOut, label: 'Sign out', color: AppColors.danger),
          ]),
        ]),
        const Align(alignment: Alignment.bottomCenter, child: BottomNav(active: 'settings')),
      ]),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppText.chip.copyWith(fontSize: 11, letterSpacing: 1, color: AppColors.textSecondary)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
          child: Column(children: List.generate(rows.length, (i) => Container(
            decoration: BoxDecoration(border: i == 0 ? null : Border(top: BorderSide(color: Colors.white.withOpacity(0.04)))),
            child: rows[i],
          ))),
        ),
      ]),
    );
  }
}
