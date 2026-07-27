import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:shimmer/shimmer.dart';
import '../../bloc/shop/items/item_bloc.dart';
import '../../bloc/shop/items/item_event.dart';
import '../../bloc/shop/items/item_state.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import '../../core/constants/url_constants.dart';

class ShopItemCard extends StatefulWidget {
  final String itemId;
  final String? thumbnailFilename;
  final String name;
  final String? category;
  final String? overview;
  final String? price;
  final String? totalQuantity;
  final String? totalPurchasedCount;
  final VoidCallback onTap;

  const ShopItemCard({
    super.key,
    required this.itemId,
    this.thumbnailFilename,
    required this.name,
    this.category,
    this.overview,
    this.price,
    this.totalQuantity,
    this.totalPurchasedCount,
    required this.onTap,
  });

  @override
  State<ShopItemCard> createState() => _ShopItemCardState();
}

class _ShopItemCardState extends State<ShopItemCard>
    with SingleTickerProviderStateMixin {
  bool _showAdditionalIcons = false;

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleAdditionalIconsVisibility() {
    setState(() {
      _showAdditionalIcons = !_showAdditionalIcons;
      if (_showAdditionalIcons) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _handleAddToCart() {
    final bool isOutOfStock = widget.totalQuantity == null ||
        widget.totalQuantity!.isEmpty ||
        widget.totalQuantity == "0";
    if (isOutOfStock) {
      app_snackbar.showSnackBar(context, 'This item is currently out of stock.',
          isError: true);
      return;
    }
    context.read<ShopItemBloc>().add(
          AddItemToCartEvent(
            itemId: widget.itemId,
            quantity: 1,
          ),
        );
  }

  void _handleAddToWishlist() {
    context.read<ShopItemBloc>().add(
          AddItemToWishlistEvent(itemId: widget.itemId),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    final String fullImageUrl = (widget.thumbnailFilename != null &&
            widget.thumbnailFilename!.isNotEmpty)
        ? (widget.thumbnailFilename!.startsWith('http')
            ? widget.thumbnailFilename!
            : '$getItemImage${widget.thumbnailFilename}')
        : '';
    final bool isOutOfStock = widget.totalQuantity == null ||
        widget.totalQuantity!.isEmpty ||
        widget.totalQuantity == "0";

    Widget buildInfoText(String? data, {TextStyle? style}) {
      if (data != null && data.isNotEmpty) {
        return TextWidget(
          text: capitalizeWords(data),
          fontSize: style?.fontSize ?? 12,
          weight: style?.fontWeight ?? FontWeight.w400,
          color: style?.color ?? (isDark ? Colors.grey[400] : Colors.grey[700]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      }
      return const SizedBox.shrink();
    }

    const double baseIconActualSize = 18.0;
    const double moreVertIconActualSize = 20.0;
    const double circleButtonPadding = 5.0;

    Widget buildCircularIconButton(IconData iconData, double iconGlyphSize,
        {VoidCallback? onPressed}) {
      return GestureDetector(
        onTap: onPressed,
        child: Container(
          padding: const EdgeInsets.all(circleButtonPadding),
          decoration: BoxDecoration(
            color: ColorName.primaryColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Icon(
            iconData,
            color: ColorName.darkColor,
            size: iconGlyphSize,
          ),
        ),
      );
    }

    return BlocListener<ShopItemBloc, ShopItemState>(
      listener: (context, state) {
        if (state is AddToCartSuccessState && state.itemId == widget.itemId) {
          app_snackbar.showSnackBar(
              context, "The item is added to your cart successfully");
        } else if (state is AddToCartFailureState &&
            state.itemId == widget.itemId) {
          app_snackbar.showSnackBar(context, state.error, isError: true);
        }

        if (state is AddToWishlistSuccessState &&
            state.itemId == widget.itemId) {
          app_snackbar.showSnackBar(context, state.message);
        } else if (state is AddToWishlistFailureState &&
            state.itemId == widget.itemId) {
          app_snackbar.showSnackBar(context, state.error, isError: true);
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: Card(
          elevation: 3.0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          clipBehavior: Clip.antiAlias,
          color: theme.cardColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1 / 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: isDark ? Colors.grey[800] : Colors.grey[200],
                      child: fullImageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: fullImageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Shimmer.fromColors(
                                baseColor: isDark
                                    ? Colors.grey[850]!
                                    : Colors.grey[300]!,
                                highlightColor: isDark
                                    ? Colors.grey[700]!
                                    : Colors.grey[100]!,
                                child: Container(
                                    color: isDark
                                        ? Colors.grey[800]!
                                        : Colors.white),
                              ),
                              errorWidget: (context, url, error) => Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: isDark
                                      ? Colors.grey[600]
                                      : Colors.grey[400],
                                  size: 40,
                                ),
                              ),
                            )
                          : Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                color: isDark
                                    ? Colors.grey[600]
                                    : Colors.grey[400],
                                size: 40,
                              ),
                            ),
                    ),
                    if (isOutOfStock)
                      Positioned.fill(
                        child: Container(
                          alignment: Alignment.center,
                          color: Colors.black.withValues(alpha: 0.5),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10.0, vertical: 5.0),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(6.0),
                            ),
                            child: const TextWidget(
                              text: 'OUT OF STOCK',
                              fontSize: 10,
                              weight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          buildCircularIconButton(
                            Icons.more_vert,
                            moreVertIconActualSize,
                            onPressed: _toggleAdditionalIconsVisibility,
                          ),
                          if (_animationController.status !=
                                  AnimationStatus.dismissed ||
                              _showAdditionalIcons)
                            FadeTransition(
                              opacity: _fadeAnimation,
                              child: SlideTransition(
                                position: _slideAnimation,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const SizedBox(height: 6.0),
                                    buildCircularIconButton(
                                      Icons.favorite_border,
                                      baseIconActualSize,
                                      onPressed: _handleAddToWishlist,
                                    ),
                                    const SizedBox(height: 6.0),
                                    buildCircularIconButton(
                                      Icons.add_shopping_cart_rounded,
                                      baseIconActualSize,
                                      onPressed: isOutOfStock
                                          ? null
                                          : _handleAddToCart,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (widget.category != null &&
                          widget.category!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6.0),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8.0, vertical: 3.0),
                            decoration: BoxDecoration(
                              color: ColorName.primaryColor
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6.0),
                            ),
                            child: TextWidget(
                              text: capitalizeWords(widget.category!),
                              fontSize: 10,
                              weight: FontWeight.w500,
                              color: ColorName.primaryColor,
                            ),
                          ),
                        ),
                      TextWidget(
                        text: capitalizeWords(widget.name),
                        fontSize: 15.0,
                        weight: FontWeight.bold,
                        color: Colors.black87,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5.0),
                      if (widget.overview != null &&
                          widget.overview!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: buildInfoText(
                            widget.overview,
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  isDark ? Colors.grey[400] : Colors.grey[700],
                            ),
                          ),
                        ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (widget.price != null && widget.price!.isNotEmpty)
                            TextWidget(
                              text: 'Br.${widget.price}',
                              fontSize: 16.0,
                              weight: FontWeight.bold,
                              color: ColorName.darkColor,
                            )
                          else
                            TextWidget(
                              text: 'N/A',
                              fontSize: 16.0,
                              weight: FontWeight.bold,
                              color: Colors.grey[600],
                            ),
                          if (widget.totalPurchasedCount != null &&
                              widget.totalPurchasedCount!.isNotEmpty)
                            TextWidget(
                              text: 'Sold: ${widget.totalPurchasedCount}',
                              fontSize: 11,
                              color: Colors.grey[600],
                            )
                          else
                            const SizedBox(),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
