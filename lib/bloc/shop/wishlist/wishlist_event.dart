part of 'wishlist_bloc.dart';

abstract class WishlistEvent extends Equatable {
  const WishlistEvent();

  @override
  List<Object> get props => [];
}

class LoadWishlistItems extends WishlistEvent {}

class RemoveItemFromWishlist extends WishlistEvent {
  final String itemId;

  const RemoveItemFromWishlist(this.itemId);

  @override
  List<Object> get props => [itemId];
}