import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/cart_model.dart';
import 'package:yerase/repositories/ecommerce_repository.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final ShopRepository _shopRepository;

  CartBloc({required ShopRepository shopRepository})
      : _shopRepository = shopRepository,
        super(CartInitial()) {
    on<LoadCartItems>(_onLoadCartItems);
    on<RemoveItemFromCart>(_onRemoveItemFromCart);
    on<ConfirmPayment>(_onConfirmPayment);
    on<ClearCart>(_onClearCart);
  }

  Future<void> _onLoadCartItems(LoadCartItems event, Emitter<CartState> emit) async {
    emit(CartLoading());
    log("CartBloc: Fetching cart items.", name: "CartBloc");

    final result = await _shopRepository.getCartItems();
    result.fold(
          (failure) => emit(CartError(failure.reason)),
          (cart) => emit(CartLoaded(cart)),
    );
  }

  Future<void> _onRemoveItemFromCart(RemoveItemFromCart event, Emitter<CartState> emit) async {
    log("CartBloc: Removing item ${event.itemId}", name: "CartBloc");

    final result = await _shopRepository.removeItemFromCart(event.itemId);
    result.fold(
          (failure) => emit(CartActionFailure(failure.reason)),
          (successMessage) {
        emit(CartActionSuccess(successMessage));
        add(LoadCartItems());
      },
    );
  }

  Future<void> _onConfirmPayment(ConfirmPayment event, Emitter<CartState> emit) async {

    log("CartBloc: Submitting payment.", name: "CartBloc");

    final result = await _shopRepository.confirmPayment(
      phone: event.phone,
      paymentMethodId: event.paymentMethodId,
      proofImage: event.proofImage,
    );

    result.fold(
          (failure) {
        log("CartBloc: Payment submission failed: ${failure.reason}", name: "CartBloc");
        emit(CartActionFailure(failure.reason));
      },
          (successMessage) {
        log("CartBloc: Payment submitted successfully.", name: "CartBloc");
        emit(CheckoutSuccess(successMessage));
      },
    );
  }

  void _onClearCart(ClearCart event, Emitter<CartState> emit) {
    log("CartBloc: Clearing cart.", name: "CartBloc");
    emit(CartCleared());
    emit(CartLoaded(Cart(items: [], totalPrice: 0.0)));
  }
}
