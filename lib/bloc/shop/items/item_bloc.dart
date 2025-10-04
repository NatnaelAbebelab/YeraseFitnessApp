import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/shop_item_model.dart';
import '../../../repositories/ecommerce_repository.dart';
import 'item_event.dart';
import 'item_state.dart';

const int _defaultInitialPageSize = 10;
const int _pageSizeIncrement = 10;

class ShopItemBloc extends Bloc<ShopItemEvent, ShopItemState> {
  final ShopRepository shopRepository;

  int _currentPageSize = _defaultInitialPageSize;
  bool _hasNextPage = true;
  List<ShopItem> _currentItems = [];

  String? _currentCategoryId;
  int? _currentMinPrice;
  int? _currentMaxPrice;

  bool get canCurrentlyLoadMore => _hasNextPage && !(state is ShopItemLoading && (state as ShopItemLoading).isFetchingMore);

  ShopItemBloc({required this.shopRepository}) : super(ShopItemInitial()) {
    on<LoadShopItems>(_onLoadShopItems);
    on<LoadMoreShopItems>(_onLoadMoreShopItems);
    on<AddItemToCartEvent>(_onAddItemToCart);
    on<AddItemToWishlistEvent>(_onAddItemToWishlist);
    on<RemoveItemFromWishlistEvent>(_onRemoveItemFromWishlist);
    on<ShopItemDetail>(_onFetchShopItemDetail);
    on<SubmitReviewEvent>(_onSubmitReview);
  }

  Future<void> _onLoadShopItems(LoadShopItems event, Emitter<ShopItemState> emit) async {
    if (event.isInitialLoad) {
      _currentPageSize = _defaultInitialPageSize;
      _currentItems = [];
      _hasNextPage = true;
      _currentCategoryId = event.categoryId;
      _currentMinPrice = event.minPrice;
      _currentMaxPrice = event.maxPrice;
    }

    emit(ShopItemLoading(items: _currentItems, isFetchingMore: !event.isInitialLoad));

    final result = await shopRepository.getShopItems(
      categoryId: _currentCategoryId,
      minPrice: _currentMinPrice,
      maxPrice: _currentMaxPrice,
      page: 1,
      pageSize: _currentPageSize,
    );

    result.fold(
          (failure) {
        log("ShopItemBloc: Error loading items - ${failure.reason}", name: "ShopItemBloc");
        emit(ShopItemError(message: failure.reason, items: _currentItems));
      },
          (data) {
        final List<ShopItem> fetchedItems = data['items'] as List<ShopItem>? ?? [];
        _hasNextPage = data['hasNextPage'] as bool? ?? false;

        _currentItems = fetchedItems;

        log("ShopItemBloc: Items loaded. Count: ${_currentItems.length}. PageSize: $_currentPageSize. HasNextPage: $_hasNextPage", name: "ShopItemBloc");
        emit(ShopItemLoaded(items: List.from(_currentItems), hasMore: _hasNextPage));
      },
    );
  }

  Future<void> _onLoadMoreShopItems(LoadMoreShopItems event, Emitter<ShopItemState> emit) async {
    if (!canCurrentlyLoadMore) {
      log("ShopItemBloc: Cannot load more. HasNextPage: $_hasNextPage, State: $state", name: "ShopItemBloc");
      return;
    }

    _currentPageSize += _pageSizeIncrement;
    log("ShopItemBloc: LoadMore triggered. New PageSize: $_currentPageSize", name: "ShopItemBloc");

    add(LoadShopItems(
      categoryId: _currentCategoryId,
      minPrice: _currentMinPrice,
      maxPrice: _currentMaxPrice,
      isInitialLoad: false,
    ));
  }

