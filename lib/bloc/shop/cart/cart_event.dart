part of 'cart_bloc.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object> get props => [];
}

class LoadCartItems extends CartEvent {}

class RemoveItemFromCart extends CartEvent {
  final String itemId;
  const RemoveItemFromCart(this.itemId);
  @override
  List<Object> get props => [itemId];
}

class ConfirmPayment extends CartEvent {
  final String phone;
  final String paymentMethodId;
  final File proofImage;

  const ConfirmPayment({
    required this.phone,
    required this.paymentMethodId,
    required this.proofImage,
  });

  @override
  List<Object> get props => [phone, paymentMethodId, proofImage];
}

class ClearCart extends CartEvent {}