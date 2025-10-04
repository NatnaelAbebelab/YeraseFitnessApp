part of 'item_detail_bloc.dart';

abstract class ShopItemDetailEvent extends Equatable {
  const ShopItemDetailEvent();
  @override
  List<Object?> get props => [];
}

class FetchShopItemDetail extends ShopItemDetailEvent {
  final String itemId;
  const FetchShopItemDetail(this.itemId);
  @override
  List<Object> get props => [itemId];
}

class AddItemToCart extends ShopItemDetailEvent {
  final String itemId;
  final int quantity;
  final String? color;
  final String? measurement;

  const AddItemToCart({
    required this.itemId,
    required this.quantity,
    this.color,
    this.measurement,
  });

  @override
  List<Object?> get props => [itemId, quantity, color, measurement];
}

class AddItemToWishlist extends ShopItemDetailEvent {
  final String itemId;
  const AddItemToWishlist(this.itemId);
  @override
  List<Object> get props => [itemId];
}

class RemoveItemFromWishlist extends ShopItemDetailEvent {
  final String itemId;
  const RemoveItemFromWishlist(this.itemId);
  @override
  List<Object> get props => [itemId];
}

class SubmitReview extends ShopItemDetailEvent {
  final String itemId;
  final double rating;
  final String review;

  const SubmitReview({
    required this.itemId,
    required this.rating,
    required this.review,
  });

  @override
  List<Object> get props => [itemId, rating, review];
}