  Future<void> _onAddItemToCart(AddItemToCartEvent event, Emitter<ShopItemState> emit) async {
    emit(ShopItemActionProcessing(processingItemId: event.itemId, currentItems: List.from(state.items)));
    log("ShopItemBloc: Adding item ${event.itemId} to cart.", name: "ShopItemBloc");

    final result = await shopRepository.addItemToCart(
      itemId: event.itemId,
      quantity: event.quantity,
      color: event.color,
      measurement: event.measurement,
    );

    result.fold(
          (failure) {
        log("ShopItemBloc: Error adding item ${event.itemId} to cart - ${failure.reason}", name: "ShopItemBloc");
        emit(AddToCartFailureState(itemId: event.itemId, error: failure.reason, currentItems: List.from(state.items)));
      },
          (successMessage) {
        log("ShopItemBloc: Item ${event.itemId} added to cart successfully. Message: $successMessage", name: "ShopItemBloc");
        emit(AddToCartSuccessState(itemId: event.itemId, message: successMessage, currentItems: List.from(state.items)));
      },
    );
  }

  Future<void> _onAddItemToWishlist(AddItemToWishlistEvent event, Emitter<ShopItemState> emit) async {
    emit(ShopItemActionProcessing(processingItemId: event.itemId, currentItems: List.from(state.items)));
    log("ShopItemBloc: Adding item ${event.itemId} to wishlist.", name: "ShopItemBloc");

    final result = await shopRepository.addItemToWishlist(event.itemId);

    result.fold(
          (failure) {
        log("ShopItemBloc: Error adding item ${event.itemId} to wishlist - ${failure.reason}", name: "ShopItemBloc");
        emit(AddToWishlistFailureState(itemId: event.itemId, error: failure.reason, currentItems: List.from(state.items)));
      },
          (successMessage) {
        log("ShopItemBloc: Item ${event.itemId} added to wishlist successfully. Message: $successMessage", name: "ShopItemBloc");
        emit(AddToWishlistSuccessState(itemId: event.itemId, message: successMessage, currentItems: List.from(state.items)));
      },
    );
  }

  Future<void> _onRemoveItemFromWishlist(RemoveItemFromWishlistEvent event, Emitter<ShopItemState> emit) async {
    emit(ShopItemActionProcessing(processingItemId: event.itemId, currentItems: List.from(state.items)));
    log("ShopItemBloc: Removing item ${event.itemId} from wishlist.", name: "ShopItemBloc");

    final result = await shopRepository.removeItemFromWishlist(event.itemId);

    result.fold(
          (failure) {
        log("ShopItemBloc: Error removing item ${event.itemId} from wishlist - ${failure.reason}", name: "ShopItemBloc");
        emit(RemoveFromWishlistFailureState(itemId: event.itemId, error: failure.reason, currentItems: List.from(state.items)));
      },
          (successMessage) {
        log("ShopItemBloc: Item ${event.itemId} removed from wishlist successfully. Message: $successMessage", name: "ShopItemBloc");
        emit(RemoveFromWishlistSuccessState(itemId: event.itemId, message: successMessage, currentItems: List.from(state.items)));
      },
    );
  }

  Future<void> _onFetchShopItemDetail(ShopItemDetail event, Emitter<ShopItemState> emit) async {
    emit(ShopItemDetailLoading(items: const []));
    log("ShopItemBloc: Fetching detail for item ${event.itemId}.", name: "ShopItemBloc");

    final result = await shopRepository.getShopItemDetail(event.itemId);

    result.fold(
          (failure) {
        log("ShopItemBloc: Error fetching item detail ${event.itemId} - ${failure.reason}", name: "ShopItemBloc");
        emit(ShopItemDetailError(message: failure.reason, items: const []));
      },
          (itemDetailData) {
        log("ShopItemBloc: Item detail ${event.itemId} fetched successfully.", name: "ShopItemBloc");
        emit(ShopItemDetailLoaded(itemDetail: itemDetailData, items: const []));
      },
    );
  }

  Future<void> _onSubmitReview(SubmitReviewEvent event, Emitter<ShopItemState> emit) async {
    emit(ShopItemActionProcessing(processingItemId: event.itemId, currentItems: List.from(state.items)));
    log("ShopItemBloc: Submitting review for item ${event.itemId}.", name: "ShopItemBloc");

    final result = await shopRepository.submitReview(
      itemId: event.itemId,
      rating: event.rating,
      review: event.review,
    );
    result.fold(
          (failure) => emit(SubmitReviewFailureState(failure.reason)),
          (successMessage) => emit(SubmitReviewSuccessState(successMessage)),
    );
  }
}
