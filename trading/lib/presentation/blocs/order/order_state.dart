part of 'order_bloc.dart';

abstract class OrderState extends Equatable {
  const OrderState();
  @override
  List<Object?> get props => [];
}

class OrderInitial extends OrderState {}

class OrderFormState extends OrderState {
  final String symbol;
  final OrderSide side;
  final String quantityText;
  final double ltp;
  final double walletBalance;
  final int heldQuantity;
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

  int? get quantity => int.tryParse(quantityText.trim());
  double get orderValue => quantity != null ? preciseMultiply(quantity!.toDouble(), ltp) : 0.0;
  bool get canSubmit => quantity != null && quantity! > 0;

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
  List<Object?> get props => [symbol, side, quantityText, ltp, walletBalance, heldQuantity, error];
}

class OrderProcessing extends OrderState {}

class OrderSuccess extends OrderState {
  final Order order;
  final double newBalance;
  final List<Holding> updatedHoldings;

  const OrderSuccess({
    required this.order,
    required this.newBalance,
    required this.updatedHoldings,
  });

  @override
  List<Object?> get props => [order, newBalance, updatedHoldings];
}

class OrderFailure extends OrderState {
  final String message;
  const OrderFailure(this.message);
  @override
  List<Object?> get props => [message];
}
