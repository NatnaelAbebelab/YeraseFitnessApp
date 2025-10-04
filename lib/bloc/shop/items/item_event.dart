import 'package:equatable/equatable.dart';

abstract class ShopItemEvent extends Equatable {
  const ShopItemEvent();

  @override
  List<Object?> get props => [];
}

class LoadShopItems extends ShopItemEvent {
  final String? categoryId;
  final int? minPrice;
  final int? maxPrice;
  final bool isInitialLoad;

  const LoadShopItems({
    this.categoryId,
    this.minPrice,
    this.maxPrice,
    this.isInitialLoad = true,
  });

  @override
  List<Object?> get props => [categoryId, minPrice, maxPrice, isInitialLoad];
}
class LoadMoreShopItems extends ShopItemEvent {
  const LoadMoreShopItems();
}

class AddItemToCartEvent extends ShopItemEvent {
  final String itemId;
  final int? quantity;
  final String? color;
  final String? measurement;

  const AddItemToCartEvent({
    required this.itemId,
    this.quantity,
    this.color,
    this.measurement,
  });

  @override
  List<Object?> get props => [itemId, quantity, color, measurement];
}

class AddItemToWishlistEvent extends ShopItemEvent {
  final String itemId;

  const AddItemToWishlistEvent({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

class RemoveItemFromWishlistEvent extends ShopItemEvent {
  final String itemId;

  const RemoveItemFromWishlistEvent({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

class ShopItemDetail extends ShopItemEvent {
  final String itemId;

  const ShopItemDetail({required this.itemId});

  @override
  List<Object?> get props => [itemId];
}

class SubmitReviewEvent extends ShopItemEvent {
  final String itemId;
  final double rating;
  final String review;

  const SubmitReviewEvent({required this.itemId, required this.rating, required this.review});

  @override
  List<Object> get props => [itemId, rating, review];
}
