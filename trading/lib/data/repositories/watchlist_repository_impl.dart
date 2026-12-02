import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/watchlist.dart';
import '../../domain/repositories/watchlist_repository.dart';
import '../models/watchlist_model.dart';

/// SharedPreferences-backed implementation of [WatchlistRepository].
///
/// Watchlists are serialised to JSON and stored under
/// [AppConstants.prefsWatchlistsKey].
class WatchlistRepositoryImpl implements WatchlistRepository {
  final SharedPreferences _prefs;

  WatchlistRepositoryImpl(this._prefs);

  /// Loads and deserialises the stored watchlist JSON.
  /// Returns an empty list if nothing has been saved yet or on parse error.
  @override
  Future<List<Watchlist>> getWatchlists() async {
    final jsonStr = _prefs.getString(AppConstants.prefsWatchlistsKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      return WatchlistModel.listFromJsonString(jsonStr);
    } catch (_) {
      return [];
    }
  }

  /// Serialises and persists [watchlists] to SharedPreferences.
  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final jsonStr = WatchlistModel.listToJsonString(watchlists);
    await _prefs.setString(AppConstants.prefsWatchlistsKey, jsonStr);
  }
}
