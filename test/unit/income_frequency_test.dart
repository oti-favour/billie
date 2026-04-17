import 'package:billtracker/models/income_frequency.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('monthlyIncomeEquivalent', () {
    test('weekly multiplies by 52/12', () {
      expect(monthlyIncomeEquivalent(1200, IncomeFrequency.weekly), closeTo(5200, 0.001));
    });

    test('monthly passes through', () {
      expect(monthlyIncomeEquivalent(3000, IncomeFrequency.monthly), 3000);
    });
  });
}
