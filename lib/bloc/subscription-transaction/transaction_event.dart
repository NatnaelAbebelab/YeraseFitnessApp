part of 'transaction_bloc.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();

  @override
  List<Object?> get props => [];
}

class FetchPackagePaymentHistory extends TransactionEvent {
  final int userId;

  const FetchPackagePaymentHistory({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class FetchUserProfileForTransaction extends TransactionEvent {
  const FetchUserProfileForTransaction();
}