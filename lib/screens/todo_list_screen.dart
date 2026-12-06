import 'package:flutter/material.dart';

import '../models/todo_filter.dart';
import '../widgets/done_counter.dart';
import '../widgets/filter_bar.dart';
import '../widgets/new_todo_form.dart';
import '../widgets/todo_list_view.dart';

/// Головний екран: форма нової справи, фільтр і список.
/// Обраний фільтр — ефемерний стан цього екрана (setState).
/// Сам екран на сховище НЕ підписаний: після зміни справ він не перебудовується,
/// перебудовуються лише [DoneCounter] і [TodoListView].
class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  TodoFilter _filter = TodoFilter.all;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: TodoListScreen');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мої справи'),
        actions: const [DoneCounter()],
      ),
      body: Column(
        children: [
          const NewTodoForm(),
          FilterBar(
            value: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const Divider(height: 1),
          Expanded(child: TodoListView(filter: _filter)),
        ],
      ),
    );
  }
}
