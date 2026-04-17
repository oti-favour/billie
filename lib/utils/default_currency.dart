import 'dart:io';

/// Best-effort ISO 4217 code from the OS locale (e.g. `en_GB` → GBP).
///
/// Onboarding defaults to this so first-run currency matches expectations without GPS.
String defaultCurrencyCodeFromPlatform() {
  try {
    final tag = Platform.localeName;
    final upper = tag.toUpperCase();
    if (upper.contains('_GB') || upper.endsWith('-GB')) return 'GBP';
    if (upper.contains('_EU') || upper.contains('_DE') || upper.contains('_FR') || upper.contains('_IT')) {
      return 'EUR';
    }
    if (upper.contains('_NG')) return 'NGN';
    if (upper.contains('_CA')) return 'CAD';
    if (upper.contains('_AU')) return 'AUD';
    if (upper.contains('_JP')) return 'JPY';
    if (upper.contains('_IN')) return 'INR';
    if (upper.contains('_US') || upper.startsWith('EN')) return 'USD';
  } catch (_) {
    // Non-IO platforms (rare tests): fall through.
  }
  return 'USD';
}

/// Curated list for onboarding / settings dropdowns (ISO codes).
const commonCurrencyCodes = <String>[
  'USD',
  'EUR',
  'GBP',
  'CAD',
  'AUD',
  'JPY',
  'INR',
  'NGN',
  'ZAR',
  'MXN',
  'BRL',
  'CHF',
  'SEK',
  'NOK',
  'DKK',
  'NZD',
  'SGD',
  'HKD',
];
