import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:yerase/bloc/shop/cart/cart_bloc.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/cart_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/confirmation_dialog_bottom_sheet.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;

import '../../config/router.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _formatNumberWithCommas(double number) {
    final numberFormat = NumberFormat("#,##0.00", "en_US");
    return numberFormat.format(number);
  }

  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(LoadCartItems());
  }

  void _removeItem(String itemId) {
    context.read<CartBloc>().add(RemoveItemFromCart(itemId));
  }

  void _showCheckoutConfirmation(double totalPrice) {
    showReusableConfirmationBottomSheet(
      context: context,
      iconData: Icons.payment_rounded,
      title: "Confirm Your Order",
      description:
          "You are about to place an order for a total of Br. ${totalPrice.toStringAsFixed(2)}. Do you want to proceed with the payment?",
      actions: [
        BottomSheetAction(text: "Cancel", onPressed: () {}),
        BottomSheetAction(
          text: "Confirm & Pay",
          isPrimary: true,
          onPressed: () {
            app_snackbar.showSnackBar(
                context, "Payment successful! Your order has been placed.");
            context.pop();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const TextWidget(
          text: 'My Cart',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
        elevation: 2.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_outlined, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: BackgroundImageWidget()),
          BlocConsumer<CartBloc, CartState>(
            listener: (context, state) {
              if (state is CartActionSuccess) {
                app_snackbar.showSnackBar(context, state.message);
              } else if (state is CartActionFailure) {
                app_snackbar.showSnackBar(context, state.message,
                    isError: true);
              }
            },
            builder: (context, state) {
              if (state is CartLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }

              if (state is CartError) {
                return Center(
                    child: TextWidget(
                        text: state.message, color: Colors.red.shade300));
              }

              if (state is CartLoaded) {
                final cart = state.cart;
                if (cart.items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shopping_cart_outlined,
                            size: 80,
                            color:
                                ColorName.primaryColor.withValues(alpha: 0.4)),
                        const SizedBox(height: 20),
                        const TextWidget(
                            text: "Your Cart is Empty",
                            fontSize: 22,
                            weight: FontWeight.bold,
                            color: Colors.white),
                        const SizedBox(height: 10),
                        TextWidget(
                          text:
                              "Looks like you haven't added anything to your cart yet. Or you have pending payment confirmation",
                          color: Colors.white.withValues(alpha: 0.6),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          top: MediaQuery.of(context).padding.top + 8,
                          bottom: 180,
                        ),
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          return _buildCartItemCard(context, cart.items[index]);
                        },
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
          if (context.watch<CartBloc>().state is CartLoaded &&
              (context.watch<CartBloc>().state as CartLoaded)
                  .cart
                  .items
                  .isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildCheckoutFooter(
                  context, (context.read<CartBloc>().state as CartLoaded).cart),
            ),
        ],
      ),
    );
  }

  Widget _buildCartItemCard(BuildContext context, CartItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 80,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: CachedNetworkImage(
                imageUrl: '$getItemImage${item.thumbnail}',
                fit: BoxFit.cover,
                errorWidget: (c, u, e) => const Icon(Icons.error),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextWidget(
                      text: item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      weight: FontWeight.w600,
                      color: Colors.white),
                  const SizedBox(height: 6),
                  TextWidget(
                      text: "Qty: ${item.quantity}",
                      color: Colors.white.withValues(alpha: 0.7)),
                  const SizedBox(height: 8),
                  TextWidget(
                      text: "Br. ${item.price}",
                      color: ColorName.primaryColor,
                      weight: FontWeight.bold,
                      fontSize: 16),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _removeItem(item.id),
              icon: Icon(Icons.close_rounded,
                  color: Colors.white.withValues(alpha: 0.6)),
              tooltip: "Remove from Cart",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutFooter(BuildContext context, Cart cart) {
    final totalItems =
        cart.items.fold<int>(0, (sum, item) => sum + item.quantity);
    final totalPrice = cart.totalPrice;

    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: BoxDecoration(
        color: ColorName.darkColor.withValues(alpha: 0.95),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 5)
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextWidget(
                  text: 'Total ($totalItems items)',
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 16),
              TextWidget(
                  text: 'Br. ${_formatNumberWithCommas(totalPrice)}',
                  color: Colors.white,
                  fontSize: 22,
                  weight: FontWeight.bold),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                context.pushNamed(
                  RouteName.ecommercePaymentConfirmation,
                  extra: {
                    'totalPrice': totalPrice,
                    'totalItems': totalItems,
                  },
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorName.primaryColor,
                foregroundColor: ColorName.darkColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const TextWidget(
                  text: 'Proceed to Checkout', weight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
