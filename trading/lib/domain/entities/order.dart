import 'package:equatable/equatable.dart';

/// Whether the order is a purchase or a sale.
enum OrderSide { buy, sell }

/// An executed simulated market order.
class Order extends Equatable {
  /// Unique identifier for this order.
  final String id;

  /// The stock symbol traded.
  final String symbol;

  /// Buy or sell direction.
  final OrderSide side;

  /// Number of shares traded.
  final int quantity;

  /// Execution price per share (the LTP at submission time).
  final double price;

  /// Wall-clock time when the order was submitted.
  final DateTime timestamp;

  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.timestamp,
  });

  /// Total order value: [quantity] × [price].
  double get totalValue => quantity * price;

  @override
  List<Object?> get props => [id, symbol, side, quantity, price, timestamp];
}
