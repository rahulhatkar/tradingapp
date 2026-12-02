import 'package:equatable/equatable.dart';

/// A single price update emitted by the mock market feed for one stock symbol.
class StockTick extends Equatable {
  /// The stock symbol this tick belongs to (e.g. 'RELIANCE').
  final String symbol;

  /// The latest traded price for this tick.
  final double price;

  /// The price immediately before this tick, used to determine direction.
  final double prevPrice;

  /// Wall-clock time when this tick was generated.
  final DateTime timestamp;

  const StockTick({
    required this.symbol,
    required this.price,
    required this.prevPrice,
    required this.timestamp,
  });

  /// Absolute price change relative to [prevPrice].
  double get change => price - prevPrice;

  /// Percentage change relative to [prevPrice].
  double get changePercent => prevPrice != 0 ? (change / prevPrice) * 100 : 0.0;

  /// True when the price moved up or stayed flat.
  bool get isUp => price >= prevPrice;

  @override
  List<Object?> get props => [symbol, price, prevPrice, timestamp];
}
