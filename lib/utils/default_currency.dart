import 'dart:io';
import 'dart:math' as math;

import 'package:billtracker/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    if (upper.contains('_GH')) return 'GHS';
    if (upper.contains('_KE')) return 'KES';
    if (upper.contains('_ZA')) return 'ZAR';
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

/// Curated ISO 4217 codes for pickers (income, bills, settings). Covers major economies + Africa/LatAm/Asia.
const commonCurrencyCodes = <String>[
  'AED',
  'ARS',
  'AUD',
  'BRL',
  'CAD',
  'CHF',
  'CLP',
  'CNY',
  'COP',
  'CZK',
  'DKK',
  'EGP',
  'EUR',
  'GBP',
  'GHS',
  'HKD',
  'HUF',
  'IDR',
  'ILS',
  'INR',
  'JPY',
  'KES',
  'KRW',
  'MXN',
  'MYR',
  'NGN',
  'NOK',
  'NZD',
  'PEN',
  'PHP',
  'PLN',
  'RON',
  'SAR',
  'SEK',
  'SGD',
  'THB',
  'TRY',
  'TWD',
  'USD',
  'XAF',
  'XOF',
  'ZAR',
];

/// Picks an ISO currency code. Uses [useRootNavigator] so it works above modal sheets.
///
/// Uses a plain [ListView] of rows (no [DropdownButtonFormField]) to avoid framework
/// dispose races that showed up as `'_dependents.isEmpty': is not true` on some devices.
Future<String?> pickCurrencyCodeDialog(
  BuildContext context, {
  required String initialCode,
}) async {
  final upper = initialCode.toUpperCase();
  final options = List<String>.from(commonCurrencyCodes);
  if (upper.isNotEmpty && !options.contains(upper)) {
    options.insert(0, upper);
  }
  final selected = options.contains(upper) ? upper : 'USD';

  return showDialog<String>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) {
      final maxH = MediaQuery.sizeOf(ctx).height * 0.55;
      return AlertDialog(
        title: Text('Currency', style: AppText.h1.copyWith(fontSize: 20)),
        content: SizedBox(
          width: double.maxFinite,
          height: math.min(420.0, maxH),
          child: ListView.builder(
            itemCount: options.length,
            itemBuilder: (context, index) {
              final c = options[index];
              var subtitle = c;
              try {
                final sym = NumberFormat.simpleCurrency(name: c).currencySymbol;
                subtitle = '$sym · $c';
              } catch (_) {
                subtitle = c;
              }
              final isSel = c == selected;
              return ListTile(
                leading: Icon(
                  isSel ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: Theme.of(ctx).colorScheme.primary,
                ),
                title: Text(c, style: AppText.body.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption),
                onTap: () => Navigator.pop(ctx, c),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: AppText.label.copyWith(color: Theme.of(ctx).colorScheme.primary))),
        ],
      );
    },
  );
}
