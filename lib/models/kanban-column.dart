// models/kanban_column.dart
import 'kanban-task.dart';

class KanbanColumn {
  final String name;
  final List<KanbanTask> tasks;

  KanbanColumn({
    required this.name,
    required this.tasks,
  });

  factory KanbanColumn.fromMap(Map<String, dynamic> data, String name) {
    final tasks = (data['tasks'] as List<dynamic>? ?? [])
        .map((task) => KanbanTask.fromMap(task as Map<String, dynamic>, name))
        .toList();

    return KanbanColumn(
      name: name,
      tasks: tasks,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tasks': tasks.map((task) => task.toMap()).toList(),
    };
  }
}