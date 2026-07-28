import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/shop/items/item_bloc.dart';
import 'package:yerase/data/shop_item_category_model.dart';
import 'package:yerase/data/shop_item_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/modals/shop_filter_modal.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/shop_item_card.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../bloc/shop/categories/categories_event.dart';
import '../../bloc/shop/categories/category_state.dart';
import '../../bloc/shop/categories/category_bloc.dart';
import '../../bloc/shop/items/item_event.dart';
import '../../bloc/shop/items/item_state.dart';
import '../../config/router.dart';

class ShopFilterOptions {
  String? selectedCategoryName;
  String? selectedCategoryId;
  RangeValues? selectedPriceRange;

  ShopFilterOptions({
    this.selectedCategoryName,
    this.selectedCategoryId,
    this.selectedPriceRange,
  });

  bool get isAnyFilterActive =>
      selectedCategoryId != null || selectedPriceRange != null;

  ShopFilterOptions copyWith({
    String? selectedCategoryName,
    String? selectedCategoryId,
    bool clearCategory = false,
    RangeValues? selectedPriceRange,
    bool clearPriceRange = false,
  }) {
    return ShopFilterOptions(
      selectedCategoryName: clearCategory
          ? null
          : selectedCategoryName ?? this.selectedCategoryName,
      selectedCategoryId:
          clearCategory ? null : selectedCategoryId ?? this.selectedCategoryId,
      selectedPriceRange: clearPriceRange
          ? null
          : selectedPriceRange ?? this.selectedPriceRange,
    );
  }
}

class ShopItemListScreen extends StatefulWidget {
  const ShopItemListScreen({super.key});

  @override
  State<ShopItemListScreen> createState() => _ShopItemListScreenState();
}

