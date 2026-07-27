import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/data/calorie_calculator_result_model.dart';

class CalorieCalculatorRepository {
  final InterceptedClient client;

  CalorieCalculatorRepository({required this.client});

  Future<Either<Failure, CalorieCalculatorResult>> calculateCalorie({
    required double weight,
    required double height,
    required int age,
    required String gender,
  }) async {
    final uri = Uri.parse(calorieCalculatorUrl);

    final requestBody = jsonEncode({
      'weight': weight,
      'height': height,
      'age': age,
      'gender': gender,
    });

    log("Requesting calorie calculation with body: $requestBody", name: "CalorieCalculatorRepository");

    try {
      final response = await client.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: requestBody,
      );

      log("Calorie Calculation API Status: ${response.statusCode}", name: "CalorieCalculatorRepository");

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (responseBody['result'] == 'success' && responseBody['content'] != null) {
          final result = CalorieCalculatorResult.fromJson(responseBody['content'] as Map<String, dynamic>);
          log("Successfully parsed calorie calculation result.", name: "CalorieCalculatorRepository");
          return Right(result);
        } else {
          final message = responseBody['message'] ?? 'API returned success but content is missing.';
          log("API Error: $message", name: "CalorieCalculatorRepository");
          return Left(Failure(message));
        }
      } else {
        final message = responseBody['message'] ?? 'Failed to calculate calories.';
        log("API Error - Status ${response.statusCode}: $message", name: "CalorieCalculatorRepository");
        return Left(Failure('API Error: $message'));
      }
    } catch (e, stackTrace) {
      log('Exception during calorie calculation: $e', error: e, stackTrace: stackTrace, name: "CalorieCalculatorRepository");
      return Left(Failure(Failure.userMessage('An unexpected error occurred: $e')));
    }
  }
}
