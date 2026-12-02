part of 'market_bloc.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();
  @override
  List<Object?> get props => [];
}

class MarketStarted extends MarketEvent {
  const MarketStarted();
}

class MarketStopped extends MarketEvent {
  const MarketStopped();
}

class MarketTickReceived extends MarketEvent {
  final StockTick tick;
  const MarketTickReceived(this.tick);
  @override
  List<Object?> get props => [tick];
}

class MarketTickRateChanged extends MarketEvent {
  final int intervalMs;
  const MarketTickRateChanged(this.intervalMs);
  @override
  List<Object?> get props => [intervalMs];
}
