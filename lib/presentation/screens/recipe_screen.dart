import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';

import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/text_widget.dart';

class RecipeScreen extends StatefulWidget {
  const RecipeScreen({super.key});

  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            child: Stack(
              children: [
                Assets.images.recipeBackground.image(),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  right: 50,
                  child: Align(
                    child: Assets.images.yearseLogo.image(
                      width: 170,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 30,
            left: 10,
            child: IconButton(
              onPressed: () {
                context.pop();
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: ColorName.primaryColor,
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
                  color: Colors.black,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextWidget(
                      text: 'Fitness Recipe',
                      fontSize: 24,
                      weight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Assets.images.background.image(
                            fit: BoxFit.cover,
                          ),
                          SizedBox(
                            width: 100.sw,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Divider(color: ColorName.primaryColor),
                                  const SizedBox(height: 10),
                                  _buildRecipeTile(
                                    description:
                                        'Standard and Vegetarian Diet From Day 1 to Day 30',
                                    imagePath: Assets.images.diet1.path,
                                    title: '30 Days Meal Plan',
                                  ),
                                  _buildRecipeTile(
                                    description:
                                        'low-carb diets, weight loss plans, and other diets that address specific health concerns',
                                    imagePath: Assets.images.diet2.path,
                                    title: 'Diet Plans',
                                  ),
                                  _buildRecipeTile(
                                    description:
                                        'based on health goals, weight loss,reducing the risk of disease, or improving brain health.',
                                    imagePath: Assets.images.diet3.path,
                                    title: 'Special Diet Plans',
                                  ),
                                  _buildRecipeTile(
                                    description:
                                        'You\'ll find thousands of foods and their calorie values in the calorie charts on calories',
                                    imagePath: Assets.images.diet4.path,
                                    title: 'Food Calories ',
                                  ),
                                ],
                              ),
                            ),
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
    );
  }

  Padding _buildRecipeTile({
    required String title,
    required String description,
    required String imagePath,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: GestureDetector(
        onTap: () {
          context.pushNamed(RouteName.mealplans);
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 100.sw,
              height: 110,
              padding: const EdgeInsets.only(left: 130),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(60),
                  topLeft: Radius.circular(60),
                ),
                border: Border.all(
                  color: ColorName.primaryColor.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    height: 90,
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextWidget(
                          text: title,
                          color: ColorName.primaryColor,
                          fontSize: 20,
                          weight: FontWeight.w600,
                        ),
                        SizedBox(
                          width: 50.sw,
                          child: TextWidget(
                            text: description,
                            fontSize: 11,
                            color: Colors.white,
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
            Positioned(
              left: -5,
              top: 4,
              child: Container(
                width: 120,
                height: 120,
                padding: const EdgeInsets.all(3),
                child: Image.asset(
                  imagePath,
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
