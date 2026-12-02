import '../entities/stock_tick.dart';

/// Contract for the mock market data feed that drives live prices app-wide.
abstract class MarketRepository {
  /// Continuous stream of price ticks; one event per symbol update.
  Stream<StockTick> get tickStream;

  /// Latest known price for every symbol.
  Map<String, double> get currentPrices;

  /// Opening prices used to compute intraday change and change %.
  Map<String, double> get openPrices;

  /// Starts emitting ticks on [tickStream].
  void start();

  /// Stops the feed and cancels any pending timers.
  void stop();

  /// Updates the interval between tick cycles.
  /// Clamped to 100 ms – 5 000 ms. Takes effect immediately.
  void setTickIntervalMs(int ms);

  /// Current tick interval in milliseconds.
  int get tickIntervalMs;

  /// Persists [ms] to storage so it survives app restarts.
  Future<void> saveTickRate(int ms);

  /// Loads the previously persisted tick rate, or the default if none saved.
  Future<int> loadTickRate();
}
