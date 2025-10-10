part of 'calorie_calculator_bloc.dart';

abstract class CalorieCalculatorEvent extends Equatable {
  const CalorieCalculatorEvent();

  @override
  List<Object> get props => [];
}

class CalculateCalorie extends CalorieCalculatorEvent {
  final double weight;
  final double height;
  final int age;
  final String gender;

  const CalculateCalorie({
    required this.weight,
    required this.height,
    required this.age,
    required this.gender,
  });

  @override
  List<Object> get props => [weight, height, age, gender];
}

class ResetCalorieCalculator extends CalorieCalculatorEvent {}