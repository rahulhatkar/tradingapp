import 'dart:async';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/stock_tick.dart';
import '../../domain/repositories/market_repository.dart';

/// Simulated market data feed that emits continuous [StockTick] events.
///
/// Each timer cycle updates 1–3 randomly chosen symbols using a
/// mean-reverting trend model, keeping prices within ±50 % of the
/// session open. The tick interval is configurable at runtime and
/// persisted across app restarts via [SharedPreferences].
class MockMarketFeed implements MarketRepository {
  final SharedPreferences _prefs;

  /// Working prices, updated on every tick.
  final Map<String, double> _prices = Map.from(AppConstants.initialPrices);

  /// Session-open prices, used to compute intraday change and change %.
  final Map<String, double> _openPrices = Map.from(AppConstants.initialPrices);

  /// Previous prices, used to populate [StockTick.prevPrice].
  final Map<String, double> _prevPrices = Map.from(AppConstants.initialPrices);

  /// Broadcast stream controller — all blocs share the same stream.
  final _controller = StreamController<StockTick>.broadcast();

  Timer? _timer;

  /// Current milliseconds between tick cycles.
  int _tickIntervalMs = AppConstants.defaultTickIntervalMs;

  final _random = Random();
  bool _running = false;

  /// Per-symbol momentum value that drifts and mean-reverts each tick.
  final Map<String, double> _trends = {};

  /// Constructs the feed and restores the previously saved tick rate.
  MockMarketFeed(this._prefs) {
    _tickIntervalMs = _prefs.getInt(AppConstants.prefsTickRateKey) ??
        AppConstants.defaultTickIntervalMs;
    for (final symbol in AppConstants.stockSymbols) {
      _trends[symbol] = 0.0;
    }
  }

  @override
  Stream<StockTick> get tickStream => _controller.stream;

  @override
  Map<String, double> get currentPrices => Map.unmodifiable(_prices);

  @override
  Map<String, double> get openPrices => Map.unmodifiable(_openPrices);

  @override
  int get tickIntervalMs => _tickIntervalMs;

  /// Starts the timer loop. Calling [start] while already running is a no-op.
  @override
  void start() {
    if (_running) return;
    _running = true;
    _scheduleNext();
  }

  /// Stops the feed and cancels the pending timer.
  @override
  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  /// Updates the tick interval to [ms] (clamped 100–5 000 ms),
  /// persists the value, and restarts the timer immediately.
  @override
  void setTickIntervalMs(int ms) {
    _tickIntervalMs = ms.clamp(100, 5000);
    _prefs.setInt(AppConstants.prefsTickRateKey, _tickIntervalMs);
    if (_running) {
      _timer?.cancel();
      _scheduleNext();
    }
  }

  /// Persists [ms] to storage (async variant used by external callers).
  @override
  Future<void> saveTickRate(int ms) async {
    await _prefs.setInt(AppConstants.prefsTickRateKey, ms.clamp(100, 5000));
  }

  /// Returns the persisted tick rate, or the default if none saved.
  @override
  Future<int> loadTickRate() async {
    return _prefs.getInt(AppConstants.prefsTickRateKey) ??
        AppConstants.defaultTickIntervalMs;
  }

  /// Schedules the next tick after [_tickIntervalMs] milliseconds.
  void _scheduleNext() {
    if (!_running) return;
    _timer = Timer(Duration(milliseconds: _tickIntervalMs), _emitTick);
  }

  /// Picks 1–3 random symbols, updates each, then schedules the next cycle.
  void _emitTick() {
    if (!_running) return;

    final symbols = List<String>.from(AppConstants.stockSymbols)
      ..shuffle(_random);
    final count = 1 + _random.nextInt(3);

    for (int i = 0; i < count && i < symbols.length; i++) {
      _tickSymbol(symbols[i]);
    }

    _scheduleNext();
  }

  /// Applies a mean-reverting random walk to [symbol] and emits a tick.
  void _tickSymbol(String symbol) {
    final currentPrice = _prices[symbol]!;
    final prev = _prevPrices[symbol]!;

    // Drift the trend and mean-revert it toward zero.
    double trend = _trends[symbol]!;
    trend += (_random.nextDouble() - 0.5) * 0.002;
    trend *= 0.95;
    _trends[symbol] = trend.clamp(-0.005, 0.005);

    // Combine trend momentum with random noise.
    final noise =
        (_random.nextDouble() - 0.5) * AppConstants.maxTickChangeFraction * 2;
    final changeFraction = trend + noise;
    var newPrice = currentPrice * (1 + changeFraction);

    // Keep price within ±50 % of the session open to avoid runaway values.
    final floor = _openPrices[symbol]! * 0.5;
    final ceil = _openPrices[symbol]! * 2.0;
    newPrice = newPrice.clamp(floor, ceil);

    // Round to 2 decimal places for display consistency.
    newPrice = (newPrice * 100).round() / 100;

    _prevPrices[symbol] = currentPrice;
    _prices[symbol] = newPrice;

    _controller.add(StockTick(
      symbol: symbol,
      price: newPrice,
      prevPrice: prev,
      timestamp: DateTime.now(),
    ));
  }

  /// Stops the feed and closes the stream controller.
  void dispose() {
    stop();
    _controller.close();
  }
}
