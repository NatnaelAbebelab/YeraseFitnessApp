part of 'cart_bloc.dart';

abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object> get props => [];
}

class CartInitial extends CartState {}

class CartLoading extends CartState {}

class CartLoaded extends CartState {
  final Cart cart;
  const CartLoaded(this.cart);
  @override
  List<Object> get props => [cart];
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);
  @override
  List<Object> get props => [message];
}

class CartActionSuccess extends CartState {
  final String message;
  const CartActionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class CartActionFailure extends CartState {
  final String message;
  const CartActionFailure(this.message);
  @override
  List<Object> get props => [message];
}

class CheckoutSuccess extends CartState {
  final String message;
  const CheckoutSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class CartCleared extends CartState {}