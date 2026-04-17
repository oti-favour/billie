import 'package:billtracker/models/bill.dart';
import 'package:billtracker/providers/billie_store_provider.dart';
import 'package:billtracker/services/notification_service.dart';
import 'package:billtracker/utils/bill_date_utils.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Initialized in `main()` before `runApp` so scheduling always hits a ready plugin.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw StateError('notificationServiceProvider must be overridden in ProviderScope from main()');
});

/// Source of truth for all bills; widgets call notifier methods instead of mutating lists directly.
final billsProvider = StateNotifierProvider<BillsNotifier, List<Bill>>((ref) {
  return BillsNotifier(ref);
});

class BillsNotifier extends StateNotifier<List<Bill>> {
  BillsNotifier(this._ref) : super(const []) {
    _bootstrap();
  }

  final Ref _ref;

  Future<void> _bootstrap() async {
    await reloadFromStore();
  }

  /// Re-reads Hive after destructive actions like “clear all data”.
  Future<void> reloadFromStore() async {
    final loaded = _ref.read(billieLocalStoreProvider).loadBills();
    state = loaded;
    await _rescheduleNotifications();
  }

  Future<void> _persistAndReschedule() async {
    final store = _ref.read(billieLocalStoreProvider);
    await store.saveAllBills(state);
    await _rescheduleNotifications();
  }

  Future<void> _rescheduleNotifications() async {
    final store = _ref.read(billieLocalStoreProvider);
    final prefs = store.loadAppPrefs();
    final user = store.loadUserProfile();
    await _ref.read(notificationServiceProvider).rescheduleAll(
          bills: state,
          prefs: prefs,
          currencyCode: user?.currencyCode ?? 'USD',
        );
  }

  Future<void> addBill(Bill bill) async {
    state = [...state, bill];
    await _persistAndReschedule();
  }

  Future<void> updateBill(Bill bill) async {
    state = [
      for (final b in state)
        if (b.id == bill.id) bill else b,
    ];
    await _persistAndReschedule();
  }

  Future<void> deleteBill(String id) async {
    state = [
      for (final b in state)
        if (b.id != id) b,
    ];
    await _persistAndReschedule();
  }

  /// Flips paid state; when marking paid we roll the due date forward for repeating bills.
  Future<void> togglePaid(String id) async {
    state = [
      for (final b in state)
        if (b.id == id)
          b.isPaid
              ? b.copyWith(isPaid: false)
              : b.copyWith(
                  isPaid: true,
                  nextDueDate: nextDueAfterPayment(
                    currentDue: b.nextDueDate,
                    frequency: b.frequency,
                  ),
                )
        else
          b,
    ];
    await _persistAndReschedule();
  }

  Future<void> markPaid(String id) async {
    final b = state.firstWhere((x) => x.id == id, orElse: () => throw StateError('bill'));
    if (b.isPaid) return;
    await togglePaid(id);
  }
}
