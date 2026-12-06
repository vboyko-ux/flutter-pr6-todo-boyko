import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:todo_boyko/main.dart';
import 'package:todo_boyko/models/todo.dart';
import 'package:todo_boyko/models/todo_filter.dart';

Future<void> addTodo(WidgetTester tester, String title) async {
  await tester.enterText(find.widgetWithText(TextField, 'Нова справа'), title);
  await tester.tap(find.widgetWithText(FilledButton, 'Додати'));
  await tester.pumpAndSettle();
}

void main() {
  group('Todo (модель)', () {
    test('copyWith змінює лише передані поля', () {
      const t = Todo(id: 1, title: 'Купити хліб');
      final u = t.copyWith(done: true);
      expect(u.done, isTrue);
      expect(u.title, 'Купити хліб');
      expect(u.id, 1);
      expect(t.done, isFalse, reason: 'оригінал незмінний');
    });

    test('фільтри відбирають правильні справи', () {
      const list = [
        Todo(id: 1, title: 'a'),
        Todo(id: 2, title: 'b', done: true),
      ];
      expect(TodoFilter.all.apply(list).length, 2);
      expect(TodoFilter.active.apply(list).single.id, 1);
      expect(TodoFilter.done.apply(list).single.id, 2);
    });
  });

  group('Екран списку', () {
    testWidgets('порожня назва — помилка, справа не додається', (tester) async {
      await tester.pumpWidget(const TodoApp());
      await tester.tap(find.widgetWithText(FilledButton, 'Додати'));
      await tester.pump();
      expect(find.text('Введіть назву справи'), findsOneWidget);
      expect(find.text('виконано 0 з 0'), findsOneWidget);
    });

    testWidgets('додавання і позначення змінюють лічильник', (tester) async {
      await tester.pumpWidget(const TodoApp());
      await addTodo(tester, 'Здати ПР6');
      await addTodo(tester, 'Підготуватися до тесту');
      expect(find.text('виконано 0 з 2'), findsOneWidget);

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      expect(find.text('виконано 1 з 2'), findsOneWidget);
    });

    testWidgets('фільтр «Активні» ховає виконані', (tester) async {
      await tester.pumpWidget(const TodoApp());
      await addTodo(tester, 'Перша');
      await addTodo(tester, 'Друга');
      await tester.tap(find.byType(Checkbox).first); // «Друга» — новіша, зверху
      await tester.pumpAndSettle();

      await tester.tap(find.text('Активні'));
      await tester.pumpAndSettle();
      expect(find.text('Перша'), findsOneWidget);
      expect(find.text('Друга'), findsNothing);

      await tester.tap(find.text('Виконані'));
      await tester.pumpAndSettle();
      expect(find.text('Друга'), findsOneWidget);
      expect(find.text('Перша'), findsNothing);
    });

    testWidgets('свайп видаляє, «Скасувати» повертає', (tester) async {
      await tester.pumpWidget(const TodoApp());
      await addTodo(tester, 'Тимчасова');
      await tester.drag(find.text('Тимчасова'), const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(find.text('Тимчасова'), findsNothing);
      expect(find.text('виконано 0 з 0'), findsOneWidget);

      await tester.tap(find.text('Скасувати'));
      await tester.pumpAndSettle();
      expect(find.text('Тимчасова'), findsOneWidget);
      expect(find.text('виконано 0 з 1'), findsOneWidget);
    });

    testWidgets('редагування одразу видно в списку', (tester) async {
      await tester.pumpWidget(const TodoApp());
      await addTodo(tester, 'Стара назва');
      await tester.tap(find.text('Стара назва'));
      await tester.pumpAndSettle();
      expect(find.text('Редагування справи'), findsOneWidget);

      await tester.enterText(
          find.widgetWithText(TextField, 'Стара назва'), 'Нова назва');
      await tester.tap(find.text('Виконано'));
      await tester.tap(find.text('Зберегти'));
      await tester.pumpAndSettle();

      expect(find.text('Нова назва'), findsOneWidget);
      expect(find.text('Стара назва'), findsNothing);
      expect(find.text('виконано 1 з 1'), findsOneWidget);
    });
  });
}
