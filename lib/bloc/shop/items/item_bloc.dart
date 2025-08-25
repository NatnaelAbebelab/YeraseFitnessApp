import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../repositories/shop_repository.dart'; // your ShopRepository
import 'item_event.dart';
import 'item_state.dart';

class ShopItemBloc extends Bloc<ShopItemEvent, ShopItemState> {
  final ShopRepository shopRepository;

  ShopItemBloc({required this.shopRepository}) : super(ShopItemInitial()) {
    on<LoadShopItems>(_onLoadShopItems);
  }

  Future<void> _onLoadShopItems(LoadShopItems event, Emitter<ShopItemState> emit) async {
    emit(ShopItemLoading());
    final res = await shopRepository.getShopItems();
    res.fold(
          (failure) => emit(ShopItemError(message: failure.reason)),
          (items) => emit(ShopItemLoaded(items: items)),
    );
  }
}
