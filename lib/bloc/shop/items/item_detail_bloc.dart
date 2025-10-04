import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/shop_item_detail_model.dart';
import 'package:yerase/repositories/ecommerce_repository.dart';

part 'item_detail_event.dart';
part 'item_detail_state.dart';

class ShopItemDetailBloc extends Bloc<ShopItemDetailEvent, ShopItemDetailState> {
  final ShopRepository shopRepository;

  ShopItemDetailBloc({required this.shopRepository}) : super(ShopItemDetailInitial()) {
    on<FetchShopItemDetail>(_onFetchShopItemDetail);
    on<AddItemToCart>(_onAddItemToCart);
    on<SubmitReview>(_onSubmitReview);
    on<AddItemToWishlist>(_onAddItemToWishlist);
    on<RemoveItemFromWishlist>(_onRemoveItemFromWishlist);
  }

  Future<void> _onFetchShopItemDetail(FetchShopItemDetail event, Emitter<ShopItemDetailState> emit) async {
    final currentState = state;
    emit(ShopItemDetailLoading(previousState: currentState));

    final result = await shopRepository.getShopItemDetail(event.itemId);

    result.fold(
          (failure) => emit(ShopItemDetailError(failure.reason)),
          (itemDetailData) => emit(ShopItemDetailLoaded(itemDetailData)),
    );
  }

  Future<void> _onAddItemToCart(AddItemToCart event, Emitter<ShopItemDetailState> emit) async {
    final result = await shopRepository.addItemToCart(
      itemId: event.itemId,
      quantity: event.quantity,
      color: event.color,
      measurement: event.measurement,
    );

    result.fold(
          (failure) => emit(ShopItemDetailActionFailure(failure.reason)),
          (successMessage) => emit(ShopItemDetailActionSuccess(successMessage)),
    );
  }

  Future<void> _onSubmitReview(SubmitReview event, Emitter<ShopItemDetailState> emit) async {
    final result = await shopRepository.submitReview(
      itemId: event.itemId,
      rating: event.rating,
      review: event.review,
    );

    result.fold(
          (failure) {
        emit(ShopItemDetailActionFailure(failure.reason));
      },
          (successMessage) {
        emit(ShopItemDetailActionSuccess(successMessage));
        add(FetchShopItemDetail(event.itemId));
      },
    );
  }

  Future<void> _onAddItemToWishlist(AddItemToWishlist event, Emitter<ShopItemDetailState> emit) async {
    final result = await shopRepository.addItemToWishlist(event.itemId);

    result.fold(
          (failure) => emit(ShopItemDetailActionFailure(failure.reason)),
          (successMessage) => emit(ShopItemDetailActionSuccess(successMessage)),
    );
  }

  Future<void> _onRemoveItemFromWishlist(RemoveItemFromWishlist event, Emitter<ShopItemDetailState> emit) async {
    final result = await shopRepository.removeItemFromWishlist(event.itemId);

    result.fold(
          (failure) => emit(ShopItemDetailActionFailure(failure.reason)),
          (successMessage) => emit(ShopItemDetailActionSuccess(successMessage)),
    );
  }
}
