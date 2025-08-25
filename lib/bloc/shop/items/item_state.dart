import 'package:equatable/equatable.dart';
import '../../../data/shop_item_model.dart'; // Import your shop item model

abstract class ShopItemState extends Equatable {
  const ShopItemState();

  @override
  List<Object?> get props => [];
}

class ShopItemInitial extends ShopItemState {}

class ShopItemLoading extends ShopItemState {}

class ShopItemLoaded extends ShopItemState {
  final List<ShopItem> items;

  const ShopItemLoaded({required this.items});

  @override
  List<Object?> get props => [items];
}

class ShopItemError extends ShopItemState {
  final String message;

  const ShopItemError({required this.message});

  @override
  List<Object?> get props => [message];
}
