import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_escolar/core/utils/collision_detector.dart';

void main() {
  group('CollisionDetector Tests', () {
    test('Detecta colisión exacta de horarios el mismo día', () {
      final block1 = ClassTimeBlock(
        id: '1',
        subjectId: 'sub_calc',
        subjectName: 'Cálculo',
        dayOfWeek: 1, // Lunes
        startTime: const TimeOfDay(hour: 7, minute: 0),
        endTime: const TimeOfDay(hour: 8, minute: 30),
      );

      final block2 = ClassTimeBlock(
        id: '2',
        subjectId: 'sub_fis',
        subjectName: 'Física',
        dayOfWeek: 1, // Lunes
        startTime: const TimeOfDay(hour: 8, minute: 0), // Se empalma de 8:00 a 8:30
        endTime: const TimeOfDay(hour: 9, minute: 30),
      );

      expect(block1.overlapsWith(block2), isTrue);

      final collision = CollisionDetector.findCollision(
        newBlock: block2,
        existingBlocks: [block1],
      );

      expect(collision, isNotNull);
      expect(collision!.id, equals('1'));
    });

    test('Permite clases contiguas sin colisión (ej. 7:00-8:30 y 8:30-10:00)', () {
      final block1 = ClassTimeBlock(
        id: '1',
        subjectId: 'sub_calc',
        subjectName: 'Cálculo',
        dayOfWeek: 2, // Martes
        startTime: const TimeOfDay(hour: 7, minute: 0),
        endTime: const TimeOfDay(hour: 8, minute: 30),
      );

      final block2 = ClassTimeBlock(
        id: '2',
        subjectId: 'sub_prog',
        subjectName: 'Programación',
        dayOfWeek: 2, // Martes
        startTime: const TimeOfDay(hour: 8, minute: 30),
        endTime: const TimeOfDay(hour: 10, minute: 0),
      );

      expect(block1.overlapsWith(block2), isFalse);
    });
  });
}
