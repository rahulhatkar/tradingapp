import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

import '../../../core/utils/formatting.dart';
import '../../../domain/entities/holding.dart';
import '../../../domain/entities/order.dart';
import '../../../domain/repositories/portfolio_repository.dart';

part 'order_event.dart';
part 'order_state.dart';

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

  void _onSideChanged(OrderSideChanged event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(side: event.side, error: null));
    }
  }

  void _onQuantityChanged(
      OrderQuantityChanged event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(quantityText: event.text, error: null));
    }
  }

  void _onPriceUpdated(OrderPriceUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(ltp: event.price));
    }
  }

  void _onBalanceUpdated(OrderBalanceUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(walletBalance: event.balance));
    }
  }

  void _onHeldQuantityUpdated(
      OrderHeldQuantityUpdated event, Emitter<OrderState> emit) {
    if (state is OrderFormState) {
      final s = state as OrderFormState;
      emit(s.copyWith(heldQuantity: event.heldQuantity));
    }
  }

  Future<void> _onSubmitted(
      OrderSubmitted event, Emitter<OrderState> emit) async {
    if (state is! OrderFormState) return;
    final s = state as OrderFormState;

    // Parse quantity
    final qty = int.tryParse(s.quantityText.trim());
    if (qty == null || qty <= 0) {
      emit(s.copyWith(error: 'Enter a valid quantity (whole number > 0)'));
      return;
    }

    final orderValue = preciseMultiply(qty.toDouble(), s.ltp);

    if (s.side == OrderSide.buy) {
      if (orderValue > s.walletBalance) {
        emit(s.copyWith(
          error:
              'Insufficient balance. Need ₹${orderValue.toStringAsFixed(2)}, '
              'have ₹${s.walletBalance.toStringAsFixed(2)}',
        ));
        return;
      }
    } else {
      if (qty > s.heldQuantity) {
        emit(s.copyWith(
          error: 'You hold only ${s.heldQuantity} shares of ${s.symbol}',
        ));
        return;
      }
      if (s.heldQuantity == 0) {
        emit(s.copyWith(error: 'You do not hold any ${s.symbol} shares'));
        return;
      }
    }

    emit(OrderProcessing());

    try {
      // Load current data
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

      // Update holdings
      List<Holding> updatedHoldings = List.from(holdings);
      if (s.side == OrderSide.buy) {
        final idx = updatedHoldings.indexWhere((h) => h.symbol == s.symbol);
        if (idx >= 0) {
          final existing = updatedHoldings[idx];
          final newAvg =
              computeAvgCost(existing.quantity, existing.avgCost, qty, s.ltp);
          updatedHoldings[idx] = existing.copyWith(
            quantity: existing.quantity + qty,
            avgCost: newAvg,
          );
        } else {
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
            updatedHoldings.removeAt(idx);
          } else {
            updatedHoldings[idx] = existing.copyWith(quantity: newQty);
          }
        }
        balance = preciseAdd(balance, orderValue);
      }

      // Save all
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

  void _onReset(OrderReset event, Emitter<OrderState> emit) {
    emit(OrderInitial());
  }
}
