import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/entities/stock_tick.dart';
import '../../../domain/repositories/market_repository.dart';

part 'market_event.dart';
part 'market_state.dart';

/// Manages the live market feed and exposes a [MarketLoaded] state containing
/// the latest price snapshot and the most recent [StockTick].
///
/// Other blocs (Holdings, Order) subscribe to this bloc's stream to react to
/// price changes without coupling directly to the feed.
class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepository _repository;
  StreamSubscription<StockTick>? _tickSub;

  MarketBloc(this._repository) : super(MarketInitial()) {
    on<MarketStarted>(_onStarted);
    on<MarketTickReceived>(_onTickReceived);
    on<MarketTickRateChanged>(_onTickRateChanged);
    on<MarketStopped>(_onStopped);
  }

  /// Starts the feed, emits an initial [MarketLoaded] snapshot, and
  /// begins forwarding ticks as [MarketTickReceived] events.
  void _onStarted(MarketStarted event, Emitter<MarketState> emit) {
    _repository.start();

    final prices = Map<String, double>.from(_repository.currentPrices);
    final open = Map<String, double>.from(_repository.openPrices);
    emit(MarketLoaded(
      prices: prices,
      openPrices: open,
      lastTick: null,
      tickIntervalMs: _repository.tickIntervalMs,
    ));

    _tickSub?.cancel();
    _tickSub = _repository.tickStream.listen((tick) {
      add(MarketTickReceived(tick));
    });
  }

  /// Updates the price map with the incoming tick and re-emits [MarketLoaded].
  void _onTickReceived(MarketTickReceived event, Emitter<MarketState> emit) {
    if (state is MarketLoaded) {
      final current = state as MarketLoaded;
      final updatedPrices = Map<String, double>.from(current.prices);
      updatedPrices[event.tick.symbol] = event.tick.price;
      emit(current.copyWith(
        prices: updatedPrices,
        lastTick: event.tick,
      ));
    }
  }

  /// Passes the new interval to the feed and updates [MarketLoaded.tickIntervalMs].
  void _onTickRateChanged(
      MarketTickRateChanged event, Emitter<MarketState> emit) {
    _repository.setTickIntervalMs(event.intervalMs);
    if (state is MarketLoaded) {
      final current = state as MarketLoaded;
      emit(current.copyWith(tickIntervalMs: event.intervalMs));
    }
  }

  /// Stops the feed and cancels the tick subscription.
  void _onStopped(MarketStopped event, Emitter<MarketState> emit) {
    _repository.stop();
    _tickSub?.cancel();
  }

  @override
  Future<void> close() {
    _tickSub?.cancel();
    _repository.stop();
    return super.close();
  }
}
