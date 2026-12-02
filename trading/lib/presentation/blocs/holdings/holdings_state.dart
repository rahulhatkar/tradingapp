part of 'holdings_bloc.dart';

/// Base class for all states emitted by [HoldingsBloc].
abstract class HoldingsState extends Equatable {
  const HoldingsState();
  @override
  List<Object?> get props => [];
}

/// Holdings have not been loaded yet.
class HoldingsInitial extends HoldingsState {}

/// Holdings are loaded and prices are available.
class HoldingsLoaded extends HoldingsState {
  /// Raw (unsorted) list of holdings.
  final List<Holding> holdings;

  /// Active sort criterion.
  final HoldingsSortBy sortBy;

  /// Latest price snapshot used for live P&L calculations.
  final Map<String, double> prices;

  const HoldingsLoaded({
    required this.holdings,
    required this.sortBy,
    required this.prices,
  });

  /// Latest price for [symbol], or 0 if not in the snapshot.
  double ltp(String symbol) => prices[symbol] ?? 0.0;

  /// Returns [holdings] sorted according to [sortBy].
  List<Holding> get sorted {
    final list = List<Holding>.from(holdings);
    switch (sortBy) {
      case HoldingsSortBy.pnl:
        list.sort(
            (a, b) => b.pnl(ltp(b.symbol)).compareTo(a.pnl(ltp(a.symbol))));
      case HoldingsSortBy.symbol:
        list.sort((a, b) => a.symbol.compareTo(b.symbol));
      case HoldingsSortBy.currentValue:
        list.sort((a, b) => b
            .currentValue(ltp(b.symbol))
            .compareTo(a.currentValue(ltp(a.symbol))));
    }
    return list;
  }

  /// Sum of [Holding.invested] across all holdings.
  double get totalInvested => holdings.fold(0.0, (sum, h) => sum + h.invested);

  /// Sum of current market values across all holdings.
  double get totalCurrentValue =>
      holdings.fold(0.0, (sum, h) => sum + h.currentValue(ltp(h.symbol)));

  /// Total unrealised P&L.
  double get totalPnL => totalCurrentValue - totalInvested;

  /// Total P&L as a percentage of [totalInvested].
  double get totalPnLPercent =>
      totalInvested != 0 ? (totalPnL / totalInvested) * 100 : 0.0;

  /// Returns a copy with the given fields replaced.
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

/// An error occurred while loading holdings from storage.
class HoldingsError extends HoldingsState {
  final String message;
  const HoldingsError(this.message);
  @override
  List<Object?> get props => [message];
}
