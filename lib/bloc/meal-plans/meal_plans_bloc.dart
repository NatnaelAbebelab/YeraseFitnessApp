import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/exceptions/failure.dart';
import '../../data/meal_plan_model.dart';
import '../../repositories/meal_plan_repository.dart';
import 'package:dartz/dartz.dart';

import 'meal_plans_event.dart';
import 'meal_plans_state.dart';

class MealPlanBloc extends Bloc<MealPlanEvent, MealPlanState> {
  final MealPlanRepository mealPlanRepository;

  MealPlanBloc({required this.mealPlanRepository}) : super(const MealPlanInitial()) {
    on<LoadMealPlans>(_onLoadMealPlans);
  }

  Future<void> _onLoadMealPlans(
      LoadMealPlans event,
      Emitter<MealPlanState> emit,
      ) async {
    emit(const MealPlanLoading());

    final Either<Failure, List<MealPlan>> res = await mealPlanRepository.getAllMealPlans();

    res.fold(
          (failure) => emit(MealPlanError(message: failure.reason)),
          (mealPlans) => emit(MealPlansLoaded(mealPlans: mealPlans)),
    );
  }
}

