part of 'category_bloc.dart';

abstract class CategoryState {}

class CategoryLoading extends CategoryState {}

class CategorySuccess extends CategoryState {
  final List<CategoryModel> categories;

  CategorySuccess({required this.categories});
}

class CategoryFailure extends CategoryState {
  final String message;

  CategoryFailure({required this.message});
}
