import 'package:flutter/material.dart';

class ParsedSubjectSchedule {
  final String subjectName;
  final String? code;
  final String? teacher;
  final String? classroom;
  final int credits;
  final List<ParsedScheduleBlock> blocks;

  ParsedSubjectSchedule({
    required this.subjectName,
    this.code,
    this.teacher,
    this.classroom,
    this.credits = 6,
    this.blocks = const [],
  });

  Map<String, dynamic> toJson() => {
        'subjectName': subjectName,
        'code': code,
        'teacher': teacher,
        'classroom': classroom,
        'credits': credits,
        'blocks': blocks.map((b) => b.toJson()).toList(),
      };
}

class ParsedScheduleBlock {
  final int dayOfWeek; // 1 = Lunes, 2 = Martes, 3 = Miercoles, 4 = Jueves, 5 = Viernes, 6 = Sabado
  final String startHour; // '07:00'
  final String endHour; // '08:30'
  final String classroom;

  ParsedScheduleBlock({
    required this.dayOfWeek,
    required this.startHour,
    required this.endHour,
    this.classroom = '',
  });

  Map<String, dynamic> toJson() => {
        'dayOfWeek': dayOfWeek,
        'startHour': startHour,
        'endHour': endHour,
        'classroom': classroom,
      };
}

/// Parser inteligente para texto y output OCR de horarios universitarios mexicanos
class ScheduleParser {
  static final RegExp _timeRangeRegex = RegExp(
    r'(\d{1,2}(?::\d{2})?)\s*(?:-|a|a las)\s*(\d{1,2}(?::\d{2})?)',
    caseSensitive: false,
  );

  static final Map<String, int> _dayMap = {
    'lunes': 1,
    'lun': 1,
    'l': 1,
    'martes': 2,
    'mar': 2,
    'ma': 2,
    'miercoles': 3,
    'miércoles': 3,
    'mie': 3,
    'mi': 3,
    'jueves': 4,
    'jue': 4,
    'j': 4,
    'viernes': 5,
    'vie': 5,
    'v': 5,
    'sabado': 6,
    'sábado': 6,
    'sab': 6,
    's': 6,
  };

  /// Parsea texto de horario en una lista estructurada de materias y bloques
  static List<ParsedSubjectSchedule> parseRawText(String rawText) {
    final List<ParsedSubjectSchedule> results = [];
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      // Busca patrones de hora
      final timeMatch = _timeRangeRegex.firstMatch(line);
      if (timeMatch != null) {
        final startRaw = timeMatch.group(1)!;
        final endRaw = timeMatch.group(2)!;

        final startHourFormatted = _formatTime(startRaw);
        final endHourFormatted = _formatTime(endRaw);

        // Detecta días mencionados en la línea
        final detectedDays = _extractDays(line);
        final effectiveDays = detectedDays.isNotEmpty ? detectedDays : [1, 3, 5]; // Default L, M, V

        // Detecta nombre de la materia (parte previa a la hora o línea previa)
        String subjectName = line.substring(0, timeMatch.start).trim();
        if (subjectName.length < 3 && i > 0) {
          subjectName = lines[i - 1];
        }
        if (subjectName.isEmpty) {
          subjectName = 'Materia ${results.length + 1}';
        }

        // Limpia palabras comunes de días del nombre
        for (final dayName in _dayMap.keys) {
          subjectName = subjectName.replaceAll(RegExp('\\b$dayName\\b', caseSensitive: false), '');
        }
        subjectName = subjectName.replaceAll(RegExp(r'[,:\-]'), '').trim();

        if (subjectName.isEmpty) {
          subjectName = 'Materia ${results.length + 1}';
        }

        // Detecta posible aula (ej. Edificio A, Aula 204, Lab 3)
        final classroomMatch = RegExp(r'(?:aula|lab|salon|salón|edif|edificio)\s*[:\-]?\s*([a-zA-Z0-9\-]+)', caseSensitive: false).firstMatch(line);
        final classroom = classroomMatch != null ? classroomMatch.group(0)! : 'Aula General';

        final blocks = effectiveDays.map((d) => ParsedScheduleBlock(
          dayOfWeek: d,
          startHour: startHourFormatted,
          endHour: endHourFormatted,
          classroom: classroom,
        )).toList();

        results.add(ParsedSubjectSchedule(
          subjectName: subjectName,
          classroom: classroom,
          blocks: blocks,
        ));
      }
    }

    return results;
  }

  static List<int> _extractDays(String text) {
    final lower = text.toLowerCase();
    final List<int> days = [];

    for (final entry in _dayMap.entries) {
      if (RegExp('\\b${entry.key}\\b').hasMatch(lower)) {
        if (!days.contains(entry.value)) {
          days.add(entry.value);
        }
      }
    }
    days.sort();
    return days;
  }

  static String _formatTime(String raw) {
    if (!raw.contains(':')) {
      final hour = int.tryParse(raw) ?? 7;
      return '${hour.toString().padLeft(2, '0')}:00';
    }
    final parts = raw.split(':');
    final hour = int.tryParse(parts[0]) ?? 7;
    final minute = int.tryParse(parts[1]) ?? 0;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
