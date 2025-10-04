import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/exceptions/failure.dart';
import '../../../data/shop_item_category_model.dart';
import '../../../repositories/ecommerce_repository.dart';
import 'categories_event.dart';
import 'category_state.dart';

class ShopCategoryBloc extends Bloc<ShopCategoryEvent, ShopCategoryState> {
  final ShopRepository _shopRepository;

  ShopCategoryBloc({required ShopRepository shopRepository})
      : _shopRepository = shopRepository,
        super(ShopCategoryInitial()) {
    on<LoadShopCategories>(_onLoadShopCategories);
  }

  Future<void> _onLoadShopCategories(
      LoadShopCategories event,
      Emitter<ShopCategoryState> emit,
      ) async {
    emit(ShopCategoryLoading());
    final Either<Failure, List<ShopItemCategoryModel>> failureOrCategories =
    await _shopRepository.getShopCategories();

    failureOrCategories.fold(
          (failure) => emit(ShopCategoryError(failure.reason)),
          (categories) => emit(ShopCategoryLoaded(categories)),
    );
  }
}
