import '../entities/watchlist.dart';

/// Persistence contract for the user's watchlists.
abstract class WatchlistRepository {
  /// Returns all watchlists from storage, in creation order.
  Future<List<Watchlist>> getWatchlists();

  /// Persists [watchlists], replacing the previously stored list.
  Future<void> saveWatchlists(List<Watchlist> watchlists);
}
