import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../models/subject_model.dart';

final subjectsProvider = StateNotifierProvider<SubjectsNotifier, List<SubjectModel>>((ref) {
  return SubjectsNotifier();
});

class SubjectsNotifier extends StateNotifier<List<SubjectModel>> {
  SubjectsNotifier() : super([]) {
    loadSubjects();
  }

  Future<void> loadSubjects() async {
    final db = await AppDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('subjects');
    state = maps.map((m) => SubjectModel.fromMap(m)).toList();
  }

  Future<SubjectModel> addSubject({
    required String name,
    String code = '',
    String teacher = '',
    String classroom = '',
    int credits = 6,
    String colorHex = '#1E3FE8',
    String semester = 'Ago-Dic 2026',
  }) async {
    final id = 'sub_${const Uuid().v4().substring(0, 8)}';
    final subject = SubjectModel(
      id: id,
      name: name,
      code: code,
      teacher: teacher,
      classroom: classroom,
      credits: credits,
      colorHex: colorHex,
      semester: semester,
    );

    final db = await AppDatabase.instance.database;
    await db.insert('subjects', subject.toMap());
    state = [...state, subject];
    return subject;
  }

  Future<void> updateSubject(SubjectModel updated) async {
    final db = await AppDatabase.instance.database;
    await db.update(
      'subjects',
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
    state = [
      for (final s in state)
        if (s.id == updated.id) updated else s
    ];
  }

  Future<void> deleteSubject(String id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('subjects', where: 'id = ?', whereArgs: [id]);
    state = state.where((s) => s.id != id).toList();
  }

  SubjectModel? getSubjectById(String id) {
    try {
      return state.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  SubjectModel? findByName(String query) {
    final lower = query.toLowerCase().trim();
    for (final s in state) {
      if (s.name.toLowerCase().contains(lower) || s.code.toLowerCase().contains(lower)) {
        return s;
      }
    }
    return null;
  }
}
