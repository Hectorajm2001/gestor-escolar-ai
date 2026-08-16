import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/grade_calculator.dart';
import '../models/grade_model.dart';

final gradesProvider = StateNotifierProvider<GradesNotifier, List<GradeModel>>((ref) {
  return GradesNotifier();
});

class GradesNotifier extends StateNotifier<List<GradeModel>> {
  GradesNotifier() : super([]) {
    loadGrades();
  }

  Future<void> loadGrades() async {
    final db = await AppDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query('grades', orderBy: 'date ASC');
    state = maps.map((m) => GradeModel.fromMap(m)).toList();
  }

  Future<GradeModel> addGrade({
    required String subjectId,
    required String periodOrRubro,
    required double score,
    double weightPercentage = 0.0,
    DateTime? date,
  }) async {
    final id = 'grd_${const Uuid().v4().substring(0, 8)}';
    final grade = GradeModel(
      id: id,
      subjectId: subjectId,
      periodOrRubro: periodOrRubro,
      score: score.clamp(0.0, 10.0),
      weightPercentage: weightPercentage,
      date: date ?? DateTime.now(),
    );

    final db = await AppDatabase.instance.database;
    await db.insert('grades', grade.toMap());
    state = [...state, grade];
    return grade;
  }

  Future<void> updateGrade(GradeModel updated) async {
    final db = await AppDatabase.instance.database;
    await db.update('grades', updated.toMap(), where: 'id = ?', whereArgs: [updated.id]);
    state = [
      for (final g in state)
        if (g.id == updated.id) updated else g
    ];
  }

  Future<void> deleteGrade(String id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('grades', where: 'id = ?', whereArgs: [id]);
    state = state.where((g) => g.id != id).toList();
  }

  List<GradeModel> getGradesForSubject(String subjectId) {
    return state.where((g) => g.subjectId == subjectId).toList();
  }

  double calculateSubjectAverage(String subjectId) {
    final subjectGrades = getGradesForSubject(subjectId);
    if (subjectGrades.isEmpty) return 0.0;

    // Si tienen pesos asignados mayores a 0
    final hasWeights = subjectGrades.any((g) => g.weightPercentage > 0);
    if (hasWeights) {
      final pairs = subjectGrades
          .map((g) => MapEntry(g.score, g.weightPercentage > 0 ? g.weightPercentage : (100.0 / subjectGrades.length)))
          .toList();
      return MexicanGradeCalculator.calculateWeightedAverage(pairs);
    } else {
      // Promedio aritmético simple
      final sum = subjectGrades.map((g) => g.score).reduce((a, b) => a + b);
      return MexicanGradeCalculator.roundGrade(sum / subjectGrades.length);
    }
  }

  double calculateOverallGPA() {
    final subjectIds = state.map((g) => g.subjectId).toSet().toList();
    if (subjectIds.isEmpty) return 0.0;

    double total = 0.0;
    for (final sid in subjectIds) {
      total += calculateSubjectAverage(sid);
    }
    return MexicanGradeCalculator.roundGrade(total / subjectIds.length);
  }

  SimulatorResult runSimulator({
    required String subjectId,
    double targetPassingGrade = 6.0,
    double remainingWeight = 30.0,
  }) {
    final subjectGrades = getGradesForSubject(subjectId);
    final pairs = subjectGrades.map((g) {
      final weight = g.weightPercentage > 0 ? g.weightPercentage : (70.0 / (subjectGrades.isNotEmpty ? subjectGrades.length : 1));
      return MapEntry(g.score, weight);
    }).toList();

    return MexicanGradeCalculator.simulateRequiredGrade(
      currentEvaluations: pairs,
      targetPassingGrade: targetPassingGrade,
      remainingWeight: remainingWeight,
    );
  }
}
