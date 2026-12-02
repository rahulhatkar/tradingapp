import 'package:equatable/equatable.dart';

class StockTick extends Equatable {
  final String symbol;
  final double price;
  final double prevPrice;
  final DateTime timestamp;

  const StockTick({
    required this.symbol,
    required this.price,
    required this.prevPrice,
    required this.timestamp,
  });

  double get change => price - prevPrice;
  double get changePercent => prevPrice != 0 ? (change / prevPrice) * 100 : 0.0;
  bool get isUp => price >= prevPrice;

  @override
  List<Object?> get props => [symbol, price, prevPrice, timestamp];
}
