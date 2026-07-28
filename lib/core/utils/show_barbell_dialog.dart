import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:wheel_picker/wheel_picker.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../../config/router.dart';
import '../../gen/assets.gen.dart';
import '../../presentation/widgets/button_widget.dart';

void showBarbellDialog(BuildContext context) {
  int amount = 1;
  int price = 5999;
  List<String> weights = [
    '2 x 2.5kg',
    '2 x 5kg',
    '2 x 7.5kg',
    '2 x 10kg',
    '2 x 12.5kg',
    '2 x 15kg',
  ];
  final parentContext = context;
  showDialog(
    context: context,
    builder: (_) {
      return StatefulBuilder(builder: (context, setState) {
        return Align(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 90.sw,
                height: 61.sh,
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [
                    BoxShadow(),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: TextWidget(
                            text: 'Weight Capacity',
                            fontSize: 20,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.of(context, rootNavigator: true).pop();
                          },
                          icon: const Icon(
                            Icons.close,
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          WheelPicker(
                            style: const WheelPickerStyle(
                              itemExtent: 40,
                              surroundingOpacity: 0.4,
                              diameterRatio: 3,
                            ),
                            itemCount: weights.length,
                            looping: false,
                            initialIndex: 3,
                            builder: (context, index) {
                              return TextWidget(
                                text: '${weights[index]} dumbbells',
                                fontSize: 20,
                              );
                            },
                          ),
                          Positioned(
                            top: 0,
                            bottom: 12,
                            child: Align(
                              child: Container(
                                width: 75.sw,
                                height: 35,
                                decoration: BoxDecoration(
                                  color: ColorName.primaryColor
                                      .withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 35.sw,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            border: Border.all(
                              color: Colors.black,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    if (amount > 1) {
                                      amount--;
                                    }
                                  });
                                },
                                icon: const Icon(Icons.remove),
                              ),
                              TextWidget(
                                text: '$amount',
                                fontSize: 16,
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    amount++;
                                  });
                                },
                                icon: const Icon(Icons.add),
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(right: 20),
                          child: TextWidget(
                            text:
                                'Total: ${(price * amount).toStringAsFixed(2)}',
                            fontSize: 16,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.center,
                      child: ButtonWidget(
                          width: 150,
                          height: 47,
                          child: const TextWidget(
                            text: 'Add to Cart',
                            fontSize: 16,
                          ),
                          onPressed: () {
                            Navigator.of(context, rootNavigator: true).pop();
                            parentContext.pushNamed(RouteName.cartScreen);
                          }),
                    ),
                  ],
                ),
              ),
              Container(
                width: 55.sw,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                margin: EdgeInsets.only(top: 10),
                alignment: Alignment.center,
                child: TextWidget(
                  text: 'Recommended Items',
                  fontSize: 16,
                  weight: FontWeight.w600,
                ),
              ),
              Container(
                width: 90.sw,
                height: 100,
                clipBehavior: Clip.antiAlias,
                margin: EdgeInsets.only(top: 10),
                padding: EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildRecommendedItem(
                        title: 'Sport Shoes',
                        image: Assets.images.shoe.path,
                      ),
                      _buildRecommendedItem(
                        title: 'Water Bottle',
                        image: Assets.images.waterBottle.path,
                      ),
                      _buildRecommendedItem(
                        title: 'Sweat Pants',
                        image: Assets.images.sportPants.path,
                      ),
                      _buildRecommendedItem(
                        title: 'Cap',
                        image: Assets.images.cap.path,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      });
    },
  );
}

Container _buildRecommendedItem(
    {required String title, required String image}) {
  return Container(
    width: 80,
    height: 90,
    margin: EdgeInsets.only(right: 5),
    decoration: BoxDecoration(
      color: Color(0xFFD9D9D9),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Column(
      children: [
        Image.asset(
          image,
          height: 70,
        ),
        TextWidget(
          text: title,
          fontSize: 10,
        )
      ],
    ),
  );
}
