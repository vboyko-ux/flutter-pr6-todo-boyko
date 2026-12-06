import 'package:flutter/material.dart';

import 'screens/todo_list_screen.dart';
import 'state/todo_scope.dart';
import 'state/todo_store.dart';

void main() => runApp(const TodoApp());

/// Корінь: створює [TodoStore] один раз і звільняє його в dispose().
/// [TodoScope] стоїть над MaterialApp, тож сховище бачать усі маршрути.
class TodoApp extends StatefulWidget {
  const TodoApp({super.key});

  @override
  State<TodoApp> createState() => _TodoAppState();
}

class _TodoAppState extends State<TodoApp> {
  final TodoStore _store = TodoStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TodoScope(
      store: _store,
      child: MaterialApp(
        title: 'Справи — Бойко',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF2E7D6B),
          useMaterial3: true,
        ),
        home: const TodoListScreen(),
      ),
    );
  }
}
