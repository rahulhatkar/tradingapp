import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/holding.dart';
import '../../../domain/repositories/portfolio_repository.dart';

part 'holdings_event.dart';
part 'holdings_state.dart';

enum HoldingsSortBy { pnl, symbol, currentValue }

class HoldingsBloc extends Bloc<HoldingsEvent, HoldingsState> {
  final PortfolioRepository _repository;

  HoldingsBloc(this._repository) : super(HoldingsInitial()) {
    on<HoldingsLoadRequested>(_onLoad);
    on<HoldingsUpdated>(_onUpdated);
    on<HoldingsSortChanged>(_onSortChanged);
  }

  Future<void> _onLoad(HoldingsLoadRequested event, Emitter<HoldingsState> emit) async {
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

  void _onSortChanged(HoldingsSortChanged event, Emitter<HoldingsState> emit) {
    if (state is HoldingsLoaded) {
      final current = state as HoldingsLoaded;
      emit(current.copyWith(sortBy: event.sortBy));
    }
  }
}
