import 'package:billtracker/models/in_app_notification.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<InAppNotification> _seedNotifications() => const [
      InAppNotification(
        id: 'n1',
        title: 'Electricity due tomorrow',
        body: r'$84.20 · Pay on time to avoid late fee',
        timeLabel: 'Now',
        read: false,
        kind: InAppNotificationKind.billDue,
      ),
      InAppNotification(
        id: 'n2',
        title: 'Netflix is overdue',
        body: r'2 days past due · $15.49',
        timeLabel: '2h ago',
        read: false,
        kind: InAppNotificationKind.overdue,
      ),
      InAppNotification(
        id: 'n3',
        title: r"You’re $312 under budget",
        body: 'Great week, Alex — keep it up',
        timeLabel: 'Yesterday',
        read: true,
        kind: InAppNotificationKind.budget,
      ),
      InAppNotification(
        id: 'n4',
        title: 'Spotify paid automatically',
        body: r'Auto-pay linked · $9.99',
        timeLabel: '2d ago',
        read: true,
        kind: InAppNotificationKind.autopay,
      ),
    ];

final notificationsProvider = StateNotifierProvider<InAppNotificationsNotifier, List<InAppNotification>>((ref) {
  return InAppNotificationsNotifier();
});

class InAppNotificationsNotifier extends StateNotifier<List<InAppNotification>> {
  InAppNotificationsNotifier() : super(_seedNotifications());

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(read: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(read: true)];
  }
}

final unreadInAppNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).where((n) => !n.read).length;
});

/// First unread due/overdue row for the dashboard toast.
final featuredAlertInAppNotificationProvider = Provider<InAppNotification?>((ref) {
  for (final n in ref.watch(notificationsProvider)) {
    if (!n.read && n.kind.isAlert) return n;
  }
  return null;
});

enum InAppNotificationTab { all, unread, alerts }

List<InAppNotification> filterInAppNotifications(List<InAppNotification> all, InAppNotificationTab tab) {
  return switch (tab) {
    InAppNotificationTab.all => all,
    InAppNotificationTab.unread => all.where((n) => !n.read).toList(),
    InAppNotificationTab.alerts => all.where((n) => n.kind.isAlert).toList(),
  };
}
