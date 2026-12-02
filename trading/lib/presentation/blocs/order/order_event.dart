part of 'order_bloc.dart';

/// Base class for all events handled by [OrderBloc].
abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

/// Opens the order form pre-filled with the given stock and context values.
class OrderFormOpened extends OrderEvent {
  final String symbol;

  /// Pre-selected side; defaults to buy if null.
  final OrderSide? side;

  /// Latest traded price at the moment the form was opened.
  final double ltp;

  /// Available wallet balance at the moment the form was opened.
  final double walletBalance;

  /// Shares currently held for [symbol] at the moment the form was opened.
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

/// Switches the order direction between buy and sell.
class OrderSideChanged extends OrderEvent {
  final OrderSide side;
  const OrderSideChanged(this.side);
  @override
  List<Object?> get props => [side];
}

/// Updates the raw quantity text as the user types.
class OrderQuantityChanged extends OrderEvent {
  final String text;
  const OrderQuantityChanged(this.text);
  @override
  List<Object?> get props => [text];
}

/// Pushes a live price update from the market feed into the form.
class OrderPriceUpdated extends OrderEvent {
  final double price;
  const OrderPriceUpdated(this.price);
  @override
  List<Object?> get props => [price];
}

/// Pushes a live wallet balance update into the form so validation stays current.
class OrderBalanceUpdated extends OrderEvent {
  final double balance;
  const OrderBalanceUpdated(this.balance);
  @override
  List<Object?> get props => [balance];
}

/// Pushes a live held-quantity update into the form so sell validation stays current.
class OrderHeldQuantityUpdated extends OrderEvent {
  final int heldQuantity;
  const OrderHeldQuantityUpdated(this.heldQuantity);
  @override
  List<Object?> get props => [heldQuantity];
}

/// Submits the current form, executing the order if validation passes.
class OrderSubmitted extends OrderEvent {
  const OrderSubmitted();
}

/// Resets the bloc back to [OrderInitial] when the user dismisses the form.
class OrderReset extends OrderEvent {
  const OrderReset();
}
