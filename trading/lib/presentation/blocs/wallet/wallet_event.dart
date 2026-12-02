part of 'wallet_bloc.dart';

/// Base class for all events handled by [WalletBloc].
abstract class WalletEvent extends Equatable {
  const WalletEvent();
  @override
  List<Object?> get props => [];
}

/// Triggers loading of the persisted wallet balance from storage.
class WalletLoadRequested extends WalletEvent {
  const WalletLoadRequested();
}

/// Pushes a new balance value into the bloc after an order executes.
class WalletUpdated extends WalletEvent {
  final double balance;
  const WalletUpdated(this.balance);
  @override
  List<Object?> get props => [balance];
}
