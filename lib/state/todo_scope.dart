import 'package:flutter/widgets.dart';

import 'todo_store.dart';

/// Надає [TodoStore] усьому дереву без передавання через конструктори.
///
/// * [of] — підписує віджет: він перебудується після notifyListeners();
/// * [read] — лише бере сховище (для колбеків), без підписки.
class TodoScope extends InheritedNotifier<TodoStore> {
  const TodoScope({
    super.key,
    required TodoStore store,
    required super.child,
  }) : super(notifier: store);

  static TodoStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TodoScope>();
    assert(scope != null, 'TodoScope не знайдено вище в дереві');
    return scope!.notifier!;
  }

  static TodoStore read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<TodoScope>();
    assert(scope != null, 'TodoScope не знайдено вище в дереві');
    return scope!.notifier!;
  }
}
