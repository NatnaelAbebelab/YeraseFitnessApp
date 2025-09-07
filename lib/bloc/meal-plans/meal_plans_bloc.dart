import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/exceptions/failure.dart';
import '../../data/meal_plan_model.dart';
import '../../repositories/meal_plan_repository.dart';
import 'package:dartz/dartz.dart';

import 'meal_plans_event.dart';
import 'meal_plans_state.dart';

class MealPlanBloc extends Bloc<MealPlanEvent, MealPlanState> {
  final MealPlanRepository mealPlanRepository;
  List<MealPlan> _loadedMealPlansInternal = [];
  bool _canLoadMoreMealPlansInternal = true;

  int _currentApiPageSizeToRequestForMealPlans;

  MealPlanBloc({
    required this.mealPlanRepository,
    int initialPageSize = 10,
    int loadMorePageSizeIncrement = 10,
  })  : _currentApiPageSizeToRequestForMealPlans = initialPageSize,
        super(const MealPlanInitial()) {
    on<LoadMealPlans>(_onLoadMealPlans);
    on<FetchMealPlanList>(_onFetchMealPlanList);
  }

  bool get canCurrentlyLoadMoreMealPlans => _canLoadMoreMealPlansInternal;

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

  Future<void> _onFetchMealPlanList(FetchMealPlanList event, Emitter<MealPlanState> emit) async {
    final int previousItemCount = _loadedMealPlansInternal.length;

    if (event.isInitialFetch) {
      log('MealPlanBloc: _onFetchMealPlanList (Initial/Filter). Requesting pageSize: ${event.pageSizeConfig}', name: 'MealPlanBloc');
      _currentApiPageSizeToRequestForMealPlans = event.pageSizeConfig;
      _loadedMealPlansInternal = [];
      _canLoadMoreMealPlansInternal = true;
      emit(const MealPlanLoading());
    } else {
      if (!_canLoadMoreMealPlansInternal) {
        log('MealPlanBloc: _onFetchMealPlanList (Load More) - Cannot load more, returning.', name: 'MealPlanBloc');
        return;
      }
      _currentApiPageSizeToRequestForMealPlans += event.pageSizeConfig;
      log('MealPlanBloc: _onFetchMealPlanList (Load More). New target API pageSize: $_currentApiPageSizeToRequestForMealPlans', name: 'MealPlanBloc');
    }

    final Either<Failure, List<MealPlan>> result =
    await mealPlanRepository.getPaginatedFilteredMealPlans(
      page: event.page,
      pageSize: _currentApiPageSizeToRequestForMealPlans,
      courseId: event.courseId,
      course: event.course,
      minRecipes: event.minRecipes,
      maxRecipes: event.maxRecipes,
    );

    result.fold(
          (failure) {
        log('MealPlanBloc: _onFetchMealPlanList failed. Reason: ${failure.reason}', name: 'MealPlanBloc');
        _canLoadMoreMealPlansInternal = false;
        if (!event.isInitialFetch) {
          _currentApiPageSizeToRequestForMealPlans -= event.pageSizeConfig;
          log('MealPlanBloc: Reverted _currentApiPageSizeToRequestForMealPlans to $_currentApiPageSizeToRequestForMealPlans due to load more failure.', name: 'MealPlanBloc');
        }
        emit(MealPlanError(message: failure.reason ?? 'Failed to fetch meal plans'));
      },
          (newlyFetchedMealPlans) {
        log('MealPlanBloc: _onFetchMealPlanList successfully fetched ${newlyFetchedMealPlans.length} meal plans. Requested pageSize: $_currentApiPageSizeToRequestForMealPlans', name: 'MealPlanBloc');

        _loadedMealPlansInternal = newlyFetchedMealPlans;

        if (newlyFetchedMealPlans.length < _currentApiPageSizeToRequestForMealPlans) {
          _canLoadMoreMealPlansInternal = false;
          log('MealPlanBloc: Cannot load more (FetchMealPlanList). Fetched count < requested pageSize.', name: 'MealPlanBloc');
        } else {
          if (!event.isInitialFetch && newlyFetchedMealPlans.length <= previousItemCount) {
            _canLoadMoreMealPlansInternal = false;
            log('MealPlanBloc: Cannot load more (FetchMealPlanList). Fetched count not greater than previous after load more.', name: 'MealPlanBloc');
          } else {
            _canLoadMoreMealPlansInternal = true;
            log('MealPlanBloc: Can potentially load more (FetchMealPlanList).', name: 'MealPlanBloc');
          }
        }
        emit(MealPlansLoaded(mealPlans: List.from(_loadedMealPlansInternal)));
      },
    );
  }
}