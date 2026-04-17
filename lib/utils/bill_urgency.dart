import 'package:billtracker/models/bill.dart';

/// Visual urgency for bill cards (paid vs due-soon vs overdue).
enum BillUrgency {
  paid,
  dueSoon,
  overdue,
  ok,
}

/// Computes [BillUrgency] using calendar-day comparison in local time.
BillUrgency billUrgency(Bill bill) {
  if (bill.isPaid) return BillUrgency.paid;
  final today = DateTime.now();
  final startToday = DateTime(today.year, today.month, today.day);
  final due = DateTime(bill.nextDueDate.year, bill.nextDueDate.month, bill.nextDueDate.day);
  final diff = due.difference(startToday).inDays;
  if (diff < 0) return BillUrgency.overdue;
  if (diff <= 3) return BillUrgency.dueSoon;
  return BillUrgency.ok;
}

int daysUntilDue(DateTime nextDueDate) {
  final today = DateTime.now();
  final startToday = DateTime(today.year, today.month, today.day);
  final due = DateTime(nextDueDate.year, nextDueDate.month, nextDueDate.day);
  return due.difference(startToday).inDays;
}
