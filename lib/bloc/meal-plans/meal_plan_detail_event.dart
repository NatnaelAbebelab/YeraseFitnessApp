part of 'meal_plan_detail_bloc.dart';

abstract class MealPlanDetailEvent extends Equatable {
  const MealPlanDetailEvent();

  @override
  List<Object> get props => [];
}

class FetchMealPlanDetail extends MealPlanDetailEvent {
  final String mealPlanId;

  const FetchMealPlanDetail({required this.mealPlanId});

  @override
  List<Object> get props => [mealPlanId];
}