import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/holding.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../models/holding_model.dart';
import '../models/order_model.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  final SharedPreferences _prefs;

  PortfolioRepositoryImpl(this._prefs);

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

  @override
  Future<void> saveHoldings(List<Holding> holdings) async {
    final jsonStr = HoldingModel.listToJsonString(holdings);
    await _prefs.setString(AppConstants.prefsHoldingsKey, jsonStr);
  }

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

  @override
  Future<void> saveOrders(List<Order> orders) async {
    final jsonStr = OrderModel.listToJsonString(orders);
    await _prefs.setString(AppConstants.prefsOrdersKey, jsonStr);
  }

  @override
  Future<double> getWalletBalance() async {
    return _prefs.getDouble(AppConstants.prefsWalletKey) ??
        AppConstants.initialWalletBalance;
  }

  @override
  Future<void> saveWalletBalance(double balance) async {
    await _prefs.setDouble(AppConstants.prefsWalletKey, balance);
  }
}
