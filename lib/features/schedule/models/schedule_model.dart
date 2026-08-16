import 'package:flutter/material.dart';

class ScheduleBlockModel {
  final String id;
  final String subjectId;
  final int dayOfWeek; // 1 = Lunes, 5 = Viernes, 6 = Sabado
  final String startHour; // '07:00'
  final String endHour; // '08:30'
  final String classroom;

  ScheduleBlockModel({
    required this.id,
    required this.subjectId,
    required this.dayOfWeek,
    required this.startHour,
    required this.endHour,
    this.classroom = '',
  });

  String get dayName {
    switch (dayOfWeek) {
      case 1:
        return 'Lunes';
      case 2:
        return 'Martes';
      case 3:
        return 'Miércoles';
      case 4:
        return 'Jueves';
      case 5:
        return 'Viernes';
      case 6:
        return 'Sábado';
      default:
        return 'Día $dayOfWeek';
    }
  }

  TimeOfDay get startTime {
    final parts = startHour.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  TimeOfDay get endTime {
    final parts = endHour.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'subjectId': subjectId,
        'dayOfWeek': dayOfWeek,
        'startHour': startHour,
        'endHour': endHour,
        'classroom': classroom,
      };

  factory ScheduleBlockModel.fromMap(Map<String, dynamic> map) => ScheduleBlockModel(
        id: map['id'],
        subjectId: map['subjectId'],
        dayOfWeek: map['dayOfWeek'],
        startHour: map['startHour'],
        endHour: map['endHour'],
        classroom: map['classroom'] ?? '',
      );

  ScheduleBlockModel copyWith({
    String? subjectId,
    int? dayOfWeek,
    String? startHour,
    String? endHour,
    String? classroom,
  }) {
    return ScheduleBlockModel(
      id: id,
      subjectId: subjectId ?? this.subjectId,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      classroom: classroom ?? this.classroom,
    );
  }
}
