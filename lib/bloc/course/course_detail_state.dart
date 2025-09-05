part of 'course_detail_bloc.dart'; // Make sure this path is correct

sealed class CourseDetailState {}

final class CourseDetailInitial extends CourseDetailState {}

final class CourseDetailLoading extends CourseDetailState {}

// ***** THIS IS LIKELY YOUR NEW SUCCESS STATE NAME *****
final class CourseDetailLoaded extends CourseDetailState { // Or whatever you named it
  final CourseDetail courseDetail; // <<<< IT EXPECTS 'courseDetail'

  CourseDetailLoaded({required this.courseDetail}); // <<<< CONSTRUCTOR PARAMETER IS 'courseDetail'

  @override
  String toString() => 'CourseDetailLoaded { courseTitle: ${courseDetail.title} }'; // Access title via CourseDetail
}

final class CourseDetailError extends CourseDetailState {
  final String reason;
  CourseDetailError({required this.reason});
  @override
  String toString() => 'CourseDetailError { reason: $reason }';
}