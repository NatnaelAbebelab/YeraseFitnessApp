import 'dart:core';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_bloc.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/gen/colors.gen.dart';
import '../../bloc/meal-plans/meal_plans_state.dart';
import '../../config/router.dart';

class RecipesWidget extends StatelessWidget {
  const RecipesWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      width: 100.sw,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const TextWidget(
                text: 'Meal Plans',
                weight: FontWeight.w700,
                fontSize: 18,
                color: Colors.white,
              ),
              InkWell(
                onTap: () {
                  context.pushNamed(RouteName.mealplans);
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextWidget(
                        text: 'See more',
                        fontSize: 12,
                        color: ColorName.primaryColor),
                    SizedBox(width: 5),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: ColorName.primaryColor,
                      size: 12,
                    )
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          BlocConsumer<MealPlanBloc, MealPlanState>(
            listener: (context, state) {
              if (state is MealPlanError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(state.message)),
                );
              }
            },
            builder: (context, state) {
              if (state is MealPlanLoading) {
                return const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                );
              } else if (state is MealPlansLoaded) {
                final mealPlans = state.mealPlans;
                if (mealPlans.isEmpty) {
                  return const SizedBox(
                    height: 200,
                    child: Center(child: Text('No meal plans found')),
                  );
                }
                return SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: mealPlans.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 30),
                    itemBuilder: (context, index) {
                      final mealPlan = mealPlans[index];
                      return _buildMealPlanCard(
                        context: context,
                        imageUrl: getMealPlanThumbnailUrl + mealPlan.thumbnail,
                        text: mealPlan.name,
                        recipeCount: mealPlan.recipeCount,
                        overview: mealPlan.overview,
                        course: mealPlan.courseName,
                        onTap: () {
                          context.pushNamed(
                            RouteName.mealPlanDetail,
                            pathParameters: {
                              'mealPlanId': mealPlan.id.toString(),
                            },
                          );
                        },
                      );
                    },
                  ),
                );
              } else if (state is MealPlanError) {
                return SizedBox(
                  height: 200,
                  child: Center(child: Text('Error: ${state.message}')),
                );
              } else {
                return const SizedBox(
                  height: 200,
                  child: Center(child: Text('Please wait...')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMealPlanCard({
    required BuildContext context,
    required String imageUrl,
    required String text,
    required int recipeCount,
    required String overview,
    required String course,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 170,
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 5,
          clipBehavior: Clip.antiAlias,
          child: Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 120,
                      width: double.infinity,
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        fadeInDuration: const Duration(milliseconds: 300),
                        placeholder: (context, url) => const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey,
                          child: const Icon(Icons.image_not_supported),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: ColorName.primaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          capitalizeWords(course),
                          style: const TextStyle(
                            color: ColorName.darkColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          capitalizeWords(text),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          overview.capitalizeFirstLetter(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const Icon(Icons.restaurant_menu,
                                size: 15, color: Colors.black54),
                            const SizedBox(width: 4),
                            Text(
                              '$recipeCount recipes',
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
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
        ),
      ),
    );
  }

}
