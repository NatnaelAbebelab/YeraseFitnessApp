import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/repositories/course_repository.dart';

import '../../data/category_model.dart';
import '../../repositories/course_repository.dart';

part 'category_event.dart';

part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CourseRepository courseRepository;
  CategoryBloc({required this.courseRepository}) : super(CategoryLoading()) {
    on<GetCategories>(_getCategories);
  }

  _getCategories(GetCategories event, Emitter emit) async {
    emit(CategoryLoading());
    final res = await courseRepository.getCategories();
    res.fold(
      (l) => emit(CategoryFailure(message: l.reason)),
      (r) => emit(CategorySuccess(categories: r)),
    );
  }
}
