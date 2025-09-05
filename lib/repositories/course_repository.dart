import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/data/category_model.dart';
import 'package:yerase/data/course_detail_model.dart';

import '../data/course_model.dart';

class CourseRepository {
  final InterceptedClient client;

  CourseRepository({required this.client});

  Future<Either<Failure, List<Course>>> getCourses() async {
    try {
      final response = await client.get(Uri.parse(getCourseUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map;
        final courses = data['content'] as List;
        return Right(courses.map((course) => Course.fromJson(course)).toList());
      } else {
        return Left(Failure('Failed to get courses'));
      }
    } catch (e) {
      return Left(Failure('Failed to get courses'));
    }
  }

  Future<Either<Failure, List<CategoryModel>>> getCategories() async {
    try {
      final response = await client.get(Uri.parse(getCourseCategoryUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map;
        final courses = data['content']['results'] as List;
        return Right(
            courses.map((course) => CategoryModel.fromJson(course)).toList());
      } else {
        return Left(Failure('Failed to get courses'));
      }
    } catch (e) {
      return Left(Failure('Failed to get courses'));
    }
  }

  Future<Either<Failure, List<CategoryModel>>> getCategoryFilters() async {
    try {
      final response = await client.get(Uri.parse(getCourseCategoryUrl).replace(queryParameters: {
        'page': '1',
        'page_size': '50', // Fetch up to 50 categories
      }));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map;
        final courses = data['content']['results'] as List;
        return Right(
            courses.map((course) => CategoryModel.fromJson(course)).toList());
      } else {
        return Left(Failure('Failed to get courses'));
      }
    } catch (e) {
      return Left(Failure('Failed to get courses'));
    }
  }

  Future<Either<Failure, List<Course>>> getPaginatedFilteredCourses({
    required int page,
    required int pageSize,
    String? categoryId,
    // Using String? for categoryId from FilterOptions
    int? minDuration,
    int? maxDuration,
    String? isCertificated, // "yes" or "no"
    String? languageCode,   // e.g., "am", "en"
    // Add any other filter parameters your API supports
  }) async {
    Map<String, String> queryParams = {
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };

    if (categoryId != null && categoryId.isNotEmpty) {
      queryParams['category'] = categoryId;
    }
    if (minDuration != null) {
      queryParams['min_duration'] = minDuration.toString();
    }
    if (maxDuration != null) {
      queryParams['max_duration'] = maxDuration.toString();
    }
    if (isCertificated != null && isCertificated.isNotEmpty) {
      queryParams['is_certificated'] = isCertificated;
    }
    if (languageCode != null && languageCode.isNotEmpty) {
      queryParams['language'] = languageCode;
    }
    // Add other filters to queryParams here

    final uri = Uri.parse(getCourseUrl).replace(queryParameters: queryParams); // Ensure getCourseUrl is correct base URL
    log('Fetching paginated/filtered courses from: $uri');

    try {
      final response = await client.get(uri);
      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['result'] == 'success' && responseData['content'] != null) {
          final List<dynamic> courseListJson = responseData['content'] ?? [];
          return Right(courseListJson.map((json) => Course.fromJson(json)).toList());
        } else {
          log('API Error in getPaginatedFilteredCourses: ${responseData['message']}');
          return Left(Failure(responseData['message'] ?? 'Failed to parse paginated courses'));
        }
      } else if (response.statusCode == 404) {
        log('HTTP Error in getPaginatedFilteredCourses: ${response.statusCode} - ${response.body}');
        return Left(Failure('No course detail not found.'));
      } else {
        log('HTTP Error in getPaginatedFilteredCourses: ${response.statusCode} - ${response.body}');
        return Left(Failure('Failed to get courses (Status: ${response.statusCode})'));
      }
    } catch (e) {
      log('Exception in getPaginatedFilteredCourses: $e');
      return Left(Failure('Failed to get courses: $e'));
    }
  }

  Future<Either<Failure, CourseDetail>> getCourseDetails(String courseId) async { // Return type is now Course
    final uri = Uri.parse(getCourseDetailUrl).replace(queryParameters: {'id': courseId}); // Adjust if it's a query param
    log('Fetching course details from: $uri', name: 'CourseRepository');

    try {
      final response = await client.get(uri);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;
        if (responseData['result'] == 'success' && responseData['content'] != null) {
          final contentJson = responseData['content'] as Map<String, dynamic>;
          // Directly parse the content into your updated Course model
          return Right(CourseDetail.fromJson(contentJson));
        } else {
          log('API Error in getCourseDetails: ${responseData['message']}', name: 'CourseRepository');
          return Left(Failure(responseData['message'] ?? 'Failed to parse course details'));
        }
      } else if (response.statusCode == 404){
        log('HTTP Error in getCourseDetails: ${response.statusCode} - ${response.body}', name: 'CourseRepository');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>; // Try to parse error
        return Left(Failure('Course not found.'));
      } else {
        log('HTTP Error in getCourseDetails: ${response.statusCode} - ${response.body}', name: 'CourseRepository');
        final responseData = jsonDecode(response.body) as Map<String, dynamic>; // Try to parse error
        return Left(Failure(responseData['message'] ?? 'Failed to get course details (Status: ${response.statusCode})'));
      }
    } catch (e, s) {
      log('Exception in getCourseDetails: $e\n$s', name: 'CourseRepository', error: e, stackTrace: s);
      return Left(Failure('An unexpected error occurred: $e'));
    }
  }
}
