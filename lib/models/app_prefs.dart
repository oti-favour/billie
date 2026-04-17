import 'package:hive/hive.dart';

/// App-wide preferences: onboarding gate, reminder master switch, time-of-day,
/// and default offset for **new** bills (per-bill overrides stored on [Bill]).
class AppPrefs {
  const AppPrefs({
    this.onboardingCompleted = false,
    this.remindersEnabled = true,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.defaultReminderDaysBeforeDue = 1,
  });

  final bool onboardingCompleted;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;

  /// `null` means “none” for newly created bills; `1`, `3`, or `7` days before due.
  final int? defaultReminderDaysBeforeDue;

  AppPrefs copyWith({
    bool? onboardingCompleted,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    int? defaultReminderDaysBeforeDue,
    bool clearDefaultReminderDays = false,
  }) {
    return AppPrefs(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      defaultReminderDaysBeforeDue: clearDefaultReminderDays
          ? null
          : (defaultReminderDaysBeforeDue ?? this.defaultReminderDaysBeforeDue),
    );
  }
}

/// Hive adapter for [AppPrefs] (typeId 1).
class AppPrefsAdapter extends TypeAdapter<AppPrefs> {
  @override
  final int typeId = 1;

  @override
  AppPrefs read(BinaryReader reader) {
    return AppPrefs(
      onboardingCompleted: reader.readBool(),
      remindersEnabled: reader.readBool(),
      reminderHour: reader.readByte(),
      reminderMinute: reader.readByte(),
      defaultReminderDaysBeforeDue: reader.readBool() ? reader.readByte() : null,
    );
  }

  @override
  void write(BinaryWriter writer, AppPrefs obj) {
    writer.writeBool(obj.onboardingCompleted);
    writer.writeBool(obj.remindersEnabled);
    writer.writeByte(obj.reminderHour.clamp(0, 23));
    writer.writeByte(obj.reminderMinute.clamp(0, 59));
    final d = obj.defaultReminderDaysBeforeDue;
    writer.writeBool(d != null);
    if (d != null) writer.writeByte(d.clamp(1, 7));
  }
}
