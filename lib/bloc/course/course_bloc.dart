import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/course_model.dart';
import '../../repositories/course_repository.dart' show CourseRepository;

part 'course_event.dart';
part 'course_state.dart';

class CourseBloc extends Bloc<CourseEvent, CourseState> {
  final CourseRepository courseRepository;
  CourseBloc({required this.courseRepository}) : super(CourseInitial()) {
    on<GetCourses>(_onGetCourses);
  }

  _onGetCourses(GetCourses event, emit) async {
    emit(CourseLoading());
    final res = await courseRepository.getCourses();
    res.fold(
      (l) => emit(CourseError(reason: l.reason)),
      (r) => emit(CourseLoaded(courses: r)),
    );
  }
}
