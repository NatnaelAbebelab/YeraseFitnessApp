part of 'course_bloc.dart';

sealed class CourseState {}

final class CourseInitial extends CourseState {}

final class CourseLoading extends CourseState {}

final class CourseLoaded extends CourseState {
  final List<Course> courses;
  CourseLoaded({required this.courses});
}

final class CourseError extends CourseState {
  final String reason;

  CourseError({required this.reason});
}
