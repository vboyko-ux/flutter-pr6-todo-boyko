import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_boyko/main.dart';
import 'package:todo_boyko/state/todo_store.dart';

void main() {
  group('TodoStore', () {
    test('add / toggle / update / remove / restore і сповіщення', () {
      final store = TodoStore();
      var notified = 0;
      store.addListener(() => notified++);

      final a = store.add('  Перша  ', 'опис');
      final b = store.add('Друга');
      expect(store.todos.map((t) => t.title), ['Друга', 'Перша']);
      expect(a.title, 'Перша', reason: 'пробіли обрізано');

      store.toggle(a.id);
      expect(store.doneCount, 1);

      store.update(b.copyWith(title: 'Друга (змінена)'));
      expect(store.todos.first.title, 'Друга (змінена)');

      final index = store.remove(a.id);
      expect(store.total, 1);
      store.restore(store.todos.isEmpty ? a : a.copyWith(done: true), index);
      expect(store.total, 2);
      expect(store.todos[index].id, a.id, reason: 'повернуто на те саме місце');

      expect(notified, 6);
      store.dispose();
    });

    test('порожня назва — помилка', () {
      final store = TodoStore();
      expect(() => store.add('   '), throwsArgumentError);
      expect(store.total, 0);
      store.dispose();
    });
  });

  testWidgets('позначення справи не перебудовує форму нової справи',
      (tester) async {
    final builds = <String>[];
    final original = debugPrint;
    debugPrint = (String? m, {int? wrapWidth}) {
      if (m != null && m.startsWith('build:')) builds.add(m);
    };
    try {
      await tester.pumpWidget(const TodoApp());
      await tester.enterText(
          find.widgetWithText(TextField, 'Нова справа'), 'X');
      await tester.tap(find.widgetWithText(FilledButton, 'Додати'));
      await tester.pumpAndSettle();

      builds.clear();
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
    } finally {
      debugPrint = original; // фреймворк вимагає повернути до кінця тесту
    }

    expect(builds, contains('build: DoneCounter'));
    expect(builds, contains('build: TodoListView'));
    expect(builds, isNot(contains('build: NewTodoForm')));
    expect(builds, isNot(contains('build: TodoListScreen')));
  });
}
