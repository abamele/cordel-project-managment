import 'package:cordelprojectmanagement/models/role.dart';
import 'package:cordelprojectmanagement/models/users.dart';

class KanbanTask {
  final String id;
  final String taskTitle;
  final String projectName;
  final String persAppoint;
  final String? taskStartDate;
  final String? taskEndDate;
  final String comment;
  final String column;

  KanbanTask({
    required this.id,
    required this.taskTitle,
    required this.projectName,
    required this.persAppoint,
    required this.taskStartDate,
    required this.taskEndDate,
    required this.comment,
    required this.column,
  });

  // copyWith to create modified copies (used when moving column)
  KanbanTask copyWith({
    String? id,
    String? taskTitle,
    String? projectName,
    String? persAppoint,
    String? taskStartDate,
    String? taskEndDate,
    String? comment,
    String? column,
  }) {
    return KanbanTask(
      id: id ?? this.id,
      taskTitle: taskTitle ?? this.taskTitle,
      projectName: projectName ?? this.projectName,
      persAppoint: persAppoint ?? this.persAppoint,
      taskStartDate: taskStartDate ?? this.taskStartDate,
      taskEndDate: taskEndDate ?? this.taskEndDate,
      comment: comment ?? this.comment,
      column: column ?? this.column,
    );
  }

  // Robust fromMap (avoid using 0 for String fields)
  factory KanbanTask.fromMap(Map<String, dynamic> map, String column) {
    dynamic start = map['taskStartDate'];
    dynamic end = map['taskEndDate'];

    String? startStr = start == null ? null : (start is String ? start : start.toString());
    String? endStr = end == null ? null : (end is String ? end : end.toString());

    return KanbanTask(
      id: (map['id'] ?? '').toString(),
      taskTitle: (map['taskTitle'] ?? '').toString(),
      projectName: (map['projectName'] ?? '').toString(),
      persAppoint: (map['persAppoint'] ?? '').toString(),
      taskStartDate: startStr,
      taskEndDate: endStr,
      comment: (map['comment'] ?? '').toString(),
      column: column,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskTitle': taskTitle,
      'projectName': projectName,
      'persAppoint': persAppoint,
      'taskStartDate': taskStartDate,
      'taskEndDate': taskEndDate,
      'comment': comment,
      'column': column,
    };
  }

  static bool canUserPerformAction(Users? user, Perm requiredPermission) {
    if (user == null) return false;
    final permissions = effectivePerms(user);
    final offerPermissions = permissions[Module.tasks] ?? {};
    return offerPermissions.contains(requiredPermission);
  }
}
