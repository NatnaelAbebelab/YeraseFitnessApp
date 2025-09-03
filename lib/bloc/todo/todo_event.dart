part of 'todo_bloc.dart';

sealed class TodoEvent {
  const TodoEvent();
}

final class LoadTodosEvent extends TodoEvent {}

final class AddTodoEvent extends TodoEvent {
  final TodoModel todo;
  const AddTodoEvent({required this.todo});
}

final class UpdateTodoEvent extends TodoEvent {
  final TodoModel updatedTodo;
  const UpdateTodoEvent({required this.updatedTodo});
}

final class DeleteTodoEvent extends TodoEvent {
  final TodoModel todo;
  const DeleteTodoEvent({required this.todo});
}

final class ToggleTodoCompletionEvent extends TodoEvent {
  final TodoModel todo;
  const ToggleTodoCompletionEvent({required this.todo});
}

final class UserChangedEvent extends TodoEvent {
  final String? email;
  const UserChangedEvent({required this.email});
}