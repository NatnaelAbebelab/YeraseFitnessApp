import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/data/meal_plan_detail_model.dart';
import 'package:yerase/repositories/meal_plan_repository.dart';

part 'meal_plan_detail_event.dart';
part 'meal_plan_detail_state.dart';

class MealPlanDetailBloc extends Bloc<MealPlanDetailEvent, MealPlanDetailState> {
  final MealPlanRepository mealPlanRepository;

  MealPlanDetailBloc({required this.mealPlanRepository}) : super(MealPlanDetailInitial()) {
    on<FetchMealPlanDetail>(_onFetchMealPlanDetail);
  }

  Future<void> _onFetchMealPlanDetail(
      FetchMealPlanDetail event,
      Emitter<MealPlanDetailState> emit,
      ) async {
    emit(MealPlanDetailLoading());
    log('MealPlanDetailBloc: Fetching detail for ID ${event.mealPlanId}', name: 'MealPlanDetailBloc');
    final result = await mealPlanRepository.getMealPlanDetailById(event.mealPlanId);

    result.fold(
          (failure) {
        log('MealPlanDetailBloc: Error - ${failure.reason}', name: 'MealPlanDetailBloc');
        emit(MealPlanDetailError(message: failure.reason ?? 'Failed to load meal plan details.'));
      },
          (mealPlanDetail) {
        log('MealPlanDetailBloc: Loaded - ${mealPlanDetail.mealPlanInfo.name}', name: 'MealPlanDetailBloc');
        emit(MealPlanDetailLoaded(mealPlanDetail: mealPlanDetail));
      },
    );
  }
}
