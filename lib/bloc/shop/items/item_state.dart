import 'package:equatable/equatable.dart';
import '../../../data/shop_item_detail_model.dart';
import '../../../data/shop_item_model.dart';

abstract class ShopItemState extends Equatable {
  final List<ShopItem> items;
  const ShopItemState({this.items = const []});

  @override
  List<Object?> get props => [items];
}

class ShopItemInitial extends ShopItemState {}

class ShopItemLoading extends ShopItemState {
  final bool isFetchingMore;

  const ShopItemLoading({super.items, this.isFetchingMore = false});

  @override
  List<Object?> get props => [super.items, isFetchingMore];
}

class ShopItemLoaded extends ShopItemState {
  final bool hasMore;

  const ShopItemLoaded({required super.items, required this.hasMore});

  @override
  List<Object?> get props => [super.items, hasMore];
}

class ShopItemError extends ShopItemState {
  final String message;

  const ShopItemError({required this.message, super.items});

  @override
  List<Object?> get props => [super.items, message];
}

class ShopItemActionProcessing extends ShopItemState {
  final String processingItemId;
  const ShopItemActionProcessing({required this.processingItemId, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, processingItemId];
}

class AddToCartSuccessState extends ShopItemState {
  final String itemId;
  final String message;
  const AddToCartSuccessState({required this.itemId, required this.message, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, message];
}

class AddToCartFailureState extends ShopItemState {
  final String itemId;
  final String error;
  const AddToCartFailureState({required this.itemId, required this.error, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, error];
}

class AddToWishlistSuccessState extends ShopItemState {
  final String itemId;
  final String message;
  const AddToWishlistSuccessState({required this.itemId, required this.message, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, message];
}

class AddToWishlistFailureState extends ShopItemState {
  final String itemId;
  final String error;
  const AddToWishlistFailureState({required this.itemId, required this.error, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, error];
}

class RemoveFromWishlistSuccessState extends ShopItemState {
  final String itemId;
  final String message;
  const RemoveFromWishlistSuccessState({required this.itemId, required this.message, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, message];
}

class RemoveFromWishlistFailureState extends ShopItemState {
  final String itemId;
  final String error;
  const RemoveFromWishlistFailureState({required this.itemId, required this.error, List<ShopItem> currentItems = const []})
      : super(items: currentItems);

  @override
  List<Object?> get props => [super.items, itemId, error];
}

class ShopItemDetailLoading extends ShopItemState {
  const ShopItemDetailLoading({super.items});
}

class ShopItemDetailLoaded extends ShopItemState {
  final ShopItemDetailData itemDetail;

  const ShopItemDetailLoaded({required this.itemDetail, super.items});

  @override
  List<Object?> get props => [super.items, itemDetail];
}

class ShopItemDetailError extends ShopItemState {
  final String message;

  const ShopItemDetailError({required this.message, super.items});

  @override
  List<Object?> get props => [super.items, message];
}

class SubmitReviewSuccessState extends ShopItemState {
  final String message;
  const SubmitReviewSuccessState(this.message);

  @override
  List<Object> get props => [message];
}

class SubmitReviewFailureState extends ShopItemState {
  final String error;
  const SubmitReviewFailureState(this.error);

  @override
  List<Object> get props => [error];
}