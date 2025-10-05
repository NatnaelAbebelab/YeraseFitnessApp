part of 'ecommerce_payment_bloc.dart';

abstract class EcommercePaymentState extends Equatable {
  const EcommercePaymentState();

  @override
  List<Object> get props => [];
}

class EcommercePaymentInitial extends EcommercePaymentState {}

class EcommercePaymentLoading extends EcommercePaymentState {}

class EcommercePaymentLoaded extends EcommercePaymentState {
  final List<EcommercePayment> transactions;

  const EcommercePaymentLoaded(this.transactions);

  @override
  List<Object> get props => [transactions];
}

class EcommercePaymentError extends EcommercePaymentState {
  final String message;

  const EcommercePaymentError(this.message);

  @override
  List<Object> get props => [message];
}
