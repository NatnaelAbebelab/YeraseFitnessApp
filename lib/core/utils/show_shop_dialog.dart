import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/outlined_button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

void showShopDialog(BuildContext context, bool showSize) {
  String selectedColor = 'green';
  int amount = 1;
  String size = 'medium';
  double price = 120.0;
  final parentContext = context;
  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(builder: (context, setState) {
      return Align(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 90.sw,
              height: showSize ? 73.sh : 61.sh,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(50),
                  boxShadow: const [BoxShadow()]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                      icon: const Icon(
                        Icons.close,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(seconds: 1),
                    child: switch (selectedColor) {
                      'green' => Assets.images.watchGreen.image(
                          height: 25.sh,
                          width: 100.sw,
                          fit: BoxFit.cover,
                        ),
                      'blue' => Assets.images.watchBlue.image(
                          height: 25.sh,
                          width: 100.sw,
                          fit: BoxFit.cover,
                        ),
                      'grey' => Assets.images.watchGrey.image(
                          height: 25.sh,
                          width: 100.sw,
                          fit: BoxFit.cover,
                        ),
                      'orange' => Assets.images.watchOrange.image(
                          height: 25.sh,
                          width: 100.sw,
                          fit: BoxFit.cover,
                        ),
                      (_) => const SizedBox.shrink(),
                    },
                  ),
                  const SizedBox(height: 10),
                  const TextWidget(
                    text: 'Select Color',
                    fontSize: 14,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = 'green';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: selectedColor == 'green'
                                    ? ColorName.primaryColor
                                    : Colors.transparent,
                              )),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = 'blue';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: selectedColor == 'blue'
                                    ? ColorName.primaryColor
                                    : Colors.transparent,
                              )),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = 'grey';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: selectedColor == 'grey'
                                    ? ColorName.primaryColor
                                    : Colors.transparent,
                              )),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedColor = 'orange';
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 30,
                          height: 30,
                          margin: const EdgeInsets.only(right: 15),
                          decoration: BoxDecoration(
                              color: const Color(0xFFD97725),
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: selectedColor == 'orange'
                                    ? ColorName.primaryColor
                                    : Colors.transparent,
                              )),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Visibility(
                    visible: showSize,
                    child: const TextWidget(
                      text: 'Size',
                      fontSize: 14,
                    ),
                  ),
                  Visibility(
                      visible: showSize, child: const SizedBox(height: 10)),
                  Visibility(
                    visible: showSize,
                    child: Row(
                      children: [
                        OutlinedButtonWidget(
                          color: size == 'small'
                              ? ColorName.primaryColor
                              : Colors.black,
                          child: TextWidget(
                            text: 'Small',
                            fontSize: 14,
                            color: size == 'small'
                                ? ColorName.primaryColor
                                : Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              size = 'small';
                            });
                          },
                        ),
                        const SizedBox(width: 10),
                        OutlinedButtonWidget(
                          color: size == 'medium'
                              ? ColorName.primaryColor
                              : Colors.black,
                          child: TextWidget(
                            text: 'Medium',
                            fontSize: 14,
                            color: size == 'medium'
                                ? ColorName.primaryColor
                                : Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              size = 'medium';
                            });
                          },
                        ),
                        const SizedBox(width: 10),
                        OutlinedButtonWidget(
                          color: size == 'large'
                              ? ColorName.primaryColor
                              : Colors.black,
                          child: TextWidget(
                            text: 'Large',
                            fontSize: 14,
                            color: size == 'large'
                                ? ColorName.primaryColor
                                : Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              size = 'large';
                            });
                          },
                        )
                      ],
                    ),
                  ),
                  Visibility(
                      visible: showSize, child: const SizedBox(height: 20)),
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
                          text: 'Total: ${(price * amount).toStringAsFixed(2)}',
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
    }),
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
