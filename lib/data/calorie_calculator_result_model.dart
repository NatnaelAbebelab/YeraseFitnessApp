import 'package:equatable/equatable.dart';

class CalorieCalculatorResult extends Equatable {
  final double bmi;
  final String bodyState;
  final CaloriePlan maintainWeight;
  final CaloriePlan? slight;
  final CaloriePlan? extreme;

  const CalorieCalculatorResult({
    required this.bmi,
    required this.bodyState,
    required this.maintainWeight,
    this.slight,
    this.extreme,
  });

  factory CalorieCalculatorResult.fromJson(Map<String, dynamic> json) {
    return CalorieCalculatorResult(
      bmi: (json['BMI'] as num).toDouble(),
      bodyState: json['bodyState'] as String,
      maintainWeight: CaloriePlan.fromJson(json['maintainweight'] as Map<String, dynamic>),
      slight: json.containsKey('slight') ? CaloriePlan.fromJson(json['slight'] as Map<String, dynamic>) : null,
      extreme: json.containsKey('extreme') ? CaloriePlan.fromJson(json['extreme'] as Map<String, dynamic>) : null,
    );
  }

  @override
  List<Object?> get props => [bmi, bodyState, maintainWeight, slight, extreme];
}

class CaloriePlan extends Equatable {
  final int calorie;
  final Macros macros;
  final List<Meal> meals;

  const CaloriePlan({
    required this.calorie,
    required this.macros,
    required this.meals,
  });

  factory CaloriePlan.fromJson(Map<String, dynamic> json) {
    return CaloriePlan(
      calorie: json['calorie'] as int,
      macros: Macros.fromJson(json['macros'] as Map<String, dynamic>),
      meals: (json['meals'] as List<dynamic>)
          .map((mealJson) => Meal.fromJson(mealJson as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [calorie, macros, meals];
}

class Macros extends Equatable {
  final double proteinG;
  final double carbsG;
  final double fatsG;

  const Macros({
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
  });

  factory Macros.fromJson(Map<String, dynamic> json) {
    return Macros(
      proteinG: (json['protein_g'] as num).toDouble(),
      carbsG: (json['carbs_g'] as num).toDouble(),
      fatsG: (json['fats_g'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [proteinG, carbsG, fatsG];
}

class Meal extends Equatable {
  final String name;
  final String category;
  final int calorie;
  final double protein;
  final double carbs;
  final double fats;
  final String image;

  const Meal({
    required this.name,
    required this.category,
    required this.calorie,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.image,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      name: json['name'] as String,
      category: json['category'] as String,
      calorie: json['calorie'] as int,
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fats: (json['fats'] as num).toDouble(),
      image: json['image'] as String,
    );
  }

  @override
  List<Object?> get props => [name, category, calorie, protein, carbs, fats, image];
}
