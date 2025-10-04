part of 'wishlist_bloc.dart';

abstract class WishlistState extends Equatable {
  const WishlistState();

  @override
  List<Object> get props => [];
}

class WishlistInitial extends WishlistState {}

class WishlistLoading extends WishlistState {}

class WishlistLoaded extends WishlistState {
  final List<WishlistItem> items;

  const WishlistLoaded(this.items);

  @override
  List<Object> get props => [items];
}

class WishlistError extends WishlistState {
  final String message;

  const WishlistError(this.message);

  @override
  List<Object> get props => [message];
}

class WishlistActionFailure extends WishlistState {
  final String error;
  const WishlistActionFailure(this.error);

  @override
  List<Object> get props => [error];
}

class WishlistActionSuccess extends WishlistState {
  final String message;
  const WishlistActionSuccess(this.message);

  @override
  List<Object> get props => [message];
}