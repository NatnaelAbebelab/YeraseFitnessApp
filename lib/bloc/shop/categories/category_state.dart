import 'package:equatable/equatable.dart';
import '../../../data/shop_item_category_model.dart';

abstract class ShopCategoryState extends Equatable {
  const ShopCategoryState();

  @override
  List<Object?> get props => [];
}

class ShopCategoryInitial extends ShopCategoryState {}

class ShopCategoryLoading extends ShopCategoryState {}

class ShopCategoryLoaded extends ShopCategoryState {
  final List<ShopItemCategoryModel> categories;

  const ShopCategoryLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

class ShopCategoryError extends ShopCategoryState {
  final String message;

  const ShopCategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
