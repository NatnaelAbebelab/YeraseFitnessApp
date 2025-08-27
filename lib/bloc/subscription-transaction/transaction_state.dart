part of 'transaction_bloc.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();

  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class PackagePaymentHistoryLoaded extends TransactionState {
  final List<PackagePaymentConfirmation> transactions;

  const PackagePaymentHistoryLoaded(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

class TransactionError extends TransactionState {
  final String message;

  const TransactionError(this.message);

  @override
  List<Object?> get props => [message];
}

class UserProfileForTransactionLoading extends TransactionState {}

class UserProfileForTransactionLoaded extends TransactionState {
  final UserProfile userProfile;

  const UserProfileForTransactionLoaded(this.userProfile);

  @override
  List<Object> get props => [userProfile];
}

class UserProfileForTransactionError extends TransactionState {
  final String message;

  const UserProfileForTransactionError(this.message);

  @override
  List<Object> get props => [message];
}
