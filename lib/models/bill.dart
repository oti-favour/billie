import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

/// How often a bill repeats. Drives “next due date” when the user marks paid.
enum BillFrequency {
  monthly,
  weekly,
  yearly,
  oneTime,
}

/// One bill the user tracks. [nextDueDate] is the next occurrence (authoritative for reminders).
class Bill {
  Bill({
    String? id,
    required this.name,
    required this.amount,
    required this.nextDueDate,
    required this.frequency,
    required this.categoryId,
    this.isPaid = false,
    this.reminderDaysBeforeDue,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  final String name;
  final double amount;
  final DateTime nextDueDate;
  final BillFrequency frequency;
  final String categoryId;
  final bool isPaid;

  /// `null` = no notification for this bill; otherwise days before [nextDueDate] at prefs time.
  final int? reminderDaysBeforeDue;
  final DateTime createdAt;

  Bill copyWith({
    String? name,
    double? amount,
    DateTime? nextDueDate,
    BillFrequency? frequency,
    String? categoryId,
    bool? isPaid,
    int? reminderDaysBeforeDue,
    bool clearReminder = false,
  }) {
    return Bill(
      id: id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      nextDueDate: nextDueDate ?? this.nextDueDate,
      frequency: frequency ?? this.frequency,
      categoryId: categoryId ?? this.categoryId,
      isPaid: isPaid ?? this.isPaid,
      reminderDaysBeforeDue: clearReminder ? null : (reminderDaysBeforeDue ?? this.reminderDaysBeforeDue),
      createdAt: createdAt,
    );
  }
}

/// Hive adapter for [Bill] (typeId 3).
class BillAdapter extends TypeAdapter<Bill> {
  @override
  final int typeId = 3;

  @override
  Bill read(BinaryReader reader) {
    return Bill(
      id: reader.readString(),
      name: reader.readString(),
      amount: reader.readDouble(),
      nextDueDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      frequency: BillFrequency.values[reader.readByte()],
      categoryId: reader.readString(),
      isPaid: reader.readBool(),
      reminderDaysBeforeDue: reader.readBool() ? reader.readByte() : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, Bill obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.nextDueDate.millisecondsSinceEpoch);
    writer.writeByte(obj.frequency.index);
    writer.writeString(obj.categoryId);
    writer.writeBool(obj.isPaid);
    final r = obj.reminderDaysBeforeDue;
    writer.writeBool(r != null);
    if (r != null) writer.writeByte(r.clamp(0, 7));
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
