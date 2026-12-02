import 'package:equatable/equatable.dart';

/// Represents a currently held position in a single stock.
class Holding extends Equatable {
  /// The stock symbol (e.g. 'TCS').
  final String symbol;

  /// Number of shares currently held.
  final int quantity;

  /// Weighted average buy price per share.
  final double avgCost;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
  });

  /// Total amount originally invested: [quantity] × [avgCost].
  double get invested => quantity * avgCost;

  /// Current market value of the position given the latest traded price [ltp].
  double currentValue(double ltp) => quantity * ltp;

  /// Unrealised profit / loss at [ltp].
  double pnl(double ltp) => currentValue(ltp) - invested;

  /// P&L as a percentage of [invested].
  double pnlPercent(double ltp) =>
      invested != 0 ? (pnl(ltp) / invested) * 100 : 0.0;

  /// Returns a copy of this holding with the given fields replaced.
  Holding copyWith({
    String? symbol,
    int? quantity,
    double? avgCost,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
    );
  }

  @override
  List<Object?> get props => [symbol, quantity, avgCost];
}
