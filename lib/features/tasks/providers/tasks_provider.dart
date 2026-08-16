import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../models/task_model.dart';

final tasksProvider = StateNotifierProvider<TasksNotifier, List<TaskModel>>((ref) {
  return TasksNotifier();
});

class TasksNotifier extends StateNotifier<List<TaskModel>> {
  TasksNotifier() : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final db = await AppDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('tasks', orderBy: 'dueDate ASC');
    state = maps.map((m) => TaskModel.fromMap(m)).toList();
  }

  Future<TaskModel> addTask({
    String? subjectId,
    required String title,
    String description = '',
    required DateTime dueDate,
    String priority = 'media',
    String status = 'todo',
    List<SubtaskItem> subtasks = const [],
  }) async {
    final id = 'tsk_${const Uuid().v4().substring(0, 8)}';
    final task = TaskModel(
      id: id,
      subjectId: subjectId,
      title: title,
      description: description,
      dueDate: dueDate,
      priority: priority,
      status: status,
      subtasks: subtasks,
    );

    final db = await AppDatabase.instance.database;
    await db.insert('tasks', task.toMap());
    state = [...state, task]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return task;
  }

  Future<void> updateTaskStatus(String id, String newStatus) async {
    final task = state.firstWhere((t) => t.id == id);
    final updated = task.copyWith(status: newStatus);

    final db = await AppDatabase.instance.database;
    await db.update('tasks', updated.toMap(), where: 'id = ?', whereArgs: [id]);

    state = [
      for (final t in state)
        if (t.id == id) updated else t
    ];
  }

  Future<void> updateTask(TaskModel updated) async {
    final db = await AppDatabase.instance.database;
    await db.update('tasks', updated.toMap(), where: 'id = ?', whereArgs: [updated.id]);

    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t
    ]..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  Future<void> deleteTask(String id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    state = state.where((t) => t.id != id).toList();
  }

  void reorderTasksByCriteria(String criteria) {
    final list = List<TaskModel>.from(state);
    if (criteria == 'fecha_limite') {
      list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    } else if (criteria == 'prioridad_y_peso') {
      const priorityOrder = {'alta': 1, 'media': 2, 'baja': 3};
      list.sort((a, b) {
        final pa = priorityOrder[a.priority] ?? 2;
        final pb = priorityOrder[b.priority] ?? 2;
        return pa.compareTo(pb);
      });
    }
    state = list;
  }
}
