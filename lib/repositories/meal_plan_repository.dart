import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:http/http.dart' as http;
import 'package:http_interceptor/http/intercepted_client.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../core/exceptions/failure.dart';
import '../data/meal_plan_model.dart';

class MealPlanRepository {
  final InterceptedClient client;

  MealPlanRepository({required this.client});

  Future<Either<Failure, List<MealPlan>>> getAllMealPlans() async {
    try {
      final response = await client.get(Uri.parse(getAllMealPlan));

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['result'] == 'success') {
          final List<dynamic> content = jsonData['content'];
          final mealPlans = content.map((e) => MealPlan.fromJson(e)).toList();
          return Right(mealPlans);
        } else {
          return Left(Failure('Error fetching meal plans: ${jsonData['message']}'));
        }
      } else {
        return Left(Failure('Failed to load meal plans. Status code: ${response.statusCode}'));
      }
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  Future<MealPlan> getMealPlanById(String id) async {
    final response = await client.get(Uri.parse(getMealPlan).replace(queryParameters: {'id': id}));
    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      if (jsonData['result'] == 'success') {
        return MealPlan.fromJson(jsonData['content']);
      } else {
        throw Exception('Error fetching meal plan: ${jsonData['message']}');
      }
    } else {
      throw Exception('Failed to load meal plan. Status code: ${response.statusCode}');
    }
  }
}
