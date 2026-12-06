import 'todo.dart';

/// Фільтр списку: «Усі / Активні / Виконані».
enum TodoFilter {
  all('Усі'),
  active('Активні'),
  done('Виконані');

  const TodoFilter(this.label);

  final String label;

  bool matches(Todo todo) => switch (this) {
        TodoFilter.all => true,
        TodoFilter.active => !todo.done,
        TodoFilter.done => todo.done,
      };

  List<Todo> apply(List<Todo> todos) => todos.where(matches).toList();
}
