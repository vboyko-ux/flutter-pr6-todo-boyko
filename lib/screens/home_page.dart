import 'package:flutter/material.dart';

import '../models/todo.dart';
import 'todo_list_screen.dart';

/// Етап 1: спільний стан (перелік справ) піднято до спільного предка.
/// Дані йдуть униз конструкторами, зміни — вгору колбеками й setState.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Todo> _todos = [];
  int _nextId = 1;

  void _add(String title, String description) {
    setState(() {
      _todos.insert(
        0,
        Todo(id: _nextId++, title: title.trim(), description: description.trim()),
      );
    });
  }

  void _toggle(int id) {
    setState(() {
      final i = _todos.indexWhere((t) => t.id == id);
      if (i != -1) _todos[i] = _todos[i].copyWith(done: !_todos[i].done);
    });
  }

  void _update(Todo todo) {
    setState(() {
      final i = _todos.indexWhere((t) => t.id == todo.id);
      if (i != -1) _todos[i] = todo;
    });
  }

  int _remove(int id) {
    final i = _todos.indexWhere((t) => t.id == id);
    if (i != -1) setState(() => _todos.removeAt(i));
    return i;
  }

  void _restore(Todo todo, int index) {
    setState(() => _todos.insert(index.clamp(0, _todos.length), todo));
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: HomePage');
    return TodoListScreen(
      todos: List.unmodifiable(_todos),
      onAdd: _add,
      onToggle: _toggle,
      onUpdate: _update,
      onRemove: _remove,
      onRestore: _restore,
    );
  }
}
