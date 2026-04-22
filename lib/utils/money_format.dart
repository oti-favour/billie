import 'package:intl/intl.dart';

/// Formats [value] in [currencyCode] with fewer decimals when the amount is a whole number.
String formatMoneyAdaptive(String currencyCode, double value) {
  final rounded = value.roundToDouble();
  if ((value - rounded).abs() < 1e-6) {
    return NumberFormat.simpleCurrency(name: currencyCode, decimalDigits: 0).format(value);
  }
  return NumberFormat.simpleCurrency(name: currencyCode).format(value);
}

/// Body after leading currency symbol, split into integer grouping + fractional suffix (e.g. `.00`).
(String main, String fraction) currencyMainFractionParts(
  NumberFormat symbolFmt,
  String currencyCode,
  double value,
) {
  final full = formatMoneyAdaptive(currencyCode, value).trim();
  var body = full;
  final sym = symbolFmt.currencySymbol;
  if (sym.isNotEmpty && body.startsWith(sym)) {
    body = body.substring(sym.length).trimLeft();
  }
  final sep = body.contains('.')
      ? '.'
      : (body.contains(',') && RegExp(r',\d{2}$').hasMatch(body) ? ',' : null);
  if (sep == null) return (body, '');
  final idx = body.lastIndexOf(sep);
  if (idx < 0 || idx >= body.length - 1) return (body, '');
  return (body.substring(0, idx), body.substring(idx));
}
