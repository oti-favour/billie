/// In-app notification row (inbox / toast). Distinct from OS [NotificationService] schedules.
enum InAppNotificationKind {
  billDue,
  overdue,
  budget,
  autopay,
}

extension InAppNotificationKindX on InAppNotificationKind {
  /// Shown under the **Alerts** tab (due / overdue only).
  bool get isAlert => this == InAppNotificationKind.billDue || this == InAppNotificationKind.overdue;
}

class InAppNotification {
  const InAppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.read,
    required this.kind,
    this.billId,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool read;
  final InAppNotificationKind kind;

  /// When set, row tap can open [showBillFormSheet] for this bill.
  final String? billId;

  InAppNotification copyWith({bool? read}) => InAppNotification(
        id: id,
        title: title,
        body: body,
        timeLabel: timeLabel,
        read: read ?? this.read,
        kind: kind,
        billId: billId,
      );
}
