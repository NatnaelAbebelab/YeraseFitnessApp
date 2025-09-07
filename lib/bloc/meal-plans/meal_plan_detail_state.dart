part of 'meal_plan_detail_bloc.dart';

abstract class MealPlanDetailState extends Equatable {
  const MealPlanDetailState();

  @override
  List<Object> get props => [];
}

class MealPlanDetailInitial extends MealPlanDetailState {}

class MealPlanDetailLoading extends MealPlanDetailState {}

class MealPlanDetailLoaded extends MealPlanDetailState {
  final MealPlanDetail mealPlanDetail;

  const MealPlanDetailLoaded({required this.mealPlanDetail});

  @override
  List<Object> get props => [mealPlanDetail];
}

class MealPlanDetailError extends MealPlanDetailState {
  final String message;

  const MealPlanDetailError({required this.message});

  @override
  List<Object> get props => [message];
}