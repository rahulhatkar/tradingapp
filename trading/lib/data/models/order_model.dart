import 'dart:convert';

import '../../domain/entities/order.dart';

/// Data-layer model that adds JSON serialisation to [Order].
class OrderModel extends Order {
  const OrderModel({
    required super.id,
    required super.symbol,
    required super.side,
    required super.quantity,
    required super.price,
    required super.timestamp,
  });

  /// Deserialises an [OrderModel] from a JSON map.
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

  /// Serialises this model to a JSON map.
  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side == OrderSide.buy ? 'buy' : 'sell',
        'quantity': quantity,
        'price': price,
        'timestamp': timestamp.toIso8601String(),
      };

  /// Creates an [OrderModel] from a domain [Order] entity.
  factory OrderModel.fromEntity(Order o) => OrderModel(
        id: o.id,
        symbol: o.symbol,
        side: o.side,
        quantity: o.quantity,
        price: o.price,
        timestamp: o.timestamp,
      );

  /// Deserialises a JSON string into a list of [OrderModel] instances.
  static List<OrderModel> listFromJsonString(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Serialises a list of [Order] entities to a JSON string.
  static String listToJsonString(List<Order> orders) {
    final list = orders.map((o) => OrderModel.fromEntity(o).toJson()).toList();
    return jsonEncode(list);
  }
}
