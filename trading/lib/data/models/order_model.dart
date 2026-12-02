import 'dart:convert';
import '../../domain/entities/order.dart';

class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.symbol,
    required super.side,
    required super.quantity,
    required super.price,
    required super.timestamp,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: json['side'] == 'buy' ? OrderSide.buy : OrderSide.sell,
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side == OrderSide.buy ? 'buy' : 'sell',
        'quantity': quantity,
        'price': price,
        'timestamp': timestamp.toIso8601String(),
      };

  factory OrderModel.fromEntity(Order o) => OrderModel(
        id: o.id,
        symbol: o.symbol,
        side: o.side,
        quantity: o.quantity,
        price: o.price,
        timestamp: o.timestamp,
      );

  static List<OrderModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list.map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  static String listToJsonString(List<Order> orders) {
    final list = orders.map((o) => OrderModel.fromEntity(o).toJson()).toList();
    return jsonEncode(list);
  }
}
