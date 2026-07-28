import '../../data/meal_plan_model.dart';

import 'package:equatable/equatable.dart';


abstract class MealPlanState extends Equatable {
  const MealPlanState();

  @override
  List<Object?> get props => [];
}

class MealPlanInitial extends MealPlanState {
  const MealPlanInitial();
}

class MealPlanLoading extends MealPlanState {
  const MealPlanLoading();
}

class MealPlansLoaded extends MealPlanState {
  final List<MealPlan> mealPlans;

  const MealPlansLoaded({required this.mealPlans});

  @override
  List<Object?> get props => [mealPlans];
}

class MealPlanError extends MealPlanState {
  final String message;

  const MealPlanError({required this.message});

  @override
  List<Object?> get props => [message];
}
