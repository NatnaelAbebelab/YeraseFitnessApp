part of 'course_detail_bloc.dart';

sealed class CourseDetailEvent {}

/// Event to fetch the details of a specific course.
final class FetchCourseDetail extends CourseDetailEvent {
  final String courseId;

  FetchCourseDetail({required this.courseId});

  @override
  String toString() => 'FetchCourseDetail { courseId: $courseId }';
}

// Add other events as needed later, for example:
// final class ToggleCourseSubscription extends CourseDetailEvent {
//   final String courseId;
//   final bool currentSubscriptionStatus;
//   ToggleCourseSubscription({required this.courseId, required this.currentSubscriptionStatus});
// }
//
// final class MarkLessonAsComplete extends CourseDetailEvent {
//   final String courseId;
//   final String lessonId;
//   MarkLessonAsComplete({required this.courseId, required this.lessonId});
// }