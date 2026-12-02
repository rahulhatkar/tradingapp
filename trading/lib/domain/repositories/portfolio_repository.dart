import '../entities/holding.dart';
import '../entities/order.dart';

abstract class PortfolioRepository {
  Future<List<Holding>> getHoldings();
  Future<void> saveHoldings(List<Holding> holdings);

  Future<List<Order>> getOrders();
  Future<void> saveOrders(List<Order> orders);

  Future<double> getWalletBalance();
  Future<void> saveWalletBalance(double balance);
}
