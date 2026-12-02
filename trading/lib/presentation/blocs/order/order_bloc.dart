import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/formatting.dart';
import '../../../domain/entities/holding.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/repositories/portfolio_repository.dart';

part 'order_event.dart';
part 'order_state.dart';

/// Manages the Buy/Sell order form lifecycle and executes simulated orders.
///
/// Responsibilities:
/// - Populates the form state from [OrderFormOpened].
/// - Keeps LTP, wallet balance, and held quantity live via stream events.
/// - Validates and executes orders on [OrderSubmitted], updating holdings,
///   wallet balance, and order history in storage.
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final PortfolioRepository _repository;
  final _uuid = const Uuid();

  OrderBloc(this._repository) : super(OrderInitial()) {
    on<OrderFormOpened>(_onOpened);
    on<OrderSideChanged>(_onSideChanged);
    on<OrderQuantityChanged>(_onQuantityChanged);
    on<OrderPriceUpdated>(_onPriceUpdated);
    on<OrderBalanceUpdated>(_onBalanceUpdated);
    on<OrderHeldQuantityUpdated>(_onHeldQuantityUpdated);
    on<OrderSubmitted>(_onSubmitted);
    on<OrderReset>(_onReset);
  }

  /// Initialises [OrderFormState] with the pre-filled values.
  void _onOpened(OrderFormOpened event, Emitter<OrderState> emit) {
    emit(OrderFormState(
      symbol: event.symbol,
      side: event.side ?? OrderSide.buy,
      quantityText: '',
      ltp: event.ltp,
      walletBalance: event.walletBalance,
      heldQuantity: event.heldQuantity,
      error: null,
    ));
  }

  /// Toggles between buy and sell, clearing any validation error.
  void _onSideChanged(OrderSideChanged event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(side: event.side, error: null));
    }
  }

  /// Updates the quantity text and clears any stale validation error.
  void _onQuantityChanged(
      OrderQuantityChanged event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(quantityText: event.text, error: null));
    }
  }

  /// Applies a live LTP update from the market feed.
  void _onPriceUpdated(OrderPriceUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(ltp: event.price));
    }
  }

  /// Applies a live wallet balance update so buy validation is always current.
  void _onBalanceUpdated(OrderBalanceUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(walletBalance: event.balance));
    }
  }

  /// Applies a live held-quantity update so sell validation is always current.
  void _onHeldQuantityUpdated(
      OrderHeldQuantityUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(heldQuantity: event.heldQuantity));
    }
  }

  /// Validates the form and, if valid, executes the order:
  /// updates holdings, wallet balance, and order history in storage.
  Future<void> _onSubmitted(
      OrderSubmitted event, Emitter<OrderState> emit) async {
    if (state is! OrderFormState) return;
    final s = state as OrderFormState;

    // Validate quantity — must be a whole number greater than zero.
    final qty = int.tryParse(s.quantityText.trim());
    if (qty == null || qty <= 0) {
      emit(s.copyWith(error: 'Enter a valid quantity (whole number > 0)'));
      return;
    }

    final orderValue = preciseMultiply(qty.toDouble(), s.ltp);

    if (s.side == OrderSide.buy) {
      // Validate sufficient wallet balance.
      if (orderValue > s.walletBalance) {
        emit(s.copyWith(
          error:
              'Insufficient balance. Need ₹${orderValue.toStringAsFixed(2)}, '
              'have ₹${s.walletBalance.toStringAsFixed(2)}',
        ));
        return;
      }
    } else {
      // Validate sufficient held quantity.
      if (s.heldQuantity == 0) {
        emit(s.copyWith(error: 'You do not hold any ${s.symbol} shares'));
        return;
      }
      if (qty > s.heldQuantity) {
        emit(s.copyWith(
          error: 'You hold only ${s.heldQuantity} shares of ${s.symbol}',
        ));
        return;
      }
    }

    emit(OrderProcessing());

    try {
      // Re-read storage to avoid overwriting concurrent changes.
      final holdings = await _repository.getHoldings();
      final orders = await _repository.getOrders();
      var balance = await _repository.getWalletBalance();

      final order = Order(
        id: _uuid.v4(),
        symbol: s.symbol,
        side: s.side,
        quantity: qty,
        price: s.ltp,
        timestamp: DateTime.now(),
      );

      List<Holding> updatedHoldings = List.from(holdings);

      if (s.side == OrderSide.buy) {
        final idx = updatedHoldings.indexWhere((h) => h.symbol == s.symbol);
        if (idx >= 0) {
          // Update average cost using weighted average formula.
          final existing = updatedHoldings[idx];
          final newAvg =
              computeAvgCost(existing.quantity, existing.avgCost, qty, s.ltp);
          updatedHoldings[idx] = existing.copyWith(
            quantity: existing.quantity + qty,
            avgCost: newAvg,
          );
        } else {
          // First buy of this symbol — create a new holding.
          updatedHoldings.add(Holding(
            symbol: s.symbol,
            quantity: qty,
            avgCost: s.ltp,
          ));
        }
        balance = preciseSubtract(balance, orderValue);
      } else {
        final idx = updatedHoldings.indexWhere((h) => h.symbol == s.symbol);
        if (idx >= 0) {
          final existing = updatedHoldings[idx];
          final newQty = existing.quantity - qty;
          if (newQty == 0) {
            // Full exit — remove the holding.
            updatedHoldings.removeAt(idx);
          } else {
            updatedHoldings[idx] = existing.copyWith(quantity: newQty);
          }
        }
        balance = preciseAdd(balance, orderValue);
      }

      // Persist all changes atomically (best-effort with SharedPreferences).
      await _repository.saveHoldings(updatedHoldings);
      await _repository.saveOrders([...orders, order]);
      await _repository.saveWalletBalance(balance);

      emit(OrderSuccess(
        order: order,
        newBalance: balance,
        updatedHoldings: updatedHoldings,
      ));
    } catch (e) {
      emit(OrderFailure(e.toString()));
    }
  }

  /// Resets the bloc to [OrderInitial] when the form is dismissed.
  void _onReset(OrderReset event, Emitter<OrderState> emit) {
    emit(OrderInitial());
  }
}
