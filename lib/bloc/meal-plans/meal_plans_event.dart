abstract class MealPlanEvent {}

class LoadMealPlans extends MealPlanEvent {}

class LoadMealPlanById extends MealPlanEvent {
  final String id;
  LoadMealPlanById(this.id);
}
