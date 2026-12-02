part of 'watchlist_bloc.dart';

/// Base class for all states emitted by [WatchlistBloc].
abstract class WatchlistState extends Equatable {
  const WatchlistState();
  @override
  List<Object?> get props => [];
}

/// Initial state before any watchlists have been loaded.
class WatchlistInitial extends WatchlistState {}

/// Watchlists are being loaded from storage.
class WatchlistLoading extends WatchlistState {}

/// Watchlists have been loaded (or updated) and are ready to display.
class WatchlistLoaded extends WatchlistState {
  /// The current list of watchlists in creation order.
  final List<Watchlist> watchlists;

  const WatchlistLoaded({required this.watchlists});

  @override
  List<Object?> get props => [watchlists];
}

/// An unrecoverable error occurred while loading or saving watchlists.
class WatchlistError extends WatchlistState {
  final String message;
  const WatchlistError(this.message);
  @override
  List<Object?> get props => [message];
}
