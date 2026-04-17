import 'package:billtracker/models/bill.dart';

/// Pure date math helpers for advancing bills when users mark them paid.

/// Adds calendar months while clamping the day (e.g. Jan 31 + 1 month → Feb 28).
DateTime addCalendarMonths(DateTime date, int monthsToAdd) {
  final year = date.year + ((date.month - 1 + monthsToAdd) ~/ 12);
  final month = ((date.month - 1 + monthsToAdd) % 12) + 1;
  final lastDayOfTargetMonth = DateTime(year, month + 1, 0).day;
  final day = date.day.clamp(1, lastDayOfTargetMonth);
  return DateTime(year, month, day, date.hour, date.minute, date.second, date.millisecond, date.microsecond);
}

/// Adds calendar years with the same month/day clamp behavior as monthly rolls.
DateTime addCalendarYears(DateTime date, int yearsToAdd) {
  return addCalendarMonths(date, yearsToAdd * 12);
}

/// Computes the next due date after the user marks a bill paid.
DateTime nextDueAfterPayment({
  required DateTime currentDue,
  required BillFrequency frequency,
}) {
  switch (frequency) {
    case BillFrequency.monthly:
      return addCalendarMonths(currentDue, 1);
    case BillFrequency.weekly:
      return currentDue.add(const Duration(days: 7));
    case BillFrequency.yearly:
      return addCalendarYears(currentDue, 1);
    case BillFrequency.oneTime:
      return currentDue;
  }
}
