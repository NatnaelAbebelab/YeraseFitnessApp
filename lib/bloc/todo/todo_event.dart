part of 'todo_bloc.dart';

sealed class TodoEvent {}

final class AddTodoEvent extends TodoEvent {
  final TodoModel todo;
  AddTodoEvent({required this.todo});
}

final class DeleteTodoEvent extends TodoEvent {
  final TodoModel todo; // Consider using todoId for deletion
  DeleteTodoEvent({required this.todo});
}

final class UpdateTodoEvent extends TodoEvent {
  final TodoModel updatedTodo;
  UpdateTodoEvent({required this.updatedTodo}); // Pass the whole updatedTodo
}

// New event for toggling completion status
final class ToggleTodoCompletionEvent extends TodoEvent {
  final TodoModel todo;
  ToggleTodoCompletionEvent({required this.todo});
}