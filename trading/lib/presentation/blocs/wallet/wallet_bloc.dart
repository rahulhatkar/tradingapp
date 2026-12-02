import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../domain/repositories/portfolio_repository.dart';

part 'wallet_event.dart';
part 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final PortfolioRepository _repository;

  WalletBloc(this._repository) : super(WalletInitial()) {
    on<WalletLoadRequested>(_onLoad);
    on<WalletUpdated>(_onUpdated);
  }

  Future<void> _onLoad(WalletLoadRequested event, Emitter<WalletState> emit) async {
    final balance = await _repository.getWalletBalance();
    emit(WalletLoaded(balance: balance));
  }

  void _onUpdated(WalletUpdated event, Emitter<WalletState> emit) {
    emit(WalletLoaded(balance: event.balance));
  }
}
