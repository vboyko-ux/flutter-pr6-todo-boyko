import 'package:flutter/foundation.dart';

import '../models/todo.dart';

/// Етап 2: стан застосунку (перелік справ) у ChangeNotifier.
/// Методи моделі за ТЗ: add, toggle, update, remove, restore.
class TodoStore extends ChangeNotifier {
  TodoStore([List<Todo> initial = const []]) : _todos = [...initial] {
    for (final t in initial) {
      if (t.id >= _nextId) _nextId = t.id + 1;
    }
  }

  final List<Todo> _todos;
  int _nextId = 1;

  List<Todo> get todos => List.unmodifiable(_todos);
  int get total => _todos.length;
  int get doneCount => _todos.where((t) => t.done).length;

  /// Додає справу на початок списку. Порожня назва — [ArgumentError].
  Todo add(String title, [String description = '']) {
    final clean = title.trim();
    if (clean.isEmpty) throw ArgumentError.value(title, 'title', 'порожня назва');
    final todo = Todo(id: _nextId++, title: clean, description: description.trim());
    _todos.insert(0, todo);
    notifyListeners();
    return todo;
  }

  void toggle(int id) {
    final i = _indexOf(id);
    if (i == -1) return;
    _todos[i] = _todos[i].copyWith(done: !_todos[i].done);
    notifyListeners();
  }

  void update(Todo todo) {
    final i = _indexOf(todo.id);
    if (i == -1 || _todos[i] == todo) return;
    _todos[i] = todo;
    notifyListeners();
  }

  /// Видаляє справу й повертає її позицію — для [restore] після «Скасувати».
  int remove(int id) {
    final i = _indexOf(id);
    if (i == -1) return -1;
    _todos.removeAt(i);
    notifyListeners();
    return i;
  }

  void restore(Todo todo, int index) {
    if (_indexOf(todo.id) != -1) return;
    _todos.insert(index.clamp(0, _todos.length), todo);
    notifyListeners();
  }

  int _indexOf(int id) => _todos.indexWhere((t) => t.id == id);
}
