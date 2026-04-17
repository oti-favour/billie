import 'package:billtracker/models/income_frequency.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:billtracker/providers/billie_store_provider.dart';
import 'package:billtracker/providers/bills_provider.dart';
import 'package:billtracker/utils/default_currency.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Logged-in household profile; `null` until onboarding captures at least a name (or first save).
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
  return UserProfileNotifier(ref);
});

class UserProfileNotifier extends StateNotifier<UserProfile?> {
  UserProfileNotifier(this._ref) : super(null) {
    reloadFromStore();
  }

  final Ref _ref;

  void reloadFromStore() {
    state = _ref.read(billieLocalStoreProvider).loadUserProfile();
  }

  /// Seeds a profile when none exists (onboarding step 5 onward).
  Future<void> ensureProfile({
    String? firstName,
    String? currencyCode,
    double? incomeAmount,
    IncomeFrequency? incomeFrequency,
  }) async {
    final existing = state ?? UserProfile(firstName: '', incomeAmount: 0, incomeFrequency: IncomeFrequency.monthly, currencyCode: defaultCurrencyCodeFromPlatform());
    final next = existing.copyWith(
      firstName: firstName ?? existing.firstName,
      currencyCode: currencyCode ?? existing.currencyCode,
      incomeAmount: incomeAmount ?? existing.incomeAmount,
      incomeFrequency: incomeFrequency ?? existing.incomeFrequency,
    );
    await _persist(next);
  }

  Future<void> setProfile(UserProfile profile) => _persist(profile);

  Future<void> _persist(UserProfile profile) async {
    state = profile;
    final store = _ref.read(billieLocalStoreProvider);
    await store.saveUserProfile(profile);
    final prefs = store.loadAppPrefs();
    final bills = store.loadBills();
    await _ref.read(notificationServiceProvider).rescheduleAll(
          bills: bills,
          prefs: prefs,
          currencyCode: profile.currencyCode,
        );
  }
}
