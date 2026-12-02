part of 'order_bloc.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

class OrderFormOpened extends OrderEvent {
  final String symbol;
  final OrderSide? side;
  final double ltp;
  final double walletBalance;
  final int heldQuantity;
  const OrderFormOpened({
    required this.symbol,
    this.side,
    required this.ltp,
    required this.walletBalance,
    required this.heldQuantity,
  });
  @override
  List<Object?> get props => [symbol, side, ltp, walletBalance, heldQuantity];
}

class OrderSideChanged extends OrderEvent {
  final OrderSide side;
  const OrderSideChanged(this.side);
  @override
  List<Object?> get props => [side];
}

class OrderQuantityChanged extends OrderEvent {
  final String text;
  const OrderQuantityChanged(this.text);
  @override
  List<Object?> get props => [text];
}

class OrderPriceUpdated extends OrderEvent {
  final double price;
  const OrderPriceUpdated(this.price);
  @override
  List<Object?> get props => [price];
}

class OrderBalanceUpdated extends OrderEvent {
  final double balance;
  const OrderBalanceUpdated(this.balance);
  @override
  List<Object?> get props => [balance];
}

class OrderHeldQuantityUpdated extends OrderEvent {
  final int heldQuantity;
  const OrderHeldQuantityUpdated(this.heldQuantity);
  @override
  List<Object?> get props => [heldQuantity];
}

class OrderSubmitted extends OrderEvent {
  const OrderSubmitted();
}

class OrderReset extends OrderEvent {
  const OrderReset();
}
