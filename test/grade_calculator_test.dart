import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_escolar/core/utils/grade_calculator.dart';

void main() {
  group('MexicanGradeCalculator Tests', () {
    test('Calcula promedio ponderado exacto con escala 0.0 - 10.0', () {
      // 1er Parcial: 8.0 (30%), 2do Parcial: 9.0 (30%), 3er Parcial: 7.0 (40%)
      // Esperado: 8.0 * 0.3 + 9.0 * 0.3 + 7.0 * 0.4 = 2.4 + 2.7 + 2.8 = 7.9
      final grades = [
        const MapEntry(8.0, 30.0),
        const MapEntry(9.0, 30.0),
        const MapEntry(7.0, 40.0),
      ];

      final average = MexicanGradeCalculator.calculateWeightedAverage(grades);
      expect(average, equals(7.9));
    });

    test('Simulador: Diagnostica aprobación alcanzable con nota moderada', () {
      // Parcial 1: 7.0 (30%), Parcial 2: 6.0 (30%) -> Puntos acumulados: 2.1 + 1.8 = 3.9
      // Meta: 6.0 | Restante: 40%
      // Puntos necesarios: 6.0 - 3.9 = 2.1
      // Nota requerida: 2.1 / 0.4 = 5.25 -> redondeado 5.3
      final current = [
        const MapEntry(7.0, 30.0),
        const MapEntry(6.0, 30.0),
      ];

      final result = MexicanGradeCalculator.simulateRequiredGrade(
        currentEvaluations: current,
        targetPassingGrade: 6.0,
        remainingWeight: 40.0,
      );

      expect(result.requiredGrade, equals(5.3));
      expect(result.isPossibleInRegular, isTrue);
      expect(result.status, equals(AcademicStatus.safe));
    });

    test('Simulador: Alerta zona de alto riesgo cuando se requiere > 8.5', () {
      // Parcial 1: 4.0 (30%), Parcial 2: 5.0 (30%) -> Puntos: 1.2 + 1.5 = 2.7
      // Meta: 6.0 | Restante: 35%
      // Puntos necesarios: 6.0 - 2.7 = 3.3
      // Nota requerida: 3.3 / 0.35 = 9.42 -> 9.4
      final current = [
        const MapEntry(4.0, 30.0),
        const MapEntry(5.0, 30.0),
      ];

      final result = MexicanGradeCalculator.simulateRequiredGrade(
        currentEvaluations: current,
        targetPassingGrade: 6.0,
        remainingWeight: 35.0,
      );

      expect(result.requiredGrade, equals(9.4));
      expect(result.isPossibleInRegular, isTrue);
      expect(result.status, equals(AcademicStatus.highRisk));
    });

    test('Simulador: Diagnostica necesidad obligatoria de Examen Extraordinario cuando es > 10.0', () {
      // Parcial 1: 2.0 (35%), Parcial 2: 1.0 (35%) -> Puntos: 0.7 + 0.35 = 1.05
      // Meta: 6.0 | Restante: 30%
      // Puntos necesarios: 6.0 - 1.05 = 4.95
      // Nota requerida: 4.95 / 0.30 = 16.5 (> 10.0)
      final current = [
        const MapEntry(2.0, 35.0),
        const MapEntry(1.0, 35.0),
      ];

      final result = MexicanGradeCalculator.simulateRequiredGrade(
        currentEvaluations: current,
        targetPassingGrade: 6.0,
        remainingWeight: 30.0,
      );

      expect(result.isPossibleInRegular, isFalse);
      expect(result.status, equals(AcademicStatus.failedNeedsExtra));
    });
  });
}
