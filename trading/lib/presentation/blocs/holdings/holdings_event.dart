part of 'holdings_bloc.dart';

abstract class HoldingsEvent extends Equatable {
  const HoldingsEvent();
  @override
  List<Object?> get props => [];
}

class HoldingsLoadRequested extends HoldingsEvent {
  const HoldingsLoadRequested();
}

class HoldingsUpdated extends HoldingsEvent {
  final List<Holding> holdings;
  final Map<String, double> prices;
  const HoldingsUpdated({required this.holdings, required this.prices});
  @override
  List<Object?> get props => [holdings, prices];
}

class HoldingsSortChanged extends HoldingsEvent {
  final HoldingsSortBy sortBy;
  const HoldingsSortChanged(this.sortBy);
  @override
  List<Object?> get props => [sortBy];
}
