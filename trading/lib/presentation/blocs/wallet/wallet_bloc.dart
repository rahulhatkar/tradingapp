import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/repositories/portfolio_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

/// Manages the user's simulated wallet balance.
///
/// The balance is loaded from storage on startup and updated after each
/// order execution by [OrderBloc] via [WalletUpdated].
class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final PortfolioRepository _repository;

  WalletBloc(this._repository) : super(WalletInitial()) {
    on<WalletLoadRequested>(_onLoad);
    on<WalletUpdated>(_onUpdated);
  }

  /// Reads the balance from storage and emits [WalletLoaded].
  Future<void> _onLoad(
      WalletLoadRequested event, Emitter<WalletState> emit) async {
    final balance = await _repository.getWalletBalance();
    emit(WalletLoaded(balance: balance));
  }

  /// Replaces the balance with the value from a completed order.
  void _onUpdated(WalletUpdated event, Emitter<WalletState> emit) {
    emit(WalletLoaded(balance: event.balance));
  }
}
