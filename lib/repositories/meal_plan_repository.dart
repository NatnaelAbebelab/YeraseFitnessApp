import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http/intercepted_client.dart';
import 'package:yerase/core/constants/url_constants.dart';
import '../core/exceptions/failure.dart';
import '../data/meal_plan_detail_model.dart';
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

  Future<Either<Failure, List<MealPlan>>> getPaginatedFilteredMealPlans({
    int page = 1,
    required int pageSize,
    String? courseId,
    String? course,
    int? minRecipes,
    int? maxRecipes,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'page_size': pageSize.toString(),
      };

      if (courseId != null && courseId.isNotEmpty) {
        queryParams['course_id'] = courseId;
      }
      if (course != null && course.isNotEmpty) {
        queryParams['course'] = course;
      }
      if (minRecipes != null) {
        queryParams['min_recipes'] = minRecipes.toString();
      }
      if (maxRecipes != null) {
        queryParams['max_recipes'] = maxRecipes.toString();
      }
      final uri = Uri.parse(getAllMealPlan).replace(queryParameters: queryParams);
      log('Fetching Meal Plans from: $uri', name: 'MealPlanRepository');

      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['result'] == 'success') {
          final List<dynamic> contentList = jsonData['content'] as List<dynamic>? ?? [];
          final mealPlans = contentList.map((e) => MealPlan.fromJson(e as Map<String, dynamic>)).toList();
          return Right(mealPlans);
        } else {
          return Left(Failure(jsonData['message'] as String? ?? 'Error fetching meal plans'));
        }
      } else if (response.statusCode == 404) {
        return Left(Failure('No meal plan found.'));
      } else {
        return Left(Failure('Failed to load meal plans. Status code: ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Exception in getPaginatedFilteredMealPlans: $e\n$s', name: 'MealPlanRepository', error: e, stackTrace: s);
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

  Future<Either<Failure, MealPlanDetail>> getMealPlanDetailById(String id) async {
    final Uri uri = Uri.parse(getMealPlan).replace(queryParameters: {'id': id});
    log('Fetching Meal Plan Detail from: $uri', name: 'MealPlanRepository');

    try {
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        log('MealPlanDetail Response: ${response.body}', name: 'MealPlanRepository');

        if (jsonData['result'] == 'success' && jsonData['content'] != null) {
          final mealPlanDetail = MealPlanDetail.fromJson(jsonData);
          return Right(mealPlanDetail);
        } else {
          final String message = jsonData['message'] as String? ?? 'Unknown error parsing meal plan detail';
          log('Error fetching meal plan detail: $message. Full response: $jsonData', name: 'MealPlanRepository');
          return Left(Failure('Error fetching meal plan detail: $message'));
        }
      } else {
        log('Failed to load meal plan detail. Status: ${response.statusCode}, Body: ${response.body}', name: 'MealPlanRepository');
        return Left(Failure('Failed to load meal plan detail. Status code: ${response.statusCode}'));
      }
    } catch (e, s) {
      log('Exception in getMealPlanDetailById: $e\n$s', name: 'MealPlanRepository', error: e, stackTrace: s);
      return Left(Failure('An unexpected error occurred: ${e.toString()}'));
    }
  }

}
