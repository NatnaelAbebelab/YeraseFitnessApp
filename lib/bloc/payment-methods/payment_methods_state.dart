part of 'payment_methods_bloc.dart';

abstract class PaymentMethodsState extends Equatable {
  const PaymentMethodsState();
  @override
  List<Object> get props => [];
}

class PaymentMethodsInitial extends PaymentMethodsState {}
class PaymentMethodsLoading extends PaymentMethodsState {}
class PaymentMethodsLoaded extends PaymentMethodsState {
  final List<PaymentMethodModel> paymentMethods;
  const PaymentMethodsLoaded(this.paymentMethods);
  @override
  List<Object> get props => [paymentMethods];
}
class PaymentMethodsError extends PaymentMethodsState {
  final String message;
  const PaymentMethodsError(this.message);
  @override
  List<Object> get props => [message];
}