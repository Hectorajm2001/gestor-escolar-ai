import 'dart:convert';

class SubtaskItem {
  final String title;
  bool done;

  SubtaskItem({required this.title, this.done = false});

  Map<String, dynamic> toMap() => {'title': title, 'done': done};
  factory SubtaskItem.fromMap(Map<String, dynamic> map) =>
      SubtaskItem(title: map['title'] ?? '', done: map['done'] ?? false);
}

class TaskModel {
  final String id;
  final String? subjectId;
  final String title;
  final String description;
  final DateTime dueDate;
  final String priority; // 'alta', 'media', 'baja'
  final String status; // 'todo', 'in_progress', 'done'
  final List<SubtaskItem> subtasks;

  TaskModel({
    required this.id,
    this.subjectId,
    required this.title,
    this.description = '',
    required this.dueDate,
    this.priority = 'media',
    this.status = 'todo',
    this.subtasks = const [],
  });

  double get progress {
    if (subtasks.isEmpty) return status == 'done' ? 1.0 : (status == 'in_progress' ? 0.5 : 0.0);
    final completed = subtasks.where((s) => s.done).length;
    return completed / subtasks.length;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'description': description,
        'dueDate': dueDate.toIso8601String(),
        'priority': priority,
        'status': status,
        'subtasksJson': jsonEncode(subtasks.map((s) => s.toMap()).toList()),
      };

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    List<SubtaskItem> subs = [];
    if (map['subtasksJson'] != null && map['subtasksJson'].toString().isNotEmpty) {
      try {
        final List decoded = jsonDecode(map['subtasksJson']);
        subs = decoded.map((s) => SubtaskItem.fromMap(s)).toList();
      } catch (_) {}
    }

    return TaskModel(
      id: map['id'],
      subjectId: map['subjectId'],
      title: map['title'],
      description: map['description'] ?? '',
      dueDate: DateTime.parse(map['dueDate']),
      priority: map['priority'] ?? 'media',
      status: map['status'] ?? 'todo',
      subtasks: subs,
    );
  }

  TaskModel copyWith({
    String? subjectId,
    String? title,
    String? description,
    DateTime? dueDate,
    String? priority,
    String? status,
    List<SubtaskItem>? subtasks,
  }) {
    return TaskModel(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      subtasks: subtasks ?? this.subtasks,
    );
  }
}
