import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/bill_category.dart';
import 'package:billtracker/models/user_profile.dart';
import 'package:billtracker/services/hive_bootstrap.dart';
import 'package:hive_flutter/hive_flutter.dart';

const _appPrefsKey = 'prefs';
const _inAppNotifReadIdsKey = 'read_ids';
const _userProfileKey = 'profile';

/// Central local persistence for Billie (Hive boxes opened in [initBillieHive]).
class BillieLocalStore {
  Box<AppPrefs> get _app => Hive.box<AppPrefs>(HiveBoxes.app);
  Box<UserProfile> get _user => Hive.box<UserProfile>(HiveBoxes.user);
  Box<Bill> get _bills => Hive.box<Bill>(HiveBoxes.bills);
  Box<BillCategoryEntry> get _categories => Hive.box<BillCategoryEntry>(HiveBoxes.categories);
  Box<dynamic> get _inAppNotifReads => Hive.box(HiveBoxes.inAppNotifReads);

  AppPrefs loadAppPrefs() => _app.get(_appPrefsKey) ?? const AppPrefs();

  Future<void> saveAppPrefs(AppPrefs prefs) => _app.put(_appPrefsKey, prefs);

  UserProfile? loadUserProfile() => _user.get(_userProfileKey);

  Future<void> saveUserProfile(UserProfile profile) => _user.put(_userProfileKey, profile);

  List<Bill> loadBills() => _bills.values.toList();

  Future<void> saveBill(Bill bill) => _bills.put(bill.id, bill);

  Future<void> deleteBill(String id) => _bills.delete(id);

  Future<void> saveAllBills(List<Bill> bills) async {
    await _bills.clear();
    for (final b in bills) {
      await _bills.put(b.id, b);
    }
  }

  List<BillCategoryEntry> loadCategories() => _categories.values.toList();

  Future<void> saveCategory(BillCategoryEntry c) => _categories.put(c.id, c);

  Future<void> deleteCategory(String id) => _categories.delete(id);

  /// Persisted “read” flags for derived in-app notifications ([buildInAppNotificationsFromBills] ids).
  Set<String> loadInAppNotificationReadIds() {
    final raw = _inAppNotifReads.get(_inAppNotifReadIdsKey);
    if (raw is! List) return {};
    return raw.map((e) => e.toString()).toSet();
  }

  Future<void> saveInAppNotificationReadIds(Set<String> ids) async {
    await _inAppNotifReads.put(_inAppNotifReadIdsKey, ids.toList());
  }
}
