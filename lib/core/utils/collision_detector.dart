import 'package:flutter/material.dart';

class ClassTimeBlock {
  final String id;
  final String subjectId;
  final String subjectName;
  final int dayOfWeek; // 1 = Lunes, 5 = Viernes, 6 = Sábado
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String classroom;

  ClassTimeBlock({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    this.classroom = '',
  });

  int get startMinutes => startTime.hour * 60 + startTime.minute;
  int get endMinutes => endTime.hour * 60 + endTime.minute;

  bool overlapsWith(ClassTimeBlock other) {
    if (dayOfWeek != other.dayOfWeek) return false;
    // Se cruzan si el inicio de uno es antes del fin del otro y viceversa
    return startMinutes < other.endMinutes && other.startMinutes < endMinutes;
  }
}

class CollisionDetector {
  /// Detecta si un nuevo bloque propuesto colisiona con el horario existente
  static ClassTimeBlock? findCollision({
    required ClassTimeBlock newBlock,
    required List<ClassTimeBlock> existingBlocks,
  }) {
    for (final block in existingBlocks) {
      if (block.id != newBlock.id && newBlock.overlapsWith(block)) {
        return block;
      }
    }
    return null;
  }

  /// Retorna todos los cruces en una lista de bloques
  static List<MapEntry<ClassTimeBlock, ClassTimeBlock>> findAllCollisions(
      List<ClassTimeBlock> blocks) {
    final List<MapEntry<ClassTimeBlock, ClassTimeBlock>> collisions = [];

    for (int i = 0; i < blocks.length; i++) {
      for (int j = i + 1; j < blocks.length; j++) {
        if (blocks[i].overlapsWith(blocks[j])) {
          collisions.add(MapEntry(blocks[i], blocks[j]));
        }
      }
    }
    return collisions;
  }
}
