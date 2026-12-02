import '../entities/stock_tick.dart';

abstract class MarketRepository {
  /// Stream of price ticks for all stocks
  Stream<StockTick> get tickStream;

  /// Current snapshot of all prices
  Map<String, double> get currentPrices;

  /// Current snapshot of open prices (for daily change calc)
  Map<String, double> get openPrices;

  /// Start the mock feed
  void start();

  /// Stop the mock feed
  void stop();

  /// Change tick rate (ms between global ticks)
  void setTickIntervalMs(int ms);

  int get tickIntervalMs;

  /// Persist and load tick rate
  Future<void> saveTickRate(int ms);
  Future<int> loadTickRate();
}
