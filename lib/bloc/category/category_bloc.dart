import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/repositories/course_repository.dart';

import '../../data/category_model.dart';

part 'category_event.dart';

part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final CourseRepository courseRepository;
  CategoryBloc({required this.courseRepository}) : super(CategoryLoading()) {
    on<GetCategories>(_getCategories);
    on<GetFilterCategories>(_onGetFilterCategories);
  }

  Future<void> _getCategories(GetCategories event, Emitter emit) async {
    emit(CategoryLoading());
    final res = await courseRepository.getCategories();
    res.fold(
      (l) => emit(CategoryFailure(message: l.reason)),
      (r) => emit(CategorySuccess(categories: r)),
    );
  }

  void _onGetFilterCategories(
      GetFilterCategories event, Emitter<CategoryState> emit) async {
    emit(CategoryLoading()); // Indicate loading state
    final result = await courseRepository
        .getCategoryFilters(); // Call the new repository method
    result.fold(
      (failure) => emit(CategoryFailure(
          message: failure.reason)), // Emit failure state
      (categories) => emit(CategorySuccess(
          categories:
              categories)), // Emit success state with fetched filter categories
    );
  }
}
