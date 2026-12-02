part of 'wallet_bloc.dart';

/// Base class for all states emitted by [WalletBloc].
abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object?> get props => [];
}

/// Balance has not been loaded from storage yet.
class WalletInitial extends WalletState {}

/// Balance is available and kept live by order executions.
class WalletLoaded extends WalletState {
  /// Current available balance in INR.
  final double balance;

  const WalletLoaded({required this.balance});

  @override
  List<Object?> get props => [balance];
}
