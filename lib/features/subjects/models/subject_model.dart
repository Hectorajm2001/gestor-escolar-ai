import 'package:flutter/material.dart';

class SubjectModel {
  final String id;
  final String name;
  final String code;
  final String teacher;
  final String classroom;
  final int credits;
  final String colorHex;
  final String semester;

  SubjectModel({
    required this.id,
    required this.name,
    this.code = '',
    this.teacher = '',
    this.classroom = '',
    this.credits = 6,
    this.colorHex = '#1E3FE8',
    this.semester = 'Semestre Actual',
  });

  Color get color {
    final hex = colorHex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'code': code,
        'teacher': teacher,
        'classroom': classroom,
        'credits': credits,
        'colorHex': colorHex,
        'semester': semester,
      };

  factory SubjectModel.fromMap(Map<String, dynamic> map) => SubjectModel(
        id: map['id'],
        name: map['name'],
        code: map['code'] ?? '',
        teacher: map['teacher'] ?? '',
        classroom: map['classroom'] ?? '',
        credits: map['credits'] ?? 6,
        colorHex: map['colorHex'] ?? '#1E3FE8',
        semester: map['semester'] ?? 'Semestre Actual',
      );

  SubjectModel copyWith({
    String? name,
    String? code,
    String? teacher,
    String? classroom,
    int? credits,
    String? colorHex,
    String? semester,
  }) {
    return SubjectModel(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      teacher: teacher ?? this.teacher,
      classroom: classroom ?? this.classroom,
      credits: credits ?? this.credits,
      colorHex: colorHex ?? this.colorHex,
      semester: semester ?? this.semester,
    );
  }
}
