import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/providers/billie_store_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Global reminder defaults + onboarding completion flag.
final appPrefsProvider = StateNotifierProvider<AppPrefsNotifier, AppPrefs>((ref) {
  return AppPrefsNotifier(ref);
});

class AppPrefsNotifier extends StateNotifier<AppPrefs> {
  AppPrefsNotifier(this._ref) : super(const AppPrefs()) {
    reloadFromStore();
  }

  final Ref _ref;

  void reloadFromStore() {
    state = _ref.read(billieLocalStoreProvider).loadAppPrefs();
  }

  Future<void> set(AppPrefs next) async {
    state = next;
    final store = _ref.read(billieLocalStoreProvider);
    await store.saveAppPrefs(next);
    final bills = store.loadBills();
    final user = store.loadUserProfile();
    await _ref.read(notificationServiceProvider).rescheduleAll(
          bills: bills,
          prefs: next,
          currencyCode: user?.currencyCode ?? 'USD',
        );
  }

  Future<void> updateOnboardingCompleted(bool completed) async {
    await set(state.copyWith(onboardingCompleted: completed));
  }
}
