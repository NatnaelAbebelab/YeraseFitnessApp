import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:yerase/data/calorie_calculator_result_model.dart';
import 'package:yerase/repositories/calorie_calculator_repository.dart';
import 'dart:developer';

part 'calorie_calculator_event.dart';
part 'calorie_calculator_state.dart';

class CalorieCalculatorBloc extends Bloc<CalorieCalculatorEvent, CalorieCalculatorState> {
  final CalorieCalculatorRepository calorieCalculatorRepository;

  CalorieCalculatorBloc({required this.calorieCalculatorRepository}) : super(CalorieCalculatorInitial()) {
    on<CalculateCalorie>(_onCalculateCalorie);
    on<ResetCalorieCalculator>(_onReset);
  }

  Future<void> _onCalculateCalorie(
      CalculateCalorie event,
      Emitter<CalorieCalculatorState> emit,
      ) async {
    emit(CalorieCalculatorLoading());
    try {
      final result = await calorieCalculatorRepository.calculateCalorie(
        weight: event.weight,
        height: event.height,
        age: event.age,
        gender: event.gender,
      );

      result.fold(
            (failure) {
          log('Calorie calculation failed: ${failure.reason}', name: 'CalorieCalculatorBloc');
          emit(CalorieCalculatorError(failure.reason));
        },
            (data) {
          log('Calorie calculation successful. BMI: ${data.bmi}', name: 'CalorieCalculatorBloc');
          emit(CalorieCalculatorLoaded(data));
        },
      );
    } catch (e) {
      log('Unexpected error in CalorieCalculatorBloc: $e', name: 'CalorieCalculatorBloc');
      emit(CalorieCalculatorError('An unexpected error occurred. Please try again.'));
    }
  }

  void _onReset(
      ResetCalorieCalculator event,
      Emitter<CalorieCalculatorState> emit,
      ) {
    emit(CalorieCalculatorInitial());
  }
}
