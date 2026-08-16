/// Utilidad de cálculo de calificaciones adaptada al Sistema Universitario Mexicano (0.0 - 10.0)
class MexicanGradeCalculator {
  /// Redondeo estándar universitario mexicano (a 1 decimal)
  static double roundGrade(double value) {
    return (value * 10).round() / 10.0;
  }

  /// Calcula el promedio ponderado de una lista de evaluaciones
  /// [grades]: Lista de pares (calificación [0.0 - 10.0], peso en porcentaje [0 - 100])
  static double calculateWeightedAverage(List<MapEntry<double, double>> grades) {
    if (grades.isEmpty) return 0.0;

    double totalWeighted = 0.0;
    double totalWeight = 0.0;

    for (final entry in grades) {
      totalWeighted += entry.key * (entry.value / 100.0);
      totalWeight += entry.value;
    }

    if (totalWeight == 0) return 0.0;
    // Si los pesos no suman 100%, normaliza con base en el peso acumulado
    final avg = (totalWeighted / (totalWeight / 100.0));
    return roundGrade(avg);
  }

  /// Algoritmo del Simulador "¿Qué necesito para aprobar?"
  ///
  /// [currentEvaluations]: Lista de evaluaciones ya obtenidas (calificación, peso%)
  /// [targetPassingGrade]: Calificación mínima para aprobar (ej. 6.0 o 7.0)
  /// [remainingWeight]: Peso porcentual de las evaluaciones pendientes (ej. 40%)
  ///
  /// Retorna un [SimulatorResult] con la nota requerida y el diagnóstico académico.
  static SimulatorResult simulateRequiredGrade({
    required List<MapEntry<double, double>> currentEvaluations,
    required double targetPassingGrade,
    required double remainingWeight,
  }) {
    if (remainingWeight <= 0) {
      final currentAvg = calculateWeightedAverage(currentEvaluations);
      final isPassing = currentAvg >= targetPassingGrade;
      return SimulatorResult(
        requiredGrade: 0.0,
        currentAverage: currentAvg,
        status: isPassing ? AcademicStatus.approved : AcademicStatus.failedNeedsExtra,
        message: isPassing
            ? '¡Materia aprobada con promedio de $currentAvg!'
            : 'Periodo regular concluido con $currentAvg. Requiere Examen Extraordinario.',
        isPossibleInRegular: isPassing,
      );
    }

    // Puntos ya acumulados
    double accumulatedPoints = 0.0;
    for (final entry in currentEvaluations) {
      accumulatedPoints += entry.key * (entry.value / 100.0);
    }

    // Puntos faltantes para la meta
    final pointsNeeded = targetPassingGrade - accumulatedPoints;

    // Nota requerida en el porcentaje restante
    final required = pointsNeeded / (remainingWeight / 100.0);
    final roundedRequired = roundGrade(required);

    if (roundedRequired <= 0.0) {
      return SimulatorResult(
        requiredGrade: 0.0,
        currentAverage: roundGrade(accumulatedPoints / ((100.0 - remainingWeight) / 100.0)),
        status: AcademicStatus.alreadyPassed,
        message: '¡Ya estás aprobado! Aunque saques 0.0 en lo restante, tu promedio supera $targetPassingGrade.',
        isPossibleInRegular: true,
      );
    } else if (roundedRequired <= 6.0) {
      return SimulatorResult(
        requiredGrade: roundedRequired,
        currentAverage: roundGrade(accumulatedPoints / ((100.0 - remainingWeight) / 100.0)),
        status: AcademicStatus.safe,
        message: 'Tranquilo: Solo necesitas sacar $roundedRequired en lo restante para aprobar.',
        isPossibleInRegular: true,
      );
    } else if (roundedRequired <= 8.5) {
      return SimulatorResult(
        requiredGrade: roundedRequired,
        currentAverage: roundGrade(accumulatedPoints / ((100.0 - remainingWeight) / 100.0)),
        status: AcademicStatus.moderateEffort,
        message: 'Exigente: Necesitas obtener $roundedRequired en las evaluaciones pendientes.',
        isPossibleInRegular: true,
      );
    } else if (roundedRequired <= 10.0) {
      return SimulatorResult(
        requiredGrade: roundedRequired,
        currentAverage: roundGrade(accumulatedPoints / ((100.0 - remainingWeight) / 100.0)),
        status: AcademicStatus.highRisk,
        message: '¡Zona de Alto Riesgo! Requiere $roundedRequired (casi perfecto) para salvar la materia en ordinario.',
        isPossibleInRegular: true,
      );
    } else {
      return SimulatorResult(
        requiredGrade: roundedRequired,
        currentAverage: roundGrade(accumulatedPoints / ((100.0 - remainingWeight) / 100.0)),
        status: AcademicStatus.failedNeedsExtra,
        message: 'Matemáticamente imposible en ordinario (requerirías $roundedRequired). Prepárate para Extraordinario/Título.',
        isPossibleInRegular: false,
      );
    }
  }
}

enum AcademicStatus {
  alreadyPassed,
  approved,
  safe,
  moderateEffort,
  highRisk,
  failedNeedsExtra,
}

class SimulatorResult {
  final double requiredGrade;
  final double currentAverage;
  final AcademicStatus status;
  final String message;
  final bool isPossibleInRegular;

  SimulatorResult({
    required this.requiredGrade,
    required this.currentAverage,
    required this.status,
    required this.message,
    required this.isPossibleInRegular,
  });
}
