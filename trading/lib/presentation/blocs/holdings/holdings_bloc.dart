import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/repositories/portfolio_repository.dart';

part 'holdings_event.dart';
part 'holdings_state.dart';

/// Sort options available on the Holdings screen.
enum HoldingsSortBy { pnl, symbol, currentValue }

/// Manages the user's stock portfolio: loading, live price updates,
/// sort-order changes, and reflecting order outcomes.
///
/// Price updates are pushed in from [HoldingsPage] via [HoldingsUpdated]
/// so the bloc does not need a direct dependency on [MarketBloc].
class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  final PortfolioRepository _repository;

  HoldingsBloc(this._repository) : super(HoldingsInitial()) {
    on<HoldingsLoadRequested>(_onLoad);
    on<HoldingsUpdated>(_onUpdated);
    on<HoldingsSortChanged>(_onSortChanged);
  }

  /// Loads persisted holdings and emits [HoldingsLoaded] with empty prices.
  Future<void> _onLoad(
      HoldingsLoadRequested event, Emitter<HoldingsState> emit) async {
    try {
      final holdings = await _repository.getHoldings();
      emit(HoldingsLoaded(
        holdings: holdings,
        sortBy: HoldingsSortBy.pnl,
        prices: const {},
      ));
    } catch (e) {
      emit(HoldingsError(e.toString()));
    }
  }

  /// Replaces holdings and prices in the current state.
  /// If the bloc is not yet loaded, bootstraps a fresh [HoldingsLoaded].
  void _onUpdated(HoldingsUpdated event, Emitter<HoldingsState> emit) {
    if (state is HoldingsLoaded) {
      final current = state as HoldingsLoaded;
      emit(current.copyWith(
        holdings: event.holdings,
        prices: event.prices,
      ));
    } else {
      emit(HoldingsLoaded(
        holdings: event.holdings,
        sortBy: HoldingsSortBy.pnl,
        prices: event.prices,
      ));
    }
  }

  /// Updates [HoldingsLoaded.sortBy] without changing data.
  void _onSortChanged(HoldingsSortChanged event, Emitter<HoldingsState> emit) {
    if (state is HoldingsLoaded) {
      final current = state as HoldingsLoaded;
      emit(current.copyWith(sortBy: event.sortBy));
    }
  }
}
