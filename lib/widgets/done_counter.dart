import 'package:flutter/material.dart';

/// Лічильник у AppBar: «виконано N з M».
class DoneCounter extends StatelessWidget {
  const DoneCounter({super.key, required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    debugPrint('build: DoneCounter');
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Center(
        child: Chip(
          avatar: const Icon(Icons.task_alt, size: 18),
          label: Text('виконано $done з $total'),
        ),
      ),
    );
  }
}
