import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/shopping_item_tile.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class ShoppingCartScreen extends StatefulWidget {
  const ShoppingCartScreen({super.key});

  @override
  State<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends State<ShoppingCartScreen> {
  final promoCodeController = TextEditingController();

  @override
  void dispose() {
    promoCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () {
            context.pop();
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: ColorName.primaryColor,
          ),
        ),
        title: const TextWidget(
          text: 'Shopping Cart',
          color: ColorName.primaryColor,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: SvgPicture.asset(
              Assets.svgs.yeraseIcon,
              // ignore: deprecated_member_use
              color: ColorName.primaryColor,
              width: 34,
              height: 34,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const ShoppingItemTile(),
              _buildPromoCode(),
              _buildOrderSummary(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: ButtonWidget(
                    width: 55.sw,
                    child: const TextWidget(
                      text: 'Proceed to Checkout',
                      fontSize: 16,
                      weight: FontWeight.w600,
                    ),
                    onPressed: () {
                      context.pushNamed(RouteName.checkout);
                    }),
              )
            ],
          ),
        ),
      ),
    );
  }

  _buildPromoCode() {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 56.sw,
            child: TextFieldWidget(
              filledColor: const Color(0xFFF3F4F6),
              controller: promoCodeController,
              hintTextColor: const Color(0xFFADAEBC),
              hintText: 'Enter promo code',
              contentPadding: const EdgeInsets.only(left: 15),
              borderRadius: BorderRadius.circular(8),
              borderColor: Colors.transparent,
            ),
          ),
          ButtonWidget(
            width: 25.sw,
            height: 45,
            verticalPadding: 0,
            child: const TextWidget(
              text: 'Apply',
              fontSize: 16,
            ),
            onPressed: () {
              //
            },
          )
        ],
      ),
    );
  }

  _buildOrderSummary() {
    return Container(
      width: 100.sw,
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextWidget(
            text: 'Order Summary',
            fontSize: 16,
            weight: FontWeight.w600,
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextWidget(
                text: 'Subtotal',
                fontSize: 13,
                weight: FontWeight.w400,
              ),
              TextWidget(
                text: '1599 ETB',
                fontSize: 13,
                weight: FontWeight.w500,
              )
            ],
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextWidget(
                text: 'Shipping',
                fontSize: 13,
                weight: FontWeight.w400,
              ),
              TextWidget(
                text: '150',
                fontSize: 13,
                weight: FontWeight.w500,
              )
            ],
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextWidget(
                text: 'Tax',
                fontSize: 13,
                weight: FontWeight.w400,
              ),
              TextWidget(
                text: '200',
                fontSize: 13,
                weight: FontWeight.w500,
              )
            ],
          ),
          SizedBox(height: 15),
          Divider(
            color: ColorName.primaryColor,
          ),
          SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextWidget(
                text: 'Total',
                fontSize: 13,
                weight: FontWeight.w600,
              ),
              TextWidget(
                text: '7448 ETB',
                fontSize: 13,
                weight: FontWeight.w600,
              )
            ],
          ),
        ],
      ),
    );
  }
}
