import 'package:billtracker/models/in_app_notification.dart';
import 'package:billtracker/providers/notifications_provider.dart';
import 'package:billtracker/screens/bill_list_screen.dart';
import 'package:billtracker/screens/dashboard_screen.dart';
import 'package:billtracker/screens/insights_screen.dart';
import 'package:billtracker/screens/notifications_screen.dart';
import 'package:billtracker/screens/settings_screen.dart';
import 'package:billtracker/providers/shell_tab_provider.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:billtracker/widgets/notification_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Root shell: each tab screen includes the Billr pill [BottomNav] + FAB where designed.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  /// Hides the floating toast until the featured row changes (e.g. marked read) or user clears it.
  String? _dismissedToastForId;

  @override
  Widget build(BuildContext context) {
    final featured = ref.watch(featuredAlertInAppNotificationProvider);

    ref.listen<InAppNotification?>(featuredAlertInAppNotificationProvider, (previous, next) {
      if (previous?.id != next?.id) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _dismissedToastForId = null);
        });
      }
    });

    final index = ref.watch(shellTabIndexProvider);
    final topToast = MediaQuery.paddingOf(context).top + 8;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(
            index: index,
            children: const [
              DashboardScreen(),
              BillListScreen(),
              InsightsScreen(),
              SettingsScreen(),
            ],
          ),
          if (featured != null && _dismissedToastForId != featured.id)
            Positioned(
              left: 24,
              right: 24,
              top: topToast,
              child: NotificationToast(
                title: featured.title,
                subtitle: featured.body,
                onView: () {
                  HapticFeedback.selectionClick();
                  openNotificationsScreen(context);
                },
                onTap: () {
                  HapticFeedback.selectionClick();
                  openNotificationsScreen(context);
                },
                onDismiss: () {
                  HapticFeedback.lightImpact();
                  setState(() => _dismissedToastForId = featured.id);
                },
              ),
            ),
        ],
      ),
    );
  }
}
