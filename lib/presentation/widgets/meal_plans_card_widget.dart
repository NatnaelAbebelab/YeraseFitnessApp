import 'dart:core';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:yerase/bloc/meal-plans/meal_plans_bloc.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_event.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_state.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/data/meal_plan_model.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';

class MealPlansWidget extends StatefulWidget {
  const MealPlansWidget({super.key});

  @override
  State<MealPlansWidget> createState() => _MealPlansWidgetState();
}

class _MealPlansWidgetState extends State<MealPlansWidget> {
  @override
  void initState() {
    super.initState();
    context.read<MealPlanBloc>().add(LoadMealPlans());
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MealPlanBloc, MealPlanState>(
      builder: (context, state) {
        if (state is MealPlanLoading) {
          return const SizedBox(
            height: 280,
            child: Center(
                child:
                    CircularProgressIndicator(color: ColorName.primaryColor)),
          );
        } else if (state is MealPlansLoaded) {
          final mealPlans = state.mealPlans;
          if (mealPlans.isEmpty) {
            return const SizedBox.shrink();
          }
          return Container(
            margin: const EdgeInsets.only(top: 24.0, bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextWidget(
                    text: 'Featured Meal Plans',
                    weight: FontWeight.bold,
                    fontSize: 20,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 270,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    scrollDirection: Axis.horizontal,
                    itemCount: mealPlans.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      final mealPlan = mealPlans[index];
                      return _buildImprovedMealPlanCard(
                        context: context,
                        mealPlan: mealPlan,
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        } else if (state is MealPlanError) {
          return Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            child: Center(
              child: TextWidget(
                text: 'Could not load meal plans: ${state.message}',
                color: Colors.redAccent,
                textAlign: TextAlign.center,
              ),
            ),
          );
        } else {
          return const SizedBox(
            height: 280,
            child: Center(
                child: TextWidget(
                    text: 'Loading meal plans...', color: Colors.white70)),
          );
        }
      },
    );
  }

  Widget _buildImprovedMealPlanCard({
    required BuildContext context,
    required MealPlan mealPlan,
  }) {
    final String course = mealPlan.courseName.isNotEmpty == true
        ? mealPlan.courseName
        : "General";

    return SizedBox(
      width: 200,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 6,
        clipBehavior: Clip.antiAliasWithSaveLayer,
        margin: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 130,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: getMealPlanThumbnailUrl + mealPlan.thumbnail,
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 300),
                    placeholder: (context, url) => Container(
                      color: Colors.grey[300],
                      child: const Center(
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: ColorName.primaryColor),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[200],
                      child: Center(
                          child: Icon(Icons.broken_image_outlined,
                              color: Colors.grey[600], size: 40)),
                    ),
                  ),
                ),
                Positioned(
                  top: 8.0,
                  right: 8.0,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: ColorName.primaryColor.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          )
                        ]),
                    child: TextWidget(
                      text: capitalizeWords(course),
                      fontSize: 10,
                      weight: FontWeight.w600,
                      color: ColorName.darkColor,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.white,
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextWidget(
                          text: capitalizeWords(mealPlan.name),
                          fontSize: 16,
                          weight: FontWeight.bold,
                          color: Colors.black,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        TextWidget(
                          text: mealPlan.overview.capitalizeFirstLetter(),
                          fontSize: 12,
                          color: Colors.black.withValues(alpha: 0.7),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.restaurant_menu_outlined,
                                size: 16, color: ColorName.primaryColor),
                            const SizedBox(width: 5),
                            TextWidget(
                              text: '${mealPlan.recipeCount} recipes',
                              fontSize: 12,
                              weight: FontWeight.w500,
                              color: Colors.black.withValues(alpha: 0.8),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
