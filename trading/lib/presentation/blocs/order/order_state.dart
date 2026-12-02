part of 'order_bloc.dart';

/// Base class for all states emitted by [OrderBloc].
abstract class OrderState extends Equatable {
  const OrderState();
  @override
  List<Object?> get props => [];
}

/// No order form is open.
class OrderInitial extends OrderState {}

/// The order form is open and the user is filling in details.
class OrderFormState extends OrderState {
  /// Stock being traded.
  final String symbol;

  /// Current order direction.
  final OrderSide side;

  /// Raw text from the quantity input field.
  final String quantityText;

  /// Live price, updated by ticks while the form is open.
  final double ltp;

  /// Live wallet balance, updated by order executions while the form is open.
  final double walletBalance;

  /// Live held quantity for [symbol], updated by order executions.
  final int heldQuantity;

  /// Inline validation error shown below the quantity field, or null.
  final String? error;

  const OrderFormState({
    required this.symbol,
    required this.side,
    required this.quantityText,
    required this.ltp,
    required this.walletBalance,
    required this.heldQuantity,
    required this.error,
  });

  /// Parsed quantity, or null if the text is not a valid positive integer.
  int? get quantity => int.tryParse(quantityText.trim());

  /// Estimated order value: [quantity] × [ltp].
  double get orderValue =>
      quantity != null ? preciseMultiply(quantity!.toDouble(), ltp) : 0.0;

  /// True when the submit button should be enabled (quantity parsed and > 0).
  bool get canSubmit => quantity != null && quantity! > 0;

  /// Returns a copy with the given fields replaced.
  OrderFormState copyWith({
    String? symbol,
    OrderSide? side,
    String? quantityText,
    double? ltp,
    double? walletBalance,
    int? heldQuantity,
    String? error,
    bool clearError = false,
  }) {
    return OrderFormState(
      symbol: symbol ?? this.symbol,
      side: side ?? this.side,
      quantityText: quantityText ?? this.quantityText,
      ltp: ltp ?? this.ltp,
      walletBalance: walletBalance ?? this.walletBalance,
      heldQuantity: heldQuantity ?? this.heldQuantity,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props =>
      [symbol, side, quantityText, ltp, walletBalance, heldQuantity, error];
}

/// The order is being persisted (brief transient state).
class OrderProcessing extends OrderState {}

/// The order executed successfully.
class OrderSuccess extends OrderState {
  final Order order;

  /// Updated wallet balance after the order.
  final double newBalance;

  /// Updated holdings list after the order.
  final List<Holding> updatedHoldings;

  const OrderSuccess({
    required this.order,
    required this.newBalance,
    required this.updatedHoldings,
  });

  @override
  List<Object?> get props => [order, newBalance, updatedHoldings];
}

/// The order failed due to a storage or unexpected error.
class OrderFailure extends OrderState {
  final String message;
  const OrderFailure(this.message);
  @override
  List<Object?> get props => [message];
}
