import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';

/// SharedPreferences-backed implementation of [PortfolioRepository].
///
/// Holdings, orders, and wallet balance are each serialised to JSON / primitive
/// and stored under their respective keys in [AppConstants].
class PortfolioRepositoryImpl implements PortfolioRepository {
  final SharedPreferences _prefs;

  PortfolioRepositoryImpl(this._prefs);

  /// Loads and deserialises holdings from storage.
  /// Returns an empty list if nothing has been saved yet or on parse error.
  @override
  Future<List<Holding>> getHoldings() async {
    final jsonStr = _prefs.getString(AppConstants.prefsHoldingsKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      return HoldingModel.listFromJsonString(jsonStr);
    } catch (_) {
      return [];
    }
  }

  /// Serialises and persists [holdings] to SharedPreferences.
  @override
  Future<void> saveHoldings(List<Holding> holdings) async {
    final jsonStr = HoldingModel.listToJsonString(holdings);
    await _prefs.setString(AppConstants.prefsHoldingsKey, jsonStr);
  }

  /// Loads and deserialises the order history from storage.
  /// Returns an empty list if nothing has been saved yet or on parse error.
  @override
  Future<List<Order>> getOrders() async {
    final jsonStr = _prefs.getString(AppConstants.prefsOrdersKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      return OrderModel.listFromJsonString(jsonStr);
    } catch (_) {
      return [];
    }
  }

  /// Serialises and persists [orders] to SharedPreferences.
  @override
  Future<void> saveOrders(List<Order> orders) async {
    final jsonStr = OrderModel.listToJsonString(orders);
    await _prefs.setString(AppConstants.prefsOrdersKey, jsonStr);
  }

  /// Returns the stored wallet balance.
  /// Falls back to [AppConstants.initialWalletBalance] on first run.
  @override
  Future<double> getWalletBalance() async {
    return _prefs.getDouble(AppConstants.prefsWalletKey) ??
        AppConstants.initialWalletBalance;
  }

  /// Persists [balance] to SharedPreferences.
  @override
  Future<void> saveWalletBalance(double balance) async {
    await _prefs.setDouble(AppConstants.prefsWalletKey, balance);
  }
}
