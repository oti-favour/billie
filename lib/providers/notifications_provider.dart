import 'package:billtracker/models/in_app_notification.dart';
import 'package:billtracker/providers/billie_store_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/providers/user_profile_provider.dart';
import 'package:billtracker/utils/in_app_notifications_from_bills.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hive-backed “read” ids for [inAppNotificationsProvider] rows (derived from bills).
final inAppNotificationReadIdsProvider =
    StateNotifierProvider<InAppNotificationReadIdsNotifier, Set<String>>((ref) {
  return InAppNotificationReadIdsNotifier(ref);
});

class InAppNotificationReadIdsNotifier extends StateNotifier<Set<String>> {
  InAppNotificationReadIdsNotifier(this._ref)
      : super(_ref.read(billieLocalStoreProvider).loadInAppNotificationReadIds());

  final Ref _ref;

  Future<void> markRead(String id) async {
    if (state.contains(id)) return;
    state = {...state, id};
    await _ref.read(billieLocalStoreProvider).saveInAppNotificationReadIds(state);
  }

  Future<void> markAllRead(Iterable<String> ids) async {
    final add = ids.where((id) => !state.contains(id)).toList();
    if (add.isEmpty) return;
    state = {...state, ...add};
    await _ref.read(billieLocalStoreProvider).saveInAppNotificationReadIds(state);
  }
}

/// In-app inbox derived from unpaid bills (overdue or due within 3 days).
final inAppNotificationsProvider = Provider<List<InAppNotification>>((ref) {
  final bills = ref.watch(billsProvider);
  final readIds = ref.watch(inAppNotificationReadIdsProvider);
  final currency = ref.watch(userProfileProvider)?.currencyCode ?? 'USD';
  return buildInAppNotificationsFromBills(bills, readIds, currency);
});

final unreadInAppNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(inAppNotificationsProvider).where((n) => !n.read).length;
});

/// First unread bill alert for the floating toast (overdue or due-soon).
final featuredAlertInAppNotificationProvider = Provider<InAppNotification?>((ref) {
  for (final n in ref.watch(inAppNotificationsProvider)) {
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
