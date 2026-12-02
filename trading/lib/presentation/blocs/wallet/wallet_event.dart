part of 'wallet_bloc.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

class WalletLoadRequested extends WalletEvent {
  const WalletLoadRequested();
}

class WalletUpdated extends WalletEvent {
  final double balance;
  const WalletUpdated(this.balance);
  @override
  List<Object?> get props => [balance];
}
