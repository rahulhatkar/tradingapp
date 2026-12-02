part of 'market_bloc.dart';

/// Base class for all events handled by [MarketBloc].
abstract class MarketEvent extends Equatable {
  const MarketEvent();
  @override
  List<Object?> get props => [];
}

/// Instructs the bloc to start the feed and begin emitting price ticks.
class MarketStarted extends MarketEvent {
  const MarketStarted();
}

/// Instructs the bloc to stop the feed.
class MarketStopped extends MarketEvent {
  const MarketStopped();
}

/// Carries a single price tick received from the mock feed.
class MarketTickReceived extends MarketEvent {
  final StockTick tick;
  const MarketTickReceived(this.tick);
  @override
  List<Object?> get props => [tick];
}

/// Requests a change to the feed's tick interval.
class MarketTickRateChanged extends MarketEvent {
  /// New interval in milliseconds (clamped 100–5 000 ms).
  final int intervalMs;
  const MarketTickRateChanged(this.intervalMs);
  @override
  List<Object?> get props => [intervalMs];
}
