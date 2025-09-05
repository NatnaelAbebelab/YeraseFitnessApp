import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:yerase/core/exceptions/failure.dart'; // Your Failure class
import 'package:yerase/data/course_model.dart'; // Your enhanced Course model
import 'package:yerase/repositories/course_repository.dart'; // Your CourseRepository
import 'dart:developer';

import '../../data/course_detail_model.dart'; // For logging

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

    // ***** MODIFICATION: Expect CourseDetail from repository *****
    final Either<Failure, CourseDetail> result = // Type should be CourseDetail
    await _courseRepository.getCourseDetails(event.courseId);

    result.fold(
          (failure) {
        log('Error fetching course details: ${failure.reason}', name: 'CourseDetailBloc', error: failure.reason);
        emit(CourseDetailError(reason: failure.reason ?? 'Failed to load course details'));
      },
      // 'detailedCourseData' here is an instance of CourseDetail
          (detailedCourseData) {
        log('Successfully loaded course details for "${detailedCourseData.title}"', name: 'CourseDetailBloc'); // Assuming CourseDetail has a 'title' getter
        // ***** MODIFICATION: Pass to 'courseDetail' parameter *****
        emit(CourseDetailLoaded(courseDetail: detailedCourseData));
      },
    );
  }
}

