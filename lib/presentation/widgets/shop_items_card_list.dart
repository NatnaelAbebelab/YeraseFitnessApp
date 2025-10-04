import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/presentation/widgets/shop_item_card.dart';
import '../../bloc/shop/items/item_bloc.dart';
import '../../bloc/shop/items/item_event.dart';
import '../../bloc/shop/items/item_state.dart';
import '../../config/router.dart';

class ShopItemListHorizontalScroll extends StatelessWidget {
  const ShopItemListHorizontalScroll({super.key});

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        final bloc = context.read<ShopItemBloc>();
        if (bloc.state is ShopItemInitial) {
          bloc.add(LoadShopItems());
        }
      }
    });    const double cardWidth = 160.0;
    const double cardHeight = 270.0 + 23.0 + 7.0;

    return SizedBox(
      height: cardHeight,
      child: BlocConsumer<ShopItemBloc, ShopItemState>(
        listener: (context, state) {
          if (state is ShopItemError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        buildWhen: (previous, current) {
          return current is ShopItemInitial ||
              current is ShopItemLoading ||
              current is ShopItemLoaded ||
              current is ShopItemError;
        },
        builder: (context, state) {
          log("ShopItemListHorizontalScroll - Builder for state: $state, items: ${state.items.length}", name: "ShopItemListHorizontalScroll");
          if (state is ShopItemLoading && state.items.isEmpty && !state.isFetchingMore) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ShopItemLoaded) {
            final itemsToDisplay = state.items;
            if (itemsToDisplay.isEmpty) {
              return const Center(child: Text("No items available"));
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: itemsToDisplay.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(right: index == itemsToDisplay.length - 1 ? 0 : 16),
                    child: SizedBox(
                      width: cardWidth,
                      child: ShopItemCard(
                        key: ValueKey(item.id),
                        itemId: item.id,
                        thumbnailFilename: item.thumbnail,
                        name: item.name,
                        category: item.category,
                        overview: item.overview,
                        price: item.price.toString(),
                        totalQuantity: item.quantity.toString(),
                        totalPurchasedCount: item.totalPurchasedCount.toString(),
                        onTap: () => context.goNamed(
                          RouteName.itemsDetail,
                          pathParameters: {'itemId': item.id},
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          } else if (state is ShopItemError) {
            return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text("Error: ${state.message}", textAlign: TextAlign.center),
                ));
          } else if (state is ShopItemInitial) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.items.isNotEmpty && (state is ShopItemLoading || state is ShopItemError)) {
            final itemsToDisplay = state.items;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              child: Row(
                children: itemsToDisplay.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(right: index == itemsToDisplay.length - 1 ? 0 : 16),
                    child: SizedBox(
                      width: cardWidth,
                      child: ShopItemCard(
                        key: ValueKey(item.id),
                        itemId: item.id,
                        thumbnailFilename: item.thumbnail,
                        name: item.name,
                        category: item.category,
                        overview: item.overview,
                        price: item.price.toString(),
                        totalQuantity: item.quantity.toString(),
                        totalPurchasedCount: item.totalPurchasedCount.toString(),
                        onTap: () => log('Tapped on shop item: ${item.name}'),
                      ),
                    ),
                  );
                }).toList(),
              ),
            );
          }
          log("ShopItemListHorizontalScroll - Fallback to SizedBox.shrink() for state: $state", name: "ShopItemListHorizontalScroll");
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