class _ShopItemListScreenState extends State<ShopItemListScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  List<ShopItemCategoryModel> _availableShopFilterCategories = [];
  ShopFilterOptions _activeShopFilters = ShopFilterOptions();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onAppBarScroll);
    _fetchInitialData();
  }

  Future<void> _fetchInitialData() async {
    if (!mounted) return;
    context.read<ShopCategoryBloc>().add(LoadShopCategories());
    context.read<ShopItemBloc>().add(LoadShopItems(
          categoryId: _activeShopFilters.selectedCategoryId,
          minPrice: _activeShopFilters.selectedPriceRange?.start.round(),
          maxPrice: _activeShopFilters.selectedPriceRange?.end.round(),
          isInitialLoad: true,
        ));
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onAppBarScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onAppBarScroll() {
    if (!mounted) return;
    if (_scrollController.offset > 70 && !_showAppBarTitle) {
      setState(() => _showAppBarTitle = true);
    } else if (_scrollController.offset <= 70 && _showAppBarTitle) {
      setState(() => _showAppBarTitle = false);
    }
  }

  String? _getShopCategoryIdFromName(String? categoryName) {
    if (categoryName == null ||
        categoryName.isEmpty ||
        _availableShopFilterCategories.isEmpty) {
      return null;
    }
    try {
      final selectedCatModel = _availableShopFilterCategories
          .firstWhere((cat) => cat.name == categoryName);
      return selectedCatModel.id.isNotEmpty ? selectedCatModel.id : null;
    } catch (e) {
      log("Error finding category ID for name '$categoryName': $e",
          name: "ShopItemListScreen");
      return null;
    }
  }

  void _applyFiltersAndRefresh(ShopFilterOptions newFilters) {
    if (!mounted) return;
    setState(() {
      _activeShopFilters = newFilters;
    });
    context.read<ShopItemBloc>().add(LoadShopItems(
          categoryId: _activeShopFilters.selectedCategoryId,
          minPrice: _activeShopFilters.selectedPriceRange?.start.round(),
          maxPrice: _activeShopFilters.selectedPriceRange?.end.round(),
          isInitialLoad: true,
        ));
  }

  void _showShopFilterModal() {
    if (!mounted) return;
    final categoryState = context.read<ShopCategoryBloc>().state;
    bool areCategoriesReady = categoryState is ShopCategoryLoaded &&
        _availableShopFilterCategories.isNotEmpty;
    bool areCategoriesLoading = categoryState is ShopCategoryLoading;

    if (areCategoriesLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Filter options are loading... Please wait.')),
      );
      return;
    }
    if (!areCategoriesReady && !areCategoriesLoading) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Shop filter options not available. Please try again later.')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return ShopFilterModal(
          currentFilters: _activeShopFilters,
          availableShopCategories:
              _availableShopFilterCategories.map((cat) => cat.name).toList(),
          onApplyFilters: (updatedFilters) {
            final categoryId =
                _getShopCategoryIdFromName(updatedFilters.selectedCategoryName);
            final filtersToApply =
                updatedFilters.copyWith(selectedCategoryId: categoryId);
            _applyFiltersAndRefresh(filtersToApply);
          },
          maxPriceLimit: 50000.0,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color appBarActiveBackgroundColor =
        ColorName.darkColor.withValues(alpha: 0.85);
    final theme = Theme.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<ShopCategoryBloc, ShopCategoryState>(
          listener: (context, categoryState) {
            if (!mounted) return;
            if (categoryState is ShopCategoryLoaded) {
              setState(() {
                _availableShopFilterCategories = categoryState.categories;
              });
              log('Shop Filter Categories updated: ${_availableShopFilterCategories.length}',
                  name: "ShopItemListScreen");
            } else if (categoryState is ShopCategoryError) {
              log('Failed to load shop filter options: ${categoryState.message}',
                  name: "ShopItemListScreen", error: categoryState.message);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text(
                        'Failed to load shop filter options: ${categoryState.message}')),
              );
            }
          },
        ),
        BlocListener<ShopItemBloc, ShopItemState>(
          listener: (context, itemState) {
            if (!mounted) return;
            if (itemState is ShopItemError && itemState.items.isEmpty) {
              log("ShopItemListScreen: ShopItemBloc emitted ShopItemError with no items: ${itemState.message}",
                  name: "ShopItemListScreen", error: itemState.message);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(itemState.message,
                      style: const TextStyle(color: Colors.white)),
                  backgroundColor: theme.colorScheme.error));
            }
            if (itemState is ShopItemLoaded) {
              log("ShopItemListScreen: ShopItemBloc emitted ShopItemLoaded with ${itemState.items.length} items. HasMore: ${itemState.hasMore}",
                  name: "ShopItemListScreen");
            }
          },
        ),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            title: _showAppBarTitle
                ? TextWidget(
                    text: 'Our Shop',
                    color: Colors.white,
                    fontSize: 20,
                    weight: FontWeight.w600,
                  )
                : null,
            backgroundColor: _showAppBarTitle
                ? appBarActiveBackgroundColor
                : Colors.transparent,
            elevation: _showAppBarTitle ? 2.0 : 0.0,
            shadowColor: Colors.black.withValues(alpha: 0.3),
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: _showAppBarTitle ? 3.0 : 0.0,
            leading: IconButton(
                icon: Icon(Icons.arrow_back_outlined),
                onPressed: () => context.goNamed(RouteName.shellHome))),
        body: Stack(
          children: [
            const Positioned.fill(child: BackgroundImageWidget()),
            RefreshIndicator(
              onRefresh: () async {
                if (mounted) {
                  context.read<ShopCategoryBloc>().add(LoadShopCategories());
                  context.read<ShopItemBloc>().add(LoadShopItems(
                        categoryId: _activeShopFilters.selectedCategoryId,
                        minPrice: _activeShopFilters.selectedPriceRange?.start
                            .round(),
                        maxPrice:
                            _activeShopFilters.selectedPriceRange?.end.round(),
                        isInitialLoad: true,
                      ));
                }
              },
              color: ColorName.primaryColor,
              backgroundColor: ColorName.darkColor,
              child: BlocBuilder<ShopItemBloc, ShopItemState>(
                builder: (context, itemState) {
                  final List<ShopItem> itemsToDisplay = itemState.items;
                  final isLoadingInitial = itemState is ShopItemInitial ||
                      (itemState is ShopItemLoading &&
                          !itemState.isFetchingMore &&
                          itemsToDisplay.isEmpty);
                  final isFetchingMore =
                      itemState is ShopItemLoading && itemState.isFetchingMore;

                  return CustomScrollView(
                    controller: _scrollController,
                    slivers: <Widget>[
                      SliverToBoxAdapter(
                        child: SafeArea(
                          bottom: false,
                          child: AnimatedOpacity(
                            opacity: _showAppBarTitle ? 0.0 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: Padding(
                              padding: EdgeInsets.only(
                                left: 16.0,
                                right: 16.0,
                                top: kToolbarHeight +
                                    MediaQuery.of(context).padding.top +
                                    10,
                                bottom: 8.0,
                              ),
                              child: _showAppBarTitle
                                  ? const SizedBox.shrink()
                                  : TextWidget(
                                      text: 'Discover Our Products',
                                      fontSize: 30,
                                      weight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16.0, vertical: 8.0),
                          child: ElevatedButton.icon(
                            icon: Icon(Icons.filter_list,
                                color: ColorName.darkColor),
                            label: TextWidget(
                                text: 'Apply Filters',
                                color: ColorName.darkColor,
                                weight: FontWeight.w600),
                            onPressed: _showShopFilterModal,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorName.primaryColor,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              textStyle: const TextStyle(fontSize: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isLoadingInitial)
                        const SliverFillRemaining(
                          child: Center(
                              child: CircularProgressIndicator(
                                  color: ColorName.primaryColor)),
                        )
                      else if (itemState is ShopItemError &&
                          itemsToDisplay.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: itemState.message,
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else if (itemsToDisplay.isEmpty &&
                          itemState is ShopItemLoaded)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: TextWidget(
                                text: _activeShopFilters.isAnyFilterActive
                                    ? 'No products match your current filters.\nTry adjusting or clearing them!'
                                    : 'No products available at the moment.\nPull down to refresh.',
                                fontSize: 16,
                                color: Colors.white70,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.all(12.0),
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.58,
                              crossAxisSpacing: 12.0,
                              mainAxisSpacing: 12.0,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (BuildContext context, int index) {
                                final item = itemsToDisplay[index];
                                return ShopItemCard(
                                  key: ValueKey(item.id),
                                  itemId: item.id,
                                  thumbnailFilename: item.thumbnail,
                                  name: item.name,
                                  category: item.category,
                                  overview: item.overview,
                                  price: item.price,
                                  totalQuantity: item.quantity,
                                  totalPurchasedCount: item.totalPurchasedCount,
                                  onTap: () => context.goNamed(
                                    RouteName.itemsDetail,
                                    pathParameters: {'itemId': item.id},
                                  ),
                                );
                              },
                              childCount: itemsToDisplay.length,
                            ),
                          ),
                        ),
                      if (itemsToDisplay.isNotEmpty || isFetchingMore)
                        SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 24.0, horizontal: 16.0),
                              child: _buildShopShowMoreSection(
                                  itemState, isFetchingMore),
                            ),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 30)),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopShowMoreSection(
      ShopItemState itemState, bool isCurrentlyFetchingMore) {
    if (isCurrentlyFetchingMore) {
      return const SizedBox(
        height: 36,
        child: Center(
            child: CircularProgressIndicator(
                strokeWidth: 2, color: ColorName.primaryColor)),
      );
    } else if (itemState is ShopItemLoaded && itemState.hasMore) {
      return TextButton.icon(
        onPressed: () {
          log("ShopItemListScreen: 'Show More' TextButton tapped.",
              name: "ShopItemListScreen");
          context.read<ShopItemBloc>().add(const LoadMoreShopItems());
        },
        icon: Icon(Icons.arrow_circle_down_outlined,
            color: ColorName.primaryColor.withValues(alpha: 0.8), size: 20),
        label: TextWidget(
          text: "Show More",
          color: ColorName.primaryColor.withValues(alpha: 0.9),
          fontSize: 14,
          weight: FontWeight.w500,
        ),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          splashFactory: NoSplash.splashFactory,
          overlayColor: Colors.transparent,
        ),
      );
    } else if (itemState is ShopItemLoaded &&
        !itemState.hasMore &&
        itemState.items.isNotEmpty) {
      return TextWidget(
          text: "You've reached the end!",
          color: Colors.white70.withValues(alpha: 0.8),
          fontSize: 12);
    }
    return const SizedBox.shrink();
  }
}
