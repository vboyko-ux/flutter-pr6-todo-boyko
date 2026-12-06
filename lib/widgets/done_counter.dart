import 'package:flutter/material.dart';

import '../state/todo_scope.dart';

/// Лічильник у AppBar: «виконано N з M». Підписаний на сховище.
class DoneCounter extends StatelessWidget {
  const DoneCounter({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('build: DoneCounter');
    final store = TodoScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(
        child: Chip(
          avatar: const Icon(Icons.task_alt, size: 18),
          label: Text('виконано ${store.doneCount} з ${store.total}'),
        ),
      ),
    );
  }
}
