import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/presentation/widgets/shop_item_card.dart'; // Your ShopItemCard widget

import '../../bloc/shop/items/item_bloc.dart'; // Adjust import paths
import '../../bloc/shop/items/item_event.dart'; // Adjust import paths
import '../../bloc/shop/items/item_state.dart'; // Adjust import paths// '

class ShopItemListHorizontalScroll extends StatelessWidget {
  const ShopItemListHorizontalScroll({super.key});

  @override
  Widget build(BuildContext context) {
    // Trigger loading shop items only if state is initial
    final state = context.watch<ShopItemBloc>().state;
    if (state is ShopItemInitial) {
      context.read<ShopItemBloc>().add(LoadShopItems());
    }

    return SizedBox(
      height: 270,
      child: BlocConsumer<ShopItemBloc, ShopItemState>(
        listener: (context, state) {
          if (state is ShopItemError) {
            // You can show a Snackbar or dialog here
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
        },
        builder: (context, state) {
          if (state is ShopItemLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ShopItemLoaded) {
            if (state.items.isEmpty) {
              return const Center(child: Text("No items available"));
            }
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: state.items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;

                  return Padding(
                    padding: EdgeInsets.only(right: index == state.items.length - 1 ? 0 : 16),
                    child: ShopItemCard(
                      thumbnailUrl: 'https://dev.yerasefitness.com/media/item/item-thumbnail/${item.thumbnail}',
                      name: item.name,
                      category: item.category,
                      overview: item.overview,
                      price: item.price,
                      totalQuantity: item.quantity,
                      totalPurchasedCount: item.totalPurchasedCount,
                      onTap: () => log('Tapped on shop item: ${item.name}'),
                    ),
                  );
                }).toList(),
              ),
            );
          } else if (state is ShopItemError) {
            return Center(child: Text(state.message));
          } else {
            // To handle ShopItemInitial (if no loading triggered)
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
