import 'package:equatable/equatable.dart';

class Holding extends Equatable {
  final String symbol;
  final int quantity;
  final double avgCost;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
  });

  double get invested => quantity * avgCost;

  double currentValue(double ltp) => quantity * ltp;

  double pnl(double ltp) => currentValue(ltp) - invested;

  double pnlPercent(double ltp) => invested != 0 ? (pnl(ltp) / invested) * 100 : 0.0;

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
