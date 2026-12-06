import 'package:flutter/material.dart';

import '../state/todo_scope.dart';

/// Поле нової справи. Введений текст і помилка — ефемерний стан (setState).
/// Сховище береться через [TodoScope.read] — без підписки, тож позначення
/// справ у списку цю форму не перебудовує.
class NewTodoForm extends StatefulWidget {
  const NewTodoForm({super.key});

  @override
  State<NewTodoForm> createState() => _NewTodoFormState();
}

class _NewTodoFormState extends State<NewTodoForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _titleFocus = FocusNode();
  bool _showDescription = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Введіть назву справи');
      return;
    }
    TodoScope.read(context).add(title, _description.text);
    _title.clear();
    _description.clear();
    setState(() {
      _error = null;
      _showDescription = false;
    });
    _titleFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    debugPrint('build: NewTodoForm');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _title,
                  focusNode: _titleFocus,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    labelText: 'Нова справа',
                    border: const OutlineInputBorder(),
                    errorText: _error,
                    suffixIcon: IconButton(
                      tooltip: _showDescription ? 'Сховати опис' : 'Додати опис',
                      icon: Icon(_showDescription
                          ? Icons.expand_less
                          : Icons.notes_outlined),
                      onPressed: () =>
                          setState(() => _showDescription = !_showDescription),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: FilledButton(
                  onPressed: _submit,
                  child: const Text('Додати'),
                ),
              ),
            ],
          ),
          if (_showDescription) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Опис (необов\'язково)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
