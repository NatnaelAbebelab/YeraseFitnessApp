import 'dart:convert';
import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/data/category_model.dart';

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
}
