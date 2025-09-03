import 'dart:convert';
import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yerase/data/todo_model.dart';
import 'package:uuid/uuid.dart';

part 'todo_event.dart';
part 'todo_state.dart';

const uuid = Uuid();
const String _baseTodosSharedPrefsKey = 'todosList';

class TodoBloc extends Bloc<TodoEvent, TodoState> {
  String? _currentUserEmail;

  TodoBloc() : super(const TodoState(todos: [], isLoading: false, errorMessage: null)) {
    on<UserChangedEvent>(_onUserChanged);
    on<LoadTodosEvent>(_onLoadTodos);
    on<AddTodoEvent>(_onAddTodo);
    on<DeleteTodoEvent>(_onDeleteTodo);
    on<UpdateTodoEvent>(_onUpdateTodo);
    on<ToggleTodoCompletionEvent>(_onToggleTodoCompletion);
  }

  String? _getTodosKeyForCurrentUser() {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      return null;
    }
    return '${_baseTodosSharedPrefsKey}_$_currentUserEmail';
  }

  Future<void> _saveTodos(List<TodoModel> todos) async {
    final userSpecificKey = _getTodosKeyForCurrentUser();
    if (userSpecificKey == null) {
      log("TodoBloc: Cannot save todos, no user email set in BLoC.");
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = todos.map((todo) => jsonEncode(todo.toMap())).toList();
      await prefs.setStringList(userSpecificKey, todosJson);
    } catch (e) {
      log("TodoBloc: Failed to save todos - $e");
    }
  }

  Future<void> _onUserChanged(UserChangedEvent event, Emitter<TodoState> emit) async {
    _currentUserEmail = event.email;
    if (_currentUserEmail != null && _currentUserEmail!.isNotEmpty) {
      emit(state.copyWith(
          todos: [],
          isLoading: true,
          errorMessage: null,
          clearErrorMessage: true));
      add(LoadTodosEvent());
    } else {
      emit(state.copyWith(
          todos: [], isLoading: false, errorMessage: "Please log in to manage your tasks."));
    }
  }

  Future<void> _onLoadTodos(LoadTodosEvent event, Emitter<TodoState> emit) async {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      emit(state.copyWith(
          todos: [], isLoading: false, errorMessage: "Please log in to manage your tasks."));
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: null, clearErrorMessage: true));
    final userSpecificKey = _getTodosKeyForCurrentUser();

    if (userSpecificKey == null) {
      emit(state.copyWith(
          todos: [], isLoading: false, errorMessage: "Cannot load tasks: User context is missing."));
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final todosJson = prefs.getStringList(userSpecificKey);
      if (todosJson != null) {
        final loadedTodos = todosJson
            .map((todoString) =>
            TodoModel.fromJson(jsonDecode(todoString) as Map<String, dynamic>))
            .toList();
        emit(state.copyWith(todos: loadedTodos, isLoading: false));
      } else {
        emit(state.copyWith(todos: [], isLoading: false));
      }
    } catch (e) {
      log("TodoBloc: Failed to load tasks - $e");
      emit(state.copyWith(errorMessage: 'Failed to load tasks due to an error.', isLoading: false));
    }
  }

  void _onAddTodo(AddTodoEvent event, Emitter<TodoState> emit) {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      log("TodoBloc: Cannot add todo, no user logged in.");
      return;
    }
    final newTodo =
    event.todo.id.isEmpty ? event.todo.copyWith(id: uuid.v4()) : event.todo;
    final newTodos = [...state.todos, newTodo];
    emit(state.copyWith(todos: newTodos));
    _saveTodos(newTodos);
  }

  void _onDeleteTodo(DeleteTodoEvent event, Emitter<TodoState> emit) {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      log("TodoBloc: Cannot delete todo, no user logged in.");
      return;
    }
    final newTodos = state.todos.where((todo) => todo.id != event.todo.id).toList();
    emit(state.copyWith(todos: newTodos));
    _saveTodos(newTodos);
  }

  void _onUpdateTodo(UpdateTodoEvent event, Emitter<TodoState> emit) {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      log("TodoBloc: Cannot update todo, no user logged in.");
      return;
    }
    final updatedTodos = state.todos.map((todo) {
      if (todo.id == event.updatedTodo.id) {
        return event.updatedTodo;
      }
      return todo;
    }).toList();
    emit(state.copyWith(todos: updatedTodos));
    _saveTodos(updatedTodos);
  }

  void _onToggleTodoCompletion(
      ToggleTodoCompletionEvent event, Emitter<TodoState> emit) {
    if (_currentUserEmail == null || _currentUserEmail!.isEmpty) {
      log("TodoBloc: Cannot toggle todo completion, no user logged in.");
      return;
    }
    final updatedTodos = state.todos.map((todo) {
      if (todo.id == event.todo.id) {
        return todo.copyWith(isCompleted: !todo.isCompleted);
      }
      return todo;
    }).toList();
    emit(state.copyWith(todos: updatedTodos));
    _saveTodos(updatedTodos);
  }
}
