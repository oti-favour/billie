import 'package:billtracker/models/bill.dart';
import 'package:billtracker/utils/bill_date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('nextDueAfterPayment', () {
    test('monthly rolls and clamps Jan 31 to Feb 28 in non-leap years', () {
      final d = DateTime(2025, 1, 31);
      final next = nextDueAfterPayment(currentDue: d, frequency: BillFrequency.monthly);
      expect(next, DateTime(2025, 2, 28));
    });

    test('weekly adds 7 days', () {
      final d = DateTime(2025, 4, 10);
      final next = nextDueAfterPayment(currentDue: d, frequency: BillFrequency.weekly);
      expect(next, DateTime(2025, 4, 17));
    });

    test('yearly advances one calendar year with clamp', () {
      final d = DateTime(2024, 2, 29);
      final next = nextDueAfterPayment(currentDue: d, frequency: BillFrequency.yearly);
      expect(next, DateTime(2025, 2, 28));
    });

    test('one-time stays anchored', () {
      final d = DateTime(2025, 6, 1);
      final next = nextDueAfterPayment(currentDue: d, frequency: BillFrequency.oneTime);
      expect(next, d);
    });
  });
}
