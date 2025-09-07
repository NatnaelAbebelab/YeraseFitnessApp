import 'package:equatable/equatable.dart';
import 'package:yerase/data/meal_plan_model.dart';
import 'package:yerase/data/recipe_model.dart';

class MealPlanDetail extends Equatable {
  final bool isSubscribed;
  final MealPlan mealPlanInfo;
  final List<Recipe> recipes;

  const MealPlanDetail({
    required this.isSubscribed,
    required this.mealPlanInfo,
    required this.recipes,
  });

  factory MealPlanDetail.fromJson(Map<String, dynamic> json) {
    final content = json['content'] as Map<String, dynamic>? ?? {};

    return MealPlanDetail(
      isSubscribed: (content['isSubscribed'] as String? ?? 'false').toLowerCase() == 'true',
      mealPlanInfo: MealPlan.fromJson(content['meal_plans'] as Map<String, dynamic>? ?? {}),
      recipes: (content['recipes'] as List<dynamic>? ?? [])
          .map((recipeJson) => Recipe.fromJson(recipeJson as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [isSubscribed, mealPlanInfo, recipes];
}