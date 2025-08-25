part of 'todo_bloc.dart';

class TodoState {
  final List<TodoModel> todos;

  TodoState({required this.todos});

  // Helper getters for active and completed tasks
  List<TodoModel> get activeTodos => todos.where((todo) => !todo.isCompleted).toList();
  List<TodoModel> get completedTodos => todos.where((todo) => todo.isCompleted).toList();

  TodoState copyWith({
    List<TodoModel>? todos,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
    );
  }
}