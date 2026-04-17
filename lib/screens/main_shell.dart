import 'package:billtracker/navigation/billie_routes.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/screens/bill_form_screen.dart';
import 'package:billtracker/screens/bill_list_screen.dart';
import 'package:billtracker/screens/dashboard_screen.dart';
import 'package:billtracker/screens/insights_screen.dart';
import 'package:billtracker/screens/settings_screen.dart';
import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Bottom navigation: Phosphor duotone/fill for active states + pill highlight + purple top hairline.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final index = ref.watch(shellTabIndexProvider);

        final body = IndexedStack(
          index: index,
          children: const [
            DashboardScreen(),
            BillListScreen(),
            InsightsScreen(),
            SettingsScreen(),
          ],
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          body: body,
          floatingActionButton: (index == 0 || index == 1)
              ? FloatingActionButton(
                  onPressed: () => Navigator.of(context).push<void>(
                        billieFadeSlideRoute(const BillFormScreen()),
                      ),
                  child: PhosphorIcon(PhosphorIconsFill.plus, color: AppColors.textPrimary, size: 26),
                )
              : null,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              border: Border(
                top: BorderSide(color: AppColors.primary.withValues(alpha: 0.35), width: 1),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 20,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                      label: 'Dashboard',
                      iconRegular: PhosphorIconsRegular.house,
                      iconActive: PhosphorIconsFill.house,
                      selected: index == 0,
                      onTap: () => ref.read(shellTabIndexProvider.notifier).state = 0,
                    ),
                    _NavItem(
                      label: 'Bills',
                      iconRegular: PhosphorIconsRegular.receipt,
                      iconActive: PhosphorIconsFill.receipt,
                      selected: index == 1,
                      onTap: () => ref.read(shellTabIndexProvider.notifier).state = 1,
                    ),
                    _NavItem(
                      label: 'Insights',
                      iconRegular: PhosphorIconsRegular.chartPie,
                      iconActive: PhosphorIconsFill.chartPie,
                      selected: index == 2,
                      onTap: () => ref.read(shellTabIndexProvider.notifier).state = 2,
                    ),
                    _NavItem(
                      label: 'Settings',
                      iconRegular: PhosphorIconsRegular.gearSix,
                      iconActive: PhosphorIconsFill.gearSix,
                      selected: index == 3,
                      onTap: () => ref.read(shellTabIndexProvider.notifier).state = 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.iconRegular,
    required this.iconActive,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData iconRegular;
  final IconData iconActive;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.secondary : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedScale(
        // Tiny scale nudge on selection so tab switches feel tactile (requested micro-motion).
        scale: selected ? 1.06 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary.withValues(alpha: 0.22) : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: PhosphorIcon(
                  selected ? iconActive : iconRegular,
                  color: color,
                  size: 26,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
