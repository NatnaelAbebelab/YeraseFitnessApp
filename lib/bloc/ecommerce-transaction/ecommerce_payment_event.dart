part of 'ecommerce_payment_bloc.dart';

abstract class EcommercePaymentEvent extends Equatable {
  const EcommercePaymentEvent();

  @override
  List<Object> get props => [];
}

class FetchEcommercePayments extends EcommercePaymentEvent {
  final int userId;

  const FetchEcommercePayments({required this.userId});

  @override
  List<Object> get props => [userId];
}
