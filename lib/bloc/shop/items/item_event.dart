import 'package:equatable/equatable.dart';

abstract class ShopItemEvent extends Equatable {
  const ShopItemEvent();

  @override
  List<Object> get props => [];
}

class LoadShopItems extends ShopItemEvent {}