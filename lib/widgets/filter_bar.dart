import 'package:flutter/material.dart';

import '../models/todo_filter.dart';

/// Перемикач фільтра «Усі / Активні / Виконані».
class FilterBar extends StatelessWidget {
  const FilterBar({super.key, required this.value, required this.onChanged});

  final TodoFilter value;
  final ValueChanged<TodoFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: FilterBar');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<TodoFilter>(
        segments: [
          for (final f in TodoFilter.values)
            ButtonSegment(value: f, label: Text(f.label)),
        ],
        selected: {value},
        showSelectedIcon: false,
        onSelectionChanged: (s) => onChanged(s.first),
      ),
    );
  }
}
