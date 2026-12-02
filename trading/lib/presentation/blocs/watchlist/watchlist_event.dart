part of 'watchlist_bloc.dart';

/// Base class for all events handled by [WatchlistBloc].
abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();
  @override
  List<Object?> get props => [];
}

/// Triggers loading of persisted watchlists from storage.
class WatchlistLoadRequested extends WatchlistEvent {
  const WatchlistLoadRequested();
}

/// Requests creation of a new watchlist with the given [name].
class WatchlistCreated extends WatchlistEvent {
  final String name;
  const WatchlistCreated(this.name);
  @override
  List<Object?> get props => [name];
}

/// Requests renaming the watchlist identified by [watchlistId].
class WatchlistRenamed extends WatchlistEvent {
  final String watchlistId;
  final String newName;
  const WatchlistRenamed(this.watchlistId, this.newName);
  @override
  List<Object?> get props => [watchlistId, newName];
}

/// Requests deletion of the watchlist identified by [watchlistId].
class WatchlistDeleted extends WatchlistEvent {
  final String watchlistId;
  const WatchlistDeleted(this.watchlistId);
  @override
  List<Object?> get props => [watchlistId];
}

/// Requests adding [symbol] to the watchlist identified by [watchlistId].
class WatchlistStockAdded extends WatchlistEvent {
  final String watchlistId;
  final String symbol;
  const WatchlistStockAdded(this.watchlistId, this.symbol);
  @override
  List<Object?> get props => [watchlistId, symbol];
}

/// Requests removing [symbol] from the watchlist identified by [watchlistId].
class WatchlistStockRemoved extends WatchlistEvent {
  final String watchlistId;
  final String symbol;
  const WatchlistStockRemoved(this.watchlistId, this.symbol);
  @override
  List<Object?> get props => [watchlistId, symbol];
}

/// Requests replacing the symbol order in [watchlistId] with [symbols].
class WatchlistStocksReordered extends WatchlistEvent {
  final String watchlistId;
  final List<String> symbols;
  const WatchlistStocksReordered(this.watchlistId, this.symbols);
  @override
  List<Object?> get props => [watchlistId, symbols];
}
