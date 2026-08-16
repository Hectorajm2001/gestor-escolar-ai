class GradeModel {
  final String id;
  final String subjectId;
  final String periodOrRubro;
  final double score; // 0.0 a 10.0
  final double weightPercentage; // 0 a 100%
  final DateTime date;

  GradeModel({
    required this.id,
    required this.subjectId,
    required this.periodOrRubro,
    required this.score,
    this.weightPercentage = 0.0,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'subjectId': subjectId,
        'periodOrRubro': periodOrRubro,
        'score': score,
        'weightPercentage': weightPercentage,
        'date': date.toIso8601String(),
      };

  factory GradeModel.fromMap(Map<String, dynamic> map) => GradeModel(
        id: map['id'],
        subjectId: map['subjectId'],
        periodOrRubro: map['periodOrRubro'],
        score: (map['score'] as num).toDouble(),
        weightPercentage: (map['weightPercentage'] as num?)?.toDouble() ?? 0.0,
        date: DateTime.parse(map['date']),
      );

  GradeModel copyWith({
    String? periodOrRubro,
    double? score,
    double? weightPercentage,
    DateTime? date,
  }) {
    return GradeModel(
      id: id,
      subjectId: subjectId,
      periodOrRubro: periodOrRubro ?? this.periodOrRubro,
      score: score ?? this.score,
      weightPercentage: weightPercentage ?? this.weightPercentage,
      date: date ?? this.date,
    );
  }
}
