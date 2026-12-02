part of 'holdings_bloc.dart';

abstract class HoldingsState extends Equatable {
  const HoldingsState();
  @override
  List<Object?> get props => [];
}

class HoldingsInitial extends HoldingsState {}

class HoldingsLoaded extends HoldingsState {
  final List<Holding> holdings;
  final HoldingsSortBy sortBy;
  final Map<String, double> prices;

  const HoldingsLoaded({
    required this.holdings,
    required this.sortBy,
    required this.prices,
  });

  double ltp(String symbol) => prices[symbol] ?? 0.0;

  List<Holding> get sorted {
    final list = List<Holding>.from(holdings);
    switch (sortBy) {
      case HoldingsSortBy.pnl:
        list.sort((a, b) => b.pnl(ltp(b.symbol)).compareTo(a.pnl(ltp(a.symbol))));
      case HoldingsSortBy.symbol:
        list.sort((a, b) => a.symbol.compareTo(b.symbol));
      case HoldingsSortBy.currentValue:
        list.sort((a, b) => b.currentValue(ltp(b.symbol)).compareTo(a.currentValue(ltp(a.symbol))));
    }
    return list;
  }

  double get totalInvested => holdings.fold(0.0, (sum, h) => sum + h.invested);
  double get totalCurrentValue => holdings.fold(0.0, (sum, h) => sum + h.currentValue(ltp(h.symbol)));
  double get totalPnL => totalCurrentValue - totalInvested;
  double get totalPnLPercent => totalInvested != 0 ? (totalPnL / totalInvested) * 100 : 0.0;

  HoldingsLoaded copyWith({
    List<Holding>? holdings,
    HoldingsSortBy? sortBy,
    Map<String, double>? prices,
  }) {
    return HoldingsLoaded(
      holdings: holdings ?? this.holdings,
      sortBy: sortBy ?? this.sortBy,
      prices: prices ?? this.prices,
    );
  }

  @override
  List<Object?> get props => [holdings, sortBy, prices];
}

class HoldingsError extends HoldingsState {
  final String message;
  const HoldingsError(this.message);
  @override
  List<Object?> get props => [message];
}
