import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../repositories/shop_repository.dart'; // your ShopRepository
import 'categories_event.dart';
import 'category_state.dart';

class ShopCategoryBloc extends Bloc<ShopCategoryEvent, ShopCategoryState> {
  final ShopRepository shopRepository;

  ShopCategoryBloc({required this.shopRepository}) : super(ShopCategoryInitial()) {
    on<LoadShopCategories>(_onLoadShopCategories);
  }

  Future<void> _onLoadShopCategories(
      LoadShopCategories event,
      Emitter<ShopCategoryState> emit,
      ) async {
    emit(ShopCategoryLoading());
    final result = await shopRepository.getShopCategories();

    result.fold(
          (failure) => emit(ShopCategoryError(failure.reason)),
          (categories) => emit(ShopCategoryLoaded(categories)),
    );
  }
}
