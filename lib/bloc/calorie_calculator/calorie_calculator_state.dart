part of 'calorie_calculator_bloc.dart';

abstract class CalorieCalculatorState extends Equatable {
  const CalorieCalculatorState();

  @override
  List<Object> get props => [];
}

class CalorieCalculatorInitial extends CalorieCalculatorState {}

class CalorieCalculatorLoading extends CalorieCalculatorState {}

class CalorieCalculatorLoaded extends CalorieCalculatorState {
  final CalorieCalculatorResult result;

  const CalorieCalculatorLoaded(this.result);

  @override
  List<Object> get props => [result];
}

class CalorieCalculatorError extends CalorieCalculatorState {
  final String message;

  const CalorieCalculatorError(this.message);

  @override
  List<Object> get props => [message];
}
