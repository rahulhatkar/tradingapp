class AppConstants {
  AppConstants._();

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

  /// Tick interval in milliseconds (default 500ms = 2 ticks/sec per stock)
  static const int defaultTickIntervalMs = 500;

  /// Maximum price change per tick as a fraction of current price
  static const double maxTickChangeFraction = 0.0025;

  static const double initialWalletBalance = 1000000.0; // ₹10 Lakh

  // SharedPreferences keys
  static const String prefsWatchlistsKey = 'watchlists_v1';
  static const String prefsHoldingsKey = 'holdings_v1';
  static const String prefsOrdersKey = 'orders_v1';
  static const String prefsWalletKey = 'wallet_v1';
  static const String prefsTickRateKey = 'tick_rate_v1';
}
