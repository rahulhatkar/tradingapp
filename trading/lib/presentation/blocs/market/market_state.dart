part of 'market_bloc.dart';

abstract class MarketState extends Equatable {
  const MarketState();
  @override
  List<Object?> get props => [];
}

class MarketInitial extends MarketState {}

class MarketLoaded extends MarketState {
  final Map<String, double> prices;
  final Map<String, double> openPrices;
  final StockTick? lastTick;
  final int tickIntervalMs;

  const MarketLoaded({
    required this.prices,
    required this.openPrices,
    required this.lastTick,
    required this.tickIntervalMs,
  });

  double getPrice(String symbol) => prices[symbol] ?? 0.0;
  double getOpenPrice(String symbol) => openPrices[symbol] ?? 0.0;
  double getChange(String symbol) => getPrice(symbol) - getOpenPrice(symbol);
  double getChangePercent(String symbol) {
    final open = getOpenPrice(symbol);
    return open != 0 ? (getChange(symbol) / open) * 100 : 0.0;
  }

  MarketLoaded copyWith({
    Map<String, double>? prices,
    Map<String, double>? openPrices,
    StockTick? lastTick,
    int? tickIntervalMs,
  }) {
    return MarketLoaded(
      prices: prices ?? this.prices,
      openPrices: openPrices ?? this.openPrices,
      lastTick: lastTick ?? this.lastTick,
      tickIntervalMs: tickIntervalMs ?? this.tickIntervalMs,
    );
  }

  @override
  List<Object?> get props => [prices, openPrices, lastTick, tickIntervalMs];
}
