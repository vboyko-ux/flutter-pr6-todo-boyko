import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../models/todo_filter.dart';
import '../widgets/done_counter.dart';
import '../widgets/filter_bar.dart';
import '../widgets/new_todo_form.dart';
import '../widgets/todo_tile.dart';
import 'edit_todo_screen.dart';

/// Головний екран: форма нової справи, фільтр і список.
/// Обраний фільтр — ефемерний стан цього екрана (setState).
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({
    super.key,
    required this.todos,
    required this.onAdd,
    required this.onToggle,
    required this.onUpdate,
    required this.onRemove,
    required this.onRestore,
  });

  final List<Todo> todos;
  final void Function(String title, String description) onAdd;
  final ValueChanged<int> onToggle;
  final ValueChanged<Todo> onUpdate;
  final int Function(int id) onRemove;
  final void Function(Todo todo, int index) onRestore;

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  TodoFilter _filter = TodoFilter.all;

  void _removeWithUndo(Todo todo) {
    final index = widget.onRemove(todo.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Видалено: «${todo.title}»'),
        action: SnackBarAction(
          label: 'Скасувати',
          onPressed: () => widget.onRestore(todo, index),
        ),
      ),
    );
  }

  void _openEditor(Todo todo) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditTodoScreen(todo: todo, onSave: widget.onUpdate),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoListScreen');
    final todos = widget.todos;
    final visible = _filter.apply(todos);
    final doneCount = todos.where((t) => t.done).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої справи'),
        actions: [DoneCounter(done: doneCount, total: todos.length)],
      ),
      body: Column(
        children: [
          NewTodoForm(onAdd: widget.onAdd),
          FilterBar(
            value: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const Divider(height: 1),
          Expanded(
            child: visible.isEmpty
                ? _EmptyHint(filter: _filter, hasAny: todos.isNotEmpty)
                : ListView.builder(
                    itemCount: visible.length,
                    itemBuilder: (context, i) {
                      final todo = visible[i];
                      return TodoTile(
                        key: ValueKey(todo.id),
                        todo: todo,
                        onToggle: () => widget.onToggle(todo.id),
                        onDismissed: () => _removeWithUndo(todo),
                        onTap: () => _openEditor(todo),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.filter, required this.hasAny});

  final TodoFilter filter;
  final bool hasAny;

  @override
  Widget build(BuildContext context) {
    final text = !hasAny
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
}
