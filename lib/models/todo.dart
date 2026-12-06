import 'package:flutter/foundation.dart';

/// Одна справа. Незмінний клас: будь-яка зміна створює новий об'єкт через [copyWith].
@immutable
class Todo {
  const Todo({
    required this.id,
    required this.title,
    this.description = '',
    this.done = false,
  });

  final int id;
  final String title;
  final String description;
  final bool done;

  bool get hasDescription => description.trim().isNotEmpty;

  Todo copyWith({String? title, String? description, bool? done}) {
    return Todo(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      done: done ?? this.done,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Todo &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, title, description, done);

  @override
  String toString() => 'Todo($id, "$title", done: $done)';
}
