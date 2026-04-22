import 'package:billtracker/models/bill.dart';
import 'package:billtracker/models/in_app_notification.dart';
import 'package:billtracker/utils/bill_urgency.dart' show daysUntilDue;
import 'package:billtracker/utils/money_format.dart';
import 'package:intl/intl.dart';

/// Builds inbox rows from unpaid bills that are overdue or due within [dueSoonMaxDays] (inclusive).
List<InAppNotification> buildInAppNotificationsFromBills(
  List<Bill> bills,
  Set<String> readIds,
  String currencyCode, {
  int dueSoonMaxDays = 3,
}) {
  final candidates = <Bill>[];
  for (final b in bills) {
    if (b.isPaid) continue;
    final d = daysUntilDue(b.nextDueDate);
    if (d < 0 || d <= dueSoonMaxDays) {
      candidates.add(b);
    }
  }
  candidates.sort((a, b) {
    final da = daysUntilDue(a.nextDueDate);
    final db = daysUntilDue(b.nextDueDate);
    final aOver = da < 0;
    final bOver = db < 0;
    if (aOver != bOver) return aOver ? -1 : 1;
    return a.nextDueDate.compareTo(b.nextDueDate);
  });

  final dueFmt = DateFormat.MMMd();
  final out = <InAppNotification>[];
  for (final b in candidates) {
    final d = daysUntilDue(b.nextDueDate);
    final amountStr = formatMoneyAdaptive(currencyCode, b.amount);
    final dateLabel = dueFmt.format(b.nextDueDate);
    if (d < 0) {
      final daysPast = -d;
      final id = 'bill_overdue_${b.id}';
      out.add(
        InAppNotification(
          id: id,
          title: '${b.name} is overdue',
          body: '$daysPast ${daysPast == 1 ? 'day' : 'days'} past due · $amountStr',
          timeLabel: dateLabel,
          read: readIds.contains(id),
          kind: InAppNotificationKind.overdue,
          billId: b.id,
        ),
      );
    } else {
      final id = 'bill_dueSoon_${b.id}';
      final title = switch (d) {
        0 => '${b.name} due today',
        1 => '${b.name} due tomorrow',
        _ => '${b.name} due in $d days',
      };
      out.add(
        InAppNotification(
          id: id,
          title: title,
          body: '$amountStr · Pay on time to avoid late fee',
          timeLabel: dateLabel,
          read: readIds.contains(id),
          kind: InAppNotificationKind.billDue,
          billId: b.id,
        ),
      );
    }
  }
  return out;
}
