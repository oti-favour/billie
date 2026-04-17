/// How the user entered their income during onboarding / settings.
///
/// Dashboard and insights compare bills against a **monthly** figure, so weekly
/// income is converted using: `weeklyAmount * 52 / 12` (documented where used).
enum IncomeFrequency {
  weekly,
  monthly,
}

/// Converts [amount] to an approximate monthly figure for budgeting views.
double monthlyIncomeEquivalent(double amount, IncomeFrequency frequency) {
  switch (frequency) {
    case IncomeFrequency.weekly:
      // 52 weeks per year, averaged across 12 months — stable for month-to-month UI.
      return amount * 52 / 12;
    case IncomeFrequency.monthly:
      return amount;
  }
}
