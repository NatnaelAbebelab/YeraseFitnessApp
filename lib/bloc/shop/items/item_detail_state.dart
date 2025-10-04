part of 'item_detail_bloc.dart';

abstract class ShopItemDetailState extends Equatable {
  const ShopItemDetailState();
  @override
  List<Object> get props => [];
}

class ShopItemDetailInitial extends ShopItemDetailState {}
class ShopItemDetailLoading extends ShopItemDetailState {
  final ShopItemDetailState? previousState;
  const ShopItemDetailLoading({this.previousState});
}

class ShopItemDetailLoaded extends ShopItemDetailState {
  final ShopItemDetailData itemDetail;
  const ShopItemDetailLoaded(this.itemDetail);
  @override
  List<Object> get props => [itemDetail];
}

class ShopItemDetailError extends ShopItemDetailState {
  final String message;
  const ShopItemDetailError(this.message);
  @override
  List<Object> get props => [message];
}

class ShopItemDetailActionSuccess extends ShopItemDetailState {
  final String message;
  const ShopItemDetailActionSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class ShopItemDetailActionFailure extends ShopItemDetailState {
  final String error;
  const ShopItemDetailActionFailure(this.error);
  @override
  List<Object> get props => [error];
}
