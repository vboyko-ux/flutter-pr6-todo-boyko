import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../models/todo_filter.dart';
import '../screens/edit_todo_screen.dart';
import '../state/todo_scope.dart';
import 'todo_tile.dart';

/// Список справ з урахуванням фільтра. Підписаний на сховище через [TodoScope.of].
class TodoListView extends StatelessWidget {
  const TodoListView({super.key, required this.filter});

  final TodoFilter filter;

  void _removeWithUndo(BuildContext context, Todo todo) {
    final store = TodoScope.read(context);
    final index = store.remove(todo.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Видалено: «${todo.title}»'),
        action: SnackBarAction(
          label: 'Скасувати',
          onPressed: () => store.restore(todo, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoListView');
    final store = TodoScope.of(context);
    final todos = store.todos;
    final visible = filter.apply(todos);

    if (visible.isEmpty) {
      final text = todos.isEmpty
          ? 'Справ поки немає.\nДодайте першу вгорі.'
          : 'У фільтрі «${filter.label}» нічого немає.';
      return Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return ListView.builder(
      itemCount: visible.length,
      itemBuilder: (context, i) {
        final todo = visible[i];
        return TodoTile(
          key: ValueKey(todo.id),
          todo: todo,
          onToggle: () => store.toggle(todo.id),
          onDismissed: () => _removeWithUndo(context, todo),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => EditTodoScreen(todo: todo),
            ),
          ),
        );
      },
    );
  }
}
