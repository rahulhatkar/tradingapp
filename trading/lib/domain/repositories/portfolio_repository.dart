import '../entities/holding.dart';
import '../entities/order.dart';

/// Persistence contract for holdings, order history, and wallet balance.
abstract class PortfolioRepository {
  /// Returns all current holdings from storage.
  Future<List<Holding>> getHoldings();

  /// Persists [holdings], replacing the previously stored list.
  Future<void> saveHoldings(List<Holding> holdings);

  /// Returns the full order history from storage.
  Future<List<Order>> getOrders();

  /// Persists [orders], replacing the previously stored list.
  Future<void> saveOrders(List<Order> orders);

  /// Returns the current wallet balance from storage.
  /// Falls back to the initial balance if nothing has been saved yet.
  Future<double> getWalletBalance();

  /// Persists [balance] to storage.
  Future<void> saveWalletBalance(double balance);
}
