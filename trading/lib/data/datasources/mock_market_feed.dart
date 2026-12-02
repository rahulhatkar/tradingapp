import 'dart:async';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/stock_tick.dart';
import '../../domain/repositories/market_repository.dart';

class MockMarketFeed implements MarketRepository {
  final SharedPreferences _prefs;

  final Map<String, double> _prices = Map.from(AppConstants.initialPrices);
  final Map<String, double> _openPrices = Map.from(AppConstants.initialPrices);
  final Map<String, double> _prevPrices = Map.from(AppConstants.initialPrices);

  final _controller = StreamController<StockTick>.broadcast();
  Timer? _timer;
  int _tickIntervalMs = AppConstants.defaultTickIntervalMs;
  final _random = Random();
  bool _running = false;

  // Per-symbol trend to create realistic momentum
  final Map<String, double> _trends = {};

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

  @override
  void start() {
    if (_running) return;
    _running = true;
    _scheduleNext();
  }

  @override
  void stop() {
    _running = false;
    _timer?.cancel();
    _timer = null;
  }

  @override
  void setTickIntervalMs(int ms) {
    _tickIntervalMs = ms.clamp(100, 5000);
    _prefs.setInt(AppConstants.prefsTickRateKey, _tickIntervalMs);
    if (_running) {
      _timer?.cancel();
      _scheduleNext();
    }
  }

  @override
  Future<void> saveTickRate(int ms) async {
    await _prefs.setInt(AppConstants.prefsTickRateKey, ms.clamp(100, 5000));
  }

  @override
  Future<int> loadTickRate() async {
    return _prefs.getInt(AppConstants.prefsTickRateKey) ??
        AppConstants.defaultTickIntervalMs;
  }

  void _scheduleNext() {
    if (!_running) return;
    _timer = Timer(Duration(milliseconds: _tickIntervalMs), _emitTick);
  }

  void _emitTick() {
    if (!_running) return;

    // Each tick, update 1-3 random stocks
    final symbols = List<String>.from(AppConstants.stockSymbols)
      ..shuffle(_random);
    final count = 1 + _random.nextInt(3);

    for (int i = 0; i < count && i < symbols.length; i++) {
      final symbol = symbols[i];
      _tickSymbol(symbol);
    }

    _scheduleNext();
  }

  void _tickSymbol(String symbol) {
    final currentPrice = _prices[symbol]!;
    final prev = _prevPrices[symbol]!;

    // Update trend with mean reversion
    double trend = _trends[symbol]!;
    trend += (_random.nextDouble() - 0.5) * 0.002;
    // Mean revert trend
    trend *= 0.95;
    _trends[symbol] = trend.clamp(-0.005, 0.005);

    // Price change = trend + random noise
    final noise =
        (_random.nextDouble() - 0.5) * AppConstants.maxTickChangeFraction * 2;
    final changeFraction = trend + noise;
    var newPrice = currentPrice * (1 + changeFraction);

    // Floor at 10% of open price to avoid negative/crazy values
    final floor = _openPrices[symbol]! * 0.5;
    final ceil = _openPrices[symbol]! * 2.0;
    newPrice = newPrice.clamp(floor, ceil);

    // Round to 2 decimal places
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

  void dispose() {
    stop();
    _controller.close();
  }
}
