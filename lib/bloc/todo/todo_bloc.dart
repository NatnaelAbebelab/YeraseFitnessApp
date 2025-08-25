import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/data/todo_model.dart'; // Make sure this path is correct
import 'package:uuid/uuid.dart';

import '../../repositories/todo_repository.dart'; // For generating unique IDs

part 'todo_event.dart';
part 'todo_state.dart';

const uuid = Uuid();

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc({required TodoRepository toDoRepository}) : super(TodoState(todos: [])) {
    on<AddTodoEvent>((event, emit) {
      // Ensure the todo has a unique ID
      final newTodo = event.todo.id.isEmpty
          ? event.todo.copyWith(id: uuid.v4())
          : event.todo;
      emit(
        state.copyWith(todos: [...state.todos, newTodo]),
      );
    });

    on<DeleteTodoEvent>((event, emit) {
      emit(
        state.copyWith(
          // Use ID for more reliable deletion
          todos: state.todos.where((todo) => todo.id != event.todo.id).toList(),
        ),
      );
    });

    on<UpdateTodoEvent>((event, emit) {
      final updatedTodos = state.todos.map((todo) {
        // Use ID for updating
        if (todo.id == event.updatedTodo.id) {
          return event.updatedTodo;
        }
        return todo;
      }).toList();
      emit(state.copyWith(todos: updatedTodos));
    });

    on<ToggleTodoCompletionEvent>((event, emit) {
      final updatedTodos = state.todos.map((todo) {
        if (todo.id == event.todo.id) {
          return todo.copyWith(isCompleted: !todo.isCompleted);
        }
        return todo;
      }).toList();
      emit(state.copyWith(todos: updatedTodos));
    });
  }
}
