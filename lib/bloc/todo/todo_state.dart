part of 'todo_bloc.dart';

class TodoState {
  final List<TodoModel> todos;
  final bool isLoading;
  final String? errorMessage;

  const TodoState({
    this.todos = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  List<TodoModel> get activeTodos => todos.where((todo) => !todo.isCompleted).toList();
  List<TodoModel> get completedTodos => todos.where((todo) => todo.isCompleted).toList();

  TodoState copyWith({
    List<TodoModel>? todos,
    bool? isLoading,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }
}