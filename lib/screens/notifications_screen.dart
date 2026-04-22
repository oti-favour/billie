import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/in_app_notification.dart';
import 'package:billtracker/navigation/billie_routes.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/notifications_provider.dart';
import 'package:billtracker/screens/bill_form_screen.dart';
import 'package:billtracker/theme/billr_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  InAppNotificationTab _tab = InAppNotificationTab.all;

  (IconData icon, Color accent) _iconFor(InAppNotificationKind kind) {
    return switch (kind) {
      InAppNotificationKind.billDue => (LucideIcons.zap, AppColors.warning),
      InAppNotificationKind.overdue => (LucideIcons.calendarClock, AppColors.danger),
      InAppNotificationKind.budget => (LucideIcons.sparkles, AppColors.success),
      InAppNotificationKind.autopay => (LucideIcons.check, AppColors.primaryLight),
    };
  }

  void _onRowTap(InAppNotification n) {
    ref.read(inAppNotificationReadIdsProvider.notifier).markRead(n.id);
    final bid = n.billId;
    if (bid == null || !mounted) return;
    final bills = ref.read(billsProvider);
    Bill? bill;
    for (final b in bills) {
      if (b.id == bid) {
        bill = b;
        break;
      }
    }
    if (bill != null) showBillFormSheet(context, existing: bill);
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(inAppNotificationsProvider);
    final filtered = filterInAppNotifications(all, _tab);
    final topPad = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: topPad),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 8, 16),
            child: Row(
              children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => Navigator.of(context, rootNavigator: true).maybePop(),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.chevronLeft, size: 22, color: AppColors.textSecondary),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Notifications',
                    textAlign: TextAlign.center,
                    style: AppText.h1.copyWith(fontSize: 26, letterSpacing: -0.5, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton(
                  onPressed: all.any((n) => !n.read)
                      ? () {
                          final ids = all.where((n) => !n.read).map((n) => n.id);
                          ref.read(inAppNotificationReadIdsProvider.notifier).markAllRead(ids);
                        }
                      : null,
                  child: Text(
                    'Mark all read',
                    style: AppText.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _SegmentedTabs(
              tab: _tab,
              onChanged: (t) => setState(() => _tab = t),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'Nothing here yet',
                      style: AppText.body.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                    itemCount: filtered.length,
                    separatorBuilder: (context, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final n = filtered[i];
                      final ic = _iconFor(n.kind);
                      return _NotificationCard(
                        title: n.title,
                        body: n.body,
                        timeLabel: n.timeLabel,
                        read: n.read,
                        icon: ic.$1,
                        accent: ic.$2,
                        onTap: () => _onRowTap(n),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  const _SegmentedTabs({required this.tab, required this.onChanged});

  final InAppNotificationTab tab;
  final ValueChanged<InAppNotificationTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        children: [
          for (final t in InAppNotificationTab.values) ...[
            if (t != InAppNotificationTab.values.first) const SizedBox(width: 4),
            Expanded(
              child: _SegTab(
                label: switch (t) {
                  InAppNotificationTab.all => 'All',
                  InAppNotificationTab.unread => 'Unread',
                  InAppNotificationTab.alerts => 'Alerts',
                },
                selected: tab == t,
                onTap: () => onChanged(t),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegTab extends StatelessWidget {
  const _SegTab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(100),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppText.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.read,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String body;
  final String timeLabel;
  final bool read;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: read
            ? BorderSide.none
            : BorderSide(
                color: AppColors.primary.withValues(alpha: 0.55),
                width: 1,
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppText.title.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(timeLabel, style: AppText.caption.copyWith(fontSize: 11)),
                        if (!read) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(top: 4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      body,
                      style: AppText.body.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Push notifications inbox with Billr fade/slide transition.
///
/// Uses the [Navigator] above the tab [IndexedStack] so pushes work from any tab.
Future<void> openNotificationsScreen(BuildContext context) {
  return Navigator.of(context, rootNavigator: true).push<void>(billieFadeSlideRoute(const NotificationsScreen()));
}
