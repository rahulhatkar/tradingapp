part of 'holdings_bloc.dart';

/// Base class for all events handled by [HoldingsBloc].
abstract class HoldingsEvent extends Equatable {
  const HoldingsEvent();
  @override
  List<Object?> get props => [];
}

/// Triggers loading of persisted holdings from storage.
class HoldingsLoadRequested extends HoldingsEvent {
  const HoldingsLoadRequested();
}

/// Replaces the holdings list and updates live prices in one shot.
///
/// Dispatched by [HoldingsPage] on each market tick and by [OrderPage]
/// after a successful order execution.
class HoldingsUpdated extends HoldingsEvent {
  final List<Holding> holdings;
  final Map<String, double> prices;
  const HoldingsUpdated({required this.holdings, required this.prices});
  @override
  List<Object?> get props => [holdings, prices];
}

/// Changes the active sort criterion for the holdings list.
class HoldingsSortChanged extends HoldingsEvent {
  final HoldingsSortBy sortBy;
  const HoldingsSortChanged(this.sortBy);
  @override
  List<Object?> get props => [sortBy];
}
