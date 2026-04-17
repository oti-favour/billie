import 'package:hive/hive.dart';
import 'package:billtracker/models/income_frequency.dart';

/// Persisted household profile: used for greetings, currency formatting, and
/// “money left after bills” math on Dashboard / Insights.
class UserProfile {
  UserProfile({
    required this.firstName,
    required this.incomeAmount,
    required this.incomeFrequency,
    required this.currencyCode,
  });

  final String firstName;
  final double incomeAmount;
  final IncomeFrequency incomeFrequency;

  /// ISO 4217 code (e.g. USD, EUR) for `intl` currency formatting.
  final String currencyCode;

  UserProfile copyWith({
    String? firstName,
    double? incomeAmount,
    IncomeFrequency? incomeFrequency,
    String? currencyCode,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      incomeAmount: incomeAmount ?? this.incomeAmount,
      incomeFrequency: incomeFrequency ?? this.incomeFrequency,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }
}

/// Hive adapter for [UserProfile] (typeId 0).
class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 0;

  @override
  UserProfile read(BinaryReader reader) {
    return UserProfile(
      firstName: reader.readString(),
      incomeAmount: reader.readDouble(),
      incomeFrequency: IncomeFrequency.values[reader.readByte()],
      currencyCode: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer.writeString(obj.firstName);
    writer.writeDouble(obj.incomeAmount);
    writer.writeByte(obj.incomeFrequency.index);
    writer.writeString(obj.currencyCode);
  }
}
