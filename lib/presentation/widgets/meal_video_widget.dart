import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class MealVideoWidget extends StatelessWidget {
  const MealVideoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 15),
      clipBehavior: Clip.antiAlias,
      shape: ContinuousRectangleBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      child: Container(
        width: 100.sw,
        padding: const EdgeInsets.all(15),
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextWidget(
              text: 'SIMPLE and EASY Meal Prep',
              fontSize: 16,
              weight: FontWeight.w600,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Assets.images.mealVideo.image(
                  width: 240,
                  height: 140,
                ),
                const TextWidget(
                  text: '▸Breakfast\n▸Lunch\n▸Snack\n▸Dinner',
                  fontSize: 12,
                  weight: FontWeight.w400,
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
