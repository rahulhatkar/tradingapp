import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

final _priceFormatter = NumberFormat('#,##,##0.00', 'en_IN');
final _largeFormatter = NumberFormat('#,##,##0.00', 'en_IN');
final _percentFormatter = NumberFormat('+0.00;-0.00', 'en_IN');

/// Format a price value with ₹ symbol
String formatPrice(double value) {
  return '₹${_priceFormatter.format(value)}';
}

/// Format change with sign and ₹ symbol
String formatChange(double value) {
  final formatted = _priceFormatter.format(value.abs());
  return value >= 0 ? '+₹$formatted' : '-₹$formatted';
}

/// Format percentage with sign
String formatPercent(double value) {
  return '${_percentFormatter.format(value)}%';
}

/// Format large amounts (portfolio value etc.)
String formatAmount(double value) {
  return '₹${_largeFormatter.format(value)}';
}

/// Format change amount with sign for P&L
String formatPnL(double value) {
  if (value >= 0) {
    return '+₹${_priceFormatter.format(value)}';
  } else {
    return '-₹${_priceFormatter.format(value.abs())}';
  }
}

/// Multiply using Decimal to avoid floating-point drift
double preciseMultiply(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da * db).toDouble();
}

/// Subtract using Decimal
double preciseSubtract(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da - db).toDouble();
}

/// Add using Decimal
double preciseAdd(double a, double b) {
  final da = Decimal.parse(a.toStringAsFixed(6));
  final db = Decimal.parse(b.toStringAsFixed(6));
  return (da + db).toDouble();
}

/// Compute weighted average cost
double computeAvgCost(
    int existingQty, double existingAvg, int newQty, double newPrice) {
  final totalCost = preciseAdd(
    preciseMultiply(existingQty.toDouble(), existingAvg),
    preciseMultiply(newQty.toDouble(), newPrice),
  );
  final totalQty = existingQty + newQty;
  if (totalQty == 0) return 0.0;
  // Use standard double division; precision is acceptable here (cents level)
  return totalCost / totalQty;
}
