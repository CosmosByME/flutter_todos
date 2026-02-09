import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todos_api/todos_api.dart';

class LocalStorageTodosApi extends TodosApi {
  LocalStorageTodosApi({required SharedPreferences plugin}) : _plugin = plugin {
    _init();
  }

  final SharedPreferences _plugin;

  late final _todoStreamController = BehaviorSubject<List<Todo>>.seeded(
    const [],
  );

  @visibleForTesting
  static const kTodosCollectionKey = '_todos_collection_key_';

  String? getValue(String key) => _plugin.getString(key);

  Future<void> setValue(String key, String value) =>
      _plugin.setString(key, value);

  void _init() {
    final todosJson = getValue(kTodosCollectionKey);
    if (todosJson != null) {
      final todos = List<Map<dynamic, dynamic>>.from(
        json.encode(todosJson) as List,
      ).map((e) => Todo.fromJson(Map<String, dynamic>.from(e))).toList();
      _todoStreamController.add(todos);
    } else {
      _todoStreamController.add(const []);
    }
  }

  @override
  Stream<List<Todo>> getTodos() {
    return _todoStreamController.asBroadcastStream();
  }

  @override
  Future<void> saveTodo(Todo todo) {
    final todos = [..._todoStreamController.value];
    final indexOfTodo = todos.indexWhere((e) => e.id == todo.id);
    if (indexOfTodo > 0) {
      todos[indexOfTodo] = todo;
    } else {
      todos.add(todo);
    }

    _todoStreamController.add(todos);
    return setValue(kTodosCollectionKey, json.encode(todos));
  }

  @override
  Future<void> deleteTodo(String id) {
    final todos = [..._todoStreamController.value];
    final indexOfTodo = todos.indexWhere((e) => e.id == id);
    if (indexOfTodo < 0) {
      throw TodoNotFoundException();
    } else {
      todos.removeAt(indexOfTodo);
      _todoStreamController.add(todos);
      return setValue(kTodosCollectionKey, json.encode(todos));
    }
  }

  @override
  Future<int> clearCompleted() async {
    final todos = _todoStreamController.value;
    final initalLength = todos.length;

    todos.removeWhere((e) => e.isCompleted == true);
    final completedTodosAmount = initalLength - todos.length;

    _todoStreamController.add(todos);
    setValue(kTodosCollectionKey, json.encode(todos));
    return completedTodosAmount;
  }

  @override
  Future<int> completeAll({required bool isCompleted}) async {
    final todos = [..._todoStreamController.value];
    final changedTodosAmount = todos
        .where((t) => t.isCompleted != isCompleted)
        .length;
    final newTodos = [
      for (final todo in todos) todo.copyWith(isCompleted: isCompleted),
    ];
    _todoStreamController.add(newTodos);
    await setValue(kTodosCollectionKey, json.encode(newTodos));
    return changedTodosAmount;
  }

  @override
  Future<void> close() {
    return _todoStreamController.close();
  }
}
