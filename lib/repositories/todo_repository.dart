import 'dart:convert';
import 'dart:developer';
import 'package:dartz/dartz.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:yerase/core/exceptions/failure.dart';
import '../core/constants/url_constants.dart';
import '../data/todo_model.dart';

class TodoRepository {
  final InterceptedClient client;

  TodoRepository({required this.client});

  Future<Either<Failure, List<TodoModel>>> getAllTodos() async {
    try {
      final response = await client.get(Uri.parse(getAllTodosUrl));

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is Map<String, dynamic>) {
          final contentList = responseData['content'] as List<dynamic>?;
          if (contentList == null) {
            return const Right([]);
          }
          final todos = contentList
              .map((item) => TodoModel.fromJson(item as Map<String, dynamic>))
              .toList();
          return Right(todos);
        }
        else if (responseData is List) {
          final todos = responseData
              .map((item) => TodoModel.fromJson(item as Map<String, dynamic>))
              .toList();
          return Right(todos);
        }

        else {
          log('GetAllTodos unexpected response format: ${response.body}');
          return Left(Failure('Failed to load todos: Unexpected response format'));
        }
      } else {
        log('GetAllTodos failed: ${response.statusCode}, Body: ${response.body}');
        return Left(Failure('Failed to load todos: Status code ${response.statusCode}'));
      }
    } catch (e) {
      log('GetAllTodos exception: $e');
      return Left(Failure('Failed to load todos: An unexpected error occurred. $e'));
    }
  }

  Future<Either<Failure, TodoModel>> addTodo(TodoModel todo) async {
    try {
      final Uri url = Uri.parse(addTodoUrl);
      final body = jsonEncode(todo.toMap());

      final response = await client.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 201) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is Map<String, dynamic>) {
          final addedTodo = TodoModel.fromJson(responseData);
          return Right(addedTodo);
        } else {
          log('AddTodo unexpected response format: ${response.body}');
          return Left(Failure('Failed to add todo: Unexpected response format'));
        }
      } else {
        log('AddTodo failed: ${response.statusCode}, Body: ${response.body}');
        return Left(Failure('Failed to add todo: Status code ${response.statusCode}'));
      }
    } catch (e) {
      log('AddTodo exception: $e');
      return Left(Failure('Failed to add todo: An unexpected error occurred. $e'));
    }
  }

  Future<Either<Failure, TodoModel>> updateTodo(TodoModel todo) async {
    if (todo.id.isEmpty) {
      return Left(Failure('Failed to update todo: Todo ID is missing.'));
    }
    try {
      final Uri url = Uri.parse(updateTodoUrl);
      final body = jsonEncode(todo.toMap());

      final response = await client.put(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final dynamic responseData = jsonDecode(response.body);
        if (responseData is Map<String, dynamic>) {
          final updatedTodo = TodoModel.fromJson(responseData);
          return Right(updatedTodo);
        } else {
          log('UpdateTodo unexpected response format: ${response.body}');
          return Left(Failure('Failed to update todo: Unexpected response format'));
        }
      } else {
        log('UpdateTodo failed: ${response.statusCode}, Body: ${response.body}');
        return Left(Failure('Failed to update todo: Status code ${response.statusCode}'));
      }
    } catch (e) {
      log('UpdateTodo exception: $e');
      return Left(Failure('Failed to update todo: An unexpected error occurred. $e'));
    }
  }

  Future<Either<Failure, Unit>> deleteTodo(String todoId) async {
    if (todoId.isEmpty) {
      return Left(Failure('Failed to delete todo: Todo ID is missing.'));
    }
    try {
      final Uri url = Uri.parse('$deleteTodoUrl$todoId');

      final response = await client.delete(url);
      if (response.statusCode == 200 || response.statusCode == 204) {
        return const Right(unit);
      } else {
        log('DeleteTodo failed: ${response.statusCode}, Body: ${response.body}');
        return Left(Failure('Failed to delete todo: Status code ${response.statusCode}'));
      }
    } catch (e) {
      log('DeleteTodo exception: $e');
      return Left(Failure('Failed to delete todo: An unexpected error occurred. $e'));
    }
  }
}
