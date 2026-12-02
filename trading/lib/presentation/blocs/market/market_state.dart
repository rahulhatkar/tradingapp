part of 'market_bloc.dart';

/// Base class for all states emitted by [MarketBloc].
abstract class MarketState extends Equatable {
  const MarketState();
  @override
  List<Object?> get props => [];
}

/// Feed has not been started yet.
class MarketInitial extends MarketState {}

/// Feed is running and prices are available.
class MarketLoaded extends MarketState {
  /// Latest price snapshot for every tracked symbol.
  final Map<String, double> prices;

  /// Session-open prices used to compute intraday change.
  final Map<String, double> openPrices;

  /// The most recently received tick, or null before the first tick arrives.
  final StockTick? lastTick;

  /// Current tick interval in milliseconds.
  final int tickIntervalMs;

  const MarketLoaded({
    required this.prices,
    required this.openPrices,
    required this.lastTick,
    required this.tickIntervalMs,
  });

  /// Latest price for [symbol], or 0 if unknown.
  double getPrice(String symbol) => prices[symbol] ?? 0.0;

  /// Open price for [symbol], or 0 if unknown.
  double getOpenPrice(String symbol) => openPrices[symbol] ?? 0.0;

  /// Intraday absolute change for [symbol].
  double getChange(String symbol) => getPrice(symbol) - getOpenPrice(symbol);

  /// Intraday percentage change for [symbol].
  double getChangePercent(String symbol) {
    final open = getOpenPrice(symbol);
    return open != 0 ? (getChange(symbol) / open) * 100 : 0.0;
  }

  /// Returns a copy with the given fields replaced.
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
