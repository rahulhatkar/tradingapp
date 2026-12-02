/// Application-wide constants used across all layers.
class AppConstants {
  AppConstants._();

  /// The 10 simulated stock symbols available throughout the app.
  static const List<String> stockSymbols = [
    'RELIANCE',
    'TCS',
    'INFY',
    'HDFCBANK',
    'ICICIBANK',
    'SBIN',
    'ITC',
    'LT',
    'BHARTIARTL',
    'AXISBANK',
  ];

  /// Session-open prices used to compute intraday change and change %.
  static const Map<String, double> initialPrices = {
    'RELIANCE': 2850.00,
    'TCS': 3920.00,
    'INFY': 1780.00,
    'HDFCBANK': 1620.00,
    'ICICIBANK': 1180.00,
    'SBIN': 820.00,
    'ITC': 475.00,
    'LT': 3650.00,
    'BHARTIARTL': 1540.00,
    'AXISBANK': 1125.00,
  };

  /// Default milliseconds between mock feed tick cycles (500 ms = 2 cycles/sec).
  static const int defaultTickIntervalMs = 500;

  /// Maximum price change per tick expressed as a fraction of current price.
  static const double maxTickChangeFraction = 0.0025;

  /// Starting wallet balance on first run (₹10 lakh).
  static const double initialWalletBalance = 1000000.0;

  // SharedPreferences storage keys.

  /// Key for the serialised watchlist list.
  static const String prefsWatchlistsKey = 'watchlists_v1';

  /// Key for the serialised holdings list.
  static const String prefsHoldingsKey = 'holdings_v1';

  /// Key for the serialised order history list.
  static const String prefsOrdersKey = 'orders_v1';

  /// Key for the wallet balance double.
  static const String prefsWalletKey = 'wallet_v1';

  /// Key for the persisted tick rate integer.
  static const String prefsTickRateKey = 'tick_rate_v1';
}
