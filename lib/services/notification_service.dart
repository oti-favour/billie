import 'package:billtracker/models/app_prefs.dart';
import 'package:billtracker/models/bill.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Wraps `flutter_local_notifications` so the rest of the app deals with domain objects, not IDs.
///
/// Scheduling uses per-bill [Bill.reminderDaysBeforeDue] (null = no reminder) plus global time-of-day
/// from [AppPrefs] so we keep one simple “what time should pings land?” control in Settings.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Must run before scheduling; binds platform channels and loads timezone database.
  Future<void> init() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();

    final timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    await _plugin.initialize(settings);

    _initialized = true;
  }

  /// Called from onboarding (value-first) and optionally Settings so prompts stay contextual.
  Future<void> requestPermissionsIfNeeded() async {
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  int _notificationIdForBill(String billId) => billId.hashCode & 0x7fffffff;

  /// Rebuilds the schedule from scratch so we do not stack duplicate notifications after edits.
  Future<void> rescheduleAll({
    required List<Bill> bills,
    required AppPrefs prefs,
    required String currencyCode,
  }) async {
    if (!_initialized) return;

    await _plugin.cancelAll();

    if (!prefs.remindersEnabled) return;

    final now = tz.TZDateTime.now(tz.local);
    final moneyFmt = NumberFormat.simpleCurrency(name: currencyCode);

    for (final bill in bills) {
      if (bill.isPaid) continue;
      final days = bill.reminderDaysBeforeDue;
      if (days == null) continue;

      final fireDate = _nextReminderInstant(
        bill: bill,
        daysBeforeDue: days,
        reminderHour: prefs.reminderHour,
        reminderMinute: prefs.reminderMinute,
        from: now,
      );
      if (fireDate == null) continue;
      if (!fireDate.isAfter(now)) continue;

      final androidDetails = AndroidNotificationDetails(
        'bill_reminders',
        'Bill reminders',
        channelDescription: 'Reminders before bills are due',
        importance: Importance.high,
        priority: Priority.high,
      );
      const iosDetails = DarwinNotificationDetails();
      final details = NotificationDetails(android: androidDetails, iOS: iosDetails);

      await _plugin.zonedSchedule(
        _notificationIdForBill(bill.id),
        'Bill reminder: ${bill.name}',
        'Due ${_formatDue(bill.nextDueDate)} • ${moneyFmt.format(bill.amount)}',
        fireDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  tz.TZDateTime? _nextReminderInstant({
    required Bill bill,
    required int daysBeforeDue,
    required int reminderHour,
    required int reminderMinute,
    required tz.TZDateTime from,
  }) {
    final dueLocal = tz.TZDateTime.from(bill.nextDueDate, tz.local);
    final reminderDay = dueLocal.subtract(Duration(days: daysBeforeDue));
    final scheduled = tz.TZDateTime(
      tz.local,
      reminderDay.year,
      reminderDay.month,
      reminderDay.day,
      reminderHour,
      reminderMinute,
    );

    if (!scheduled.isAfter(from)) return null;
    return scheduled;
  }

  String _formatDue(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
