import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/core/utils/show_shop_dialog.dart';
import 'package:yerase/gen/colors.gen.dart';

import '../../core/utils/show_barbell_dialog.dart';
import '../../gen/assets.gen.dart';
import '../widgets/text_widget.dart';

class ShopTab extends StatelessWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          top: 0,
          child: Stack(
            children: [
              Assets.images.shopBackground.image(
                width: 100.sw,
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 0,
                bottom: 60,
                left: 0,
                right: 50,
                child: Align(
                  child: Assets.images.yearseLogo.image(
                    width: 100,
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Align(
                  child: Container(
                    height: 65.sh,
                    width: 100.sw,
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TextWidget(
                          text: 'Yerase Shop',
                          fontSize: 24,
                          weight: FontWeight.w600,
                        ),
                        Container(
                          width: 90.sw,
                          height: 1,
                          color: Color(0xFF00FF05),
                        ),
                        Expanded(
                          child: Stack(
                            children: [
                              Assets.images.background.image(
                                fit: BoxFit.cover,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const SizedBox(height: 15),
                                  TextWidget(
                                    text: 'Best Seller',
                                    fontSize: 16,
                                    weight: FontWeight.w700,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildShopCard(
                                    context,
                                    'Smart Watch',
                                    495,
                                    Assets.images.watchGreen.path,
                                    onTap: () {
                                      showShopDialog(context, false);
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  TextWidget(
                                    text: 'GYM Equipment ',
                                    fontSize: 16,
                                    weight: FontWeight.w700,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildShopCard(
                                    context,
                                    'Barbells',
                                    5999,
                                    Assets.images.barbell.path,
                                    onTap: () {
                                      showBarbellDialog(context);
                                    },
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  _buildShopCard(BuildContext context, String title, int price, String image,
      {required Function() onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 118,
        height: 160,
        child: Card(
          elevation: 7,
          color: Colors.white,
          child: Column(
            children: [
              SizedBox(height: 10),
              Image.asset(
                image,
                height: 80,
                fit: BoxFit.cover,
              ),
              Spacer(),
              TextWidget(
                text: title,
                fontSize: 14,
              ),
              TextWidget(
                text: 'Price: ${price}ETB',
                fontSize: 11,
                weight: FontWeight.w400,
              ),
              SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}
