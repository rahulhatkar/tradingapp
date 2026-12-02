import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

// ── Number formatters ─────────────────────────────────────────────────────────

/// Indian-locale formatter for prices (e.g. ₹1,23,456.78).
final _priceFormatter = NumberFormat('#,##,##0.00', 'en_IN');

/// Same formatter reused for large portfolio amounts.
final _largeFormatter = NumberFormat('#,##,##0.00', 'en_IN');

/// Signed percentage formatter (e.g. +1.23% / -0.45%).
final _percentFormatter = NumberFormat('+0.00;-0.00', 'en_IN');

// ── Public formatting helpers ─────────────────────────────────────────────────

/// Formats [value] as a price with the ₹ symbol (e.g. ₹2,850.00).
String formatPrice(double value) {
  return '₹${_priceFormatter.format(value)}';
}

/// Formats [value] as a signed absolute change with ₹ symbol
/// (e.g. +₹12.50 / -₹7.00).
String formatChange(double value) {
  final formatted = _priceFormatter.format(value.abs());
  return value >= 0 ? '+₹$formatted' : '-₹$formatted';
}

/// Formats [value] as a signed percentage (e.g. +1.23% / -0.45%).
String formatPercent(double value) {
  return '${_percentFormatter.format(value)}%';
}

/// Formats [value] as a large amount with the ₹ symbol (e.g. ₹10,00,000.00).
String formatAmount(double value) {
  return '₹${_largeFormatter.format(value)}';
}

/// Formats [value] as a signed P&L amount (e.g. +₹1,234.56 / -₹500.00).
String formatPnL(double value) {
  if (value >= 0) {
    return '+₹${_priceFormatter.format(value)}';
  } else {
    return '-₹${_priceFormatter.format(value.abs())}';
  }
}

// ── Precise arithmetic helpers ────────────────────────────────────────────────
// All monetary calculations go through Decimal to avoid floating-point drift.

/// Returns [a] × [b] without floating-point rounding artefacts.
double preciseMultiply(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da * db).toDouble();
}

/// Returns [a] − [b] without floating-point rounding artefacts.
double preciseSubtract(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da - db).toDouble();
}

/// Returns [a] + [b] without floating-point rounding artefacts.
double preciseAdd(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da + db).toDouble();
}

/// Computes the weighted average cost after adding [newQty] shares at [newPrice]
/// to an existing position of [existingQty] shares at [existingAvg].
///
/// Uses [preciseMultiply] and [preciseAdd] internally to avoid drift.
double computeAvgCost(
    int existingQty, double existingAvg, int newQty, double newPrice) {
  final totalCost = preciseAdd(
    preciseMultiply(existingQty.toDouble(), existingAvg),
    preciseMultiply(newQty.toDouble(), newPrice),
  );
  final totalQty = existingQty + newQty;
  if (totalQty == 0) return 0.0;
  return totalCost / totalQty;
}
