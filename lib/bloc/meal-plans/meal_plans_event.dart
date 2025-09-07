abstract class MealPlanEvent {}

class LoadMealPlans extends MealPlanEvent {}

class LoadMealPlanById extends MealPlanEvent {
  final String id;
  LoadMealPlanById(this.id);
}

final class FetchMealPlanList extends MealPlanEvent {
  final int page;

  final int pageSizeConfig;

  final bool isInitialFetch;

  final String? courseId;
  final String? course;
  final int? minRecipes;
  final int? maxRecipes;

  FetchMealPlanList({
    required this.pageSizeConfig,
    this.page = 1,
    required this.isInitialFetch,
    this.courseId,
    this.course,
    this.minRecipes,
    this.maxRecipes,
  });

  List<Object?> get props => [
    page,
    pageSizeConfig,
    isInitialFetch,
    courseId,
    course,
    minRecipes,
    maxRecipes,
  ];
}
