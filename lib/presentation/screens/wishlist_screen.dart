import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/shop/wishlist/wishlist_bloc.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/wishlist_item_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    context.read<WishlistBloc>().add(LoadWishlistItems());
  }

  void _removeItem(String itemId) {
    context.read<WishlistBloc>().add(RemoveItemFromWishlist(itemId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const TextWidget(
          text: 'My Wishlist',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
        elevation: 2.0,
        shadowColor: Colors.black.withValues(alpha: 0.3),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 3.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_outlined, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: BackgroundImageWidget()),
          BlocConsumer<WishlistBloc, WishlistState>(
            listener: (context, state) {
              if (state is WishlistActionSuccess) {
                app_snackbar.showSnackBar(context, state.message);
              } else if (state is WishlistActionFailure) {
                app_snackbar.showSnackBar(context, state.error, isError: true);
              }
            },
            builder: (context, state) {
              if (state is WishlistLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }

              if (state is WishlistError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextWidget(
                            text: state.message,
                            color: Colors.red.shade300,
                            textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                            icon: const Icon(Icons.refresh),
                            label: const Text("Try Again"),
                            onPressed: () => context
                                .read<WishlistBloc>()
                                .add(LoadWishlistItems()),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: ColorName.primaryColor,
                                foregroundColor: Colors.black)),
                      ],
                    ),
                  ),
                );
              }

              if (state is WishlistLoaded) {
                if (state.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border_rounded,
                            size: 80,
                            color:
                                ColorName.primaryColor.withValues(alpha: 0.4)),
                        const SizedBox(height: 20),
                        const TextWidget(
                            text: "Your Wishlist is Empty",
                            fontSize: 22,
                            weight: FontWeight.bold,
                            color: Colors.white),
                        const SizedBox(height: 10),
                        TextWidget(
                          text: "Tap the heart on any product to save it here.",
                          color: Colors.white.withValues(alpha: 0.6),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 8,
                    bottom: 40,
                  ),
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final item = state.items[index];
                    return _buildWishlistItemCard(context, item);
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistItemCard(BuildContext context, WishlistItem item) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: () => context.goNamed(
        RouteName.itemsDetail,
        pathParameters: {'itemId': item.id},
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15), width: 1),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 90,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade800,
                      ),
                      child: CachedNetworkImage(
                        imageUrl: '$getItemImage${item.thumbnail}',
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: ColorName.primaryColor)),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error_outline, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 28.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TextWidget(
                                  text: item.name,
                                  color: Colors.white,
                                  style: textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                TextWidget(
                                  text: 'Br. ${item.price}',
                                  color: Colors.white.withValues(alpha: 0.9),
                                  style: textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: ElevatedButton.icon(
                              onPressed: () => context.goNamed(
                                RouteName.itemsDetail,
                                pathParameters: {'itemId': item.id},
                              ),
                              icon: const Icon(Icons.visibility_outlined,
                                  size: 18),
                              label: const TextWidget(text: 'View Item'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ColorName.primaryColor
                                    .withValues(alpha: 0.85),
                                foregroundColor: ColorName.darkColor,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                textStyle: textTheme.labelLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => _removeItem(item.id),
                icon: const Icon(Icons.favorite_rounded,
                    color: ColorName.primaryColor),
                tooltip: "Remove from Wishlist",
                padding: const EdgeInsets.all(6),
                style: IconButton.styleFrom(
                    backgroundColor:
                        ColorName.darkColor.withValues(alpha: 0.5)),
                constraints: const BoxConstraints(),
                splashRadius: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
