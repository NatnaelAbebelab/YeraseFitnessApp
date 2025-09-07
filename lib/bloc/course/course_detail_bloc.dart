import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:yerase/core/exceptions/failure.dart';
import 'package:yerase/repositories/course_repository.dart';
import 'dart:developer';
import '../../data/course_detail_model.dart';

part 'course_detail_event.dart';
part 'course_detail_state.dart';


class CourseDetailBloc extends Bloc<CourseDetailEvent, CourseDetailState> {
  final CourseRepository _courseRepository;

  CourseDetailBloc({required CourseRepository courseRepository})
      : _courseRepository = courseRepository,
        super(CourseDetailInitial()) {
    on<FetchCourseDetail>(_onFetchCourseDetail);
  }

  Future<void> _onFetchCourseDetail(
      FetchCourseDetail event,
      Emitter<CourseDetailState> emit,
      ) async {
    emit(CourseDetailLoading());
    log('Fetching details for course ID: ${event.courseId}', name: 'CourseDetailBloc');

    final Either<Failure, CourseDetail> result =
    await _courseRepository.getCourseDetails(event.courseId);

    result.fold(
          (failure) {
        log('Error fetching course details: ${failure.reason}', name: 'CourseDetailBloc', error: failure.reason);
        emit(CourseDetailError(reason: failure.reason ?? 'Failed to load course details'));
      },
          (detailedCourseData) {
        log('Successfully loaded course details for "${detailedCourseData.title}"', name: 'CourseDetailBloc');
        emit(CourseDetailLoaded(courseDetail: detailedCourseData));
      },
    );
  }
}

