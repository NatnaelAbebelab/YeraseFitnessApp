part of 'course_bloc.dart';

sealed class CourseEvent {}

final class GetCourses extends CourseEvent {}

final class FetchCourses extends CourseEvent {
  // page will always be 1 as per your API requirement
  final int page;

  // For isInitialFetch = true: this is the initial number of items to load.
  // For isInitialFetch = false (load more): this is the *increment* value for the page_size.
  final int pageSizeConfig;

  final bool isInitialFetch;

  // Filter parameters
  final String? categoryId;
  final int? minDuration;
  final int? maxDuration;
  final String? isCertificated;
  final String? languageCode;

  FetchCourses({
    required this.pageSizeConfig,
    this.page = 1, // Hardcoded or always passed as 1 from UI
    required this.isInitialFetch,
    this.categoryId,
    this.minDuration,
    this.maxDuration,
    this.isCertificated,
    this.languageCode,
  });
}
