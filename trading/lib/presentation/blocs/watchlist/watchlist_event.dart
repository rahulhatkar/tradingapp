part of 'watchlist_bloc.dart';

abstract class WatchlistEvent extends Equatable {
  const WatchlistEvent();
  @override
  List<Object?> get props => [];
}

class WatchlistLoadRequested extends WatchlistEvent {
  const WatchlistLoadRequested();
}

class WatchlistCreated extends WatchlistEvent {
  final String name;
  const WatchlistCreated(this.name);
  @override
  List<Object?> get props => [name];
}

class WatchlistRenamed extends WatchlistEvent {
  final String watchlistId;
  final String newName;
  const WatchlistRenamed(this.watchlistId, this.newName);
  @override
  List<Object?> get props => [watchlistId, newName];
}

class WatchlistDeleted extends WatchlistEvent {
  final String watchlistId;
  const WatchlistDeleted(this.watchlistId);
  @override
  List<Object?> get props => [watchlistId];
}

class WatchlistStockAdded extends WatchlistEvent {
  final String watchlistId;
  final String symbol;
  const WatchlistStockAdded(this.watchlistId, this.symbol);
  @override
  List<Object?> get props => [watchlistId, symbol];
}

class WatchlistStockRemoved extends WatchlistEvent {
  final String watchlistId;
  final String symbol;
  const WatchlistStockRemoved(this.watchlistId, this.symbol);
  @override
  List<Object?> get props => [watchlistId, symbol];
}

class WatchlistStocksReordered extends WatchlistEvent {
  final String watchlistId;
  final List<String> symbols;
  const WatchlistStocksReordered(this.watchlistId, this.symbols);
  @override
  List<Object?> get props => [watchlistId, symbols];
}
