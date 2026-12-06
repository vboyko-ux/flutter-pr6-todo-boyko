import 'package:flutter/material.dart';

import '../models/todo.dart';
import '../state/todo_scope.dart';

/// Редагування справи. Текст у полях — ефемерний стан цього екрана.
/// Збереження йде прямо в сховище ([TodoScope.read]) — список оновлюється сам.
class EditTodoScreen extends StatefulWidget {
  const EditTodoScreen({super.key, required this.todo});

  final Todo todo;

  @override
  State<EditTodoScreen> createState() => _EditTodoScreenState();
}

class _EditTodoScreenState extends State<EditTodoScreen> {
  late final TextEditingController _title =
      TextEditingController(text: widget.todo.title);
  late final TextEditingController _description =
      TextEditingController(text: widget.todo.description);
  late bool _done = widget.todo.done;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Назва не може бути порожньою');
      return;
    }
    TodoScope.read(context).update(widget.todo.copyWith(
      title: title,
      description: _description.text.trim(),
      done: _done,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: EditTodoScreen');
    return Scaffold(
      appBar: AppBar(title: const Text('Редагування справи')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: 'Назва',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            minLines: 3,
            maxLines: 6,
            decoration: const InputDecoration(
              labelText: 'Опис (необов\'язково)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            title: const Text('Виконано'),
            value: _done,
            onChanged: (v) => setState(() => _done = v),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Зберегти'),
          ),
        ],
      ),
    );
  }
}
