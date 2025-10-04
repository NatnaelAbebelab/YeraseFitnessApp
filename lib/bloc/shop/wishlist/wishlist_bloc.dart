import 'dart:async';
import 'dart:developer';import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/wishlist_item_model.dart';
import 'package:yerase/repositories/ecommerce_repository.dart';

part 'wishlist_event.dart';
part 'wishlist_state.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final ShopRepository _shopRepository;

  WishlistBloc({required ShopRepository shopRepository})
      : _shopRepository = shopRepository,
        super(WishlistInitial()) {
    on<LoadWishlistItems>(_onLoadWishlistItems);
    on<RemoveItemFromWishlist>(_onRemoveItemFromWishlist);
  }

  Future<void> _onLoadWishlistItems(
      LoadWishlistItems event,
      Emitter<WishlistState> emit,
      ) async {
    emit(WishlistLoading());
    log("WishlistBloc: Fetching wishlist items.", name: "WishlistBloc");

    final result = await _shopRepository.getWishlistItems();

    result.fold(
          (failure) {
        log("WishlistBloc: Error fetching wishlist - ${failure.reason}", name: "WishlistBloc");
        emit(WishlistError(failure.reason));
      },
          (items) {
        log("WishlistBloc: Successfully loaded ${items.length} wishlist items.", name: "WishlistBloc");
        emit(WishlistLoaded(items));
      },
    );
  }

  Future<void> _onRemoveItemFromWishlist(
      RemoveItemFromWishlist event,
      Emitter<WishlistState> emit,
      ) async {
    log("WishlistBloc: Removing item ${event.itemId} from wishlist.", name: "WishlistBloc");

    final result = await _shopRepository.removeItemFromWishlist(event.itemId);

    result.fold(
          (failure) {
        log("WishlistBloc: Error removing item - ${failure.reason}", name: "WishlistBloc");
        emit(WishlistActionFailure(failure.reason));
      },
          (successMessage) {
        log("WishlistBloc: Successfully removed item. Message: $successMessage", name: "WishlistBloc");
        emit(WishlistActionSuccess(successMessage));
        add(LoadWishlistItems());
      },
    );
  }
}
