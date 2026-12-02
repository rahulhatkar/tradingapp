import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/watchlist.dart';
import '../../../domain/repositories/watchlist_repository.dart';

part 'watchlist_event.dart';
part 'watchlist_state.dart';

/// Manages user watchlists: loading, creation, rename, deletion,
/// and per-watchlist stock add / remove / reorder.
///
/// Every mutating operation optimistically emits a new [WatchlistLoaded]
/// state before persisting, keeping the UI immediately responsive.
class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepository _repository;
  final _uuid = const Uuid();

  WatchlistBloc(this._repository) : super(WatchlistInitial()) {
    on<WatchlistLoadRequested>(_onLoad);
    on<WatchlistCreated>(_onCreate);
    on<WatchlistRenamed>(_onRename);
    on<WatchlistDeleted>(_onDelete);
    on<WatchlistStockAdded>(_onStockAdded);
    on<WatchlistStockRemoved>(_onStockRemoved);
    on<WatchlistStocksReordered>(_onReordered);
  }

  /// Loads all persisted watchlists and emits [WatchlistLoaded].
  Future<void> _onLoad(
      WatchlistLoadRequested event, Emitter<WatchlistState> emit) async {
    emit(WatchlistLoading());
    try {
      final watchlists = await _repository.getWatchlists();
      emit(WatchlistLoaded(watchlists: watchlists));
    } catch (e) {
      emit(WatchlistError(e.toString()));
    }
  }

  /// Appends a new watchlist with the given name and persists.
  Future<void> _onCreate(
      WatchlistCreated event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final newList = Watchlist(
      id: _uuid.v4(),
      name: event.name,
      symbols: const [],
    );
    final updated = [...current, newList];
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }

  /// Renames the specified watchlist and persists.
  Future<void> _onRename(
      WatchlistRenamed event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final updated = current.map((w) {
      return w.id == event.watchlistId ? w.copyWith(name: event.newName) : w;
    }).toList();
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }

  /// Removes the specified watchlist and persists.
  Future<void> _onDelete(
      WatchlistDeleted event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final updated = current.where((w) => w.id != event.watchlistId).toList();
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }

  /// Appends [symbol] to the specified watchlist (no-op if already present).
  Future<void> _onStockAdded(
      WatchlistStockAdded event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final updated = current.map((w) {
      if (w.id != event.watchlistId) return w;
      if (w.symbols.contains(event.symbol)) return w;
      return w.copyWith(symbols: [...w.symbols, event.symbol]);
    }).toList();
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }

  /// Removes [symbol] from the specified watchlist.
  Future<void> _onStockRemoved(
      WatchlistStockRemoved event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final updated = current.map((w) {
      if (w.id != event.watchlistId) return w;
      return w.copyWith(
          symbols: w.symbols.where((s) => s != event.symbol).toList());
    }).toList();
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }

  /// Replaces the symbol order in the specified watchlist with [event.symbols].
  Future<void> _onReordered(
      WatchlistStocksReordered event, Emitter<WatchlistState> emit) async {
    if (state is! WatchlistLoaded) return;
    final current = (state as WatchlistLoaded).watchlists;
    final updated = current.map((w) {
      if (w.id != event.watchlistId) return w;
      return w.copyWith(symbols: event.symbols);
    }).toList();
    emit(WatchlistLoaded(watchlists: updated));
    await _repository.saveWatchlists(updated);
  }
}
