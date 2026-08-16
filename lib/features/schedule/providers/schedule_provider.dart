import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/collision_detector.dart';
import '../models/schedule_model.dart';

final scheduleProvider = StateNotifierProvider<ScheduleNotifier, List<ScheduleBlockModel>>((ref) {
  return ScheduleNotifier();
});

class ScheduleNotifier extends StateNotifier<List<ScheduleBlockModel>> {
  ScheduleNotifier() : super([]) {
    loadSchedule();
  }

  Future<void> loadSchedule() async {
    final db = await AppDatabase.instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'schedule_blocks',
      orderBy: 'dayOfWeek ASC, startHour ASC',
    );
    state = maps.map((m) => ScheduleBlockModel.fromMap(m)).toList();
  }

  Future<ScheduleBlockModel?> addBlock({
    required String subjectId,
    required String subjectName,
    required int dayOfWeek,
    required String startHour,
    required String endHour,
    String classroom = '',
  }) async {
    final id = 'sch_${const Uuid().v4().substring(0, 8)}';
    final partsStart = startHour.split(':');
    final partsEnd = endHour.split(':');

    final newClassBlock = ClassTimeBlock(
      id: id,
      subjectId: subjectId,
      subjectName: subjectName,
      dayOfWeek: dayOfWeek,
      startTime: TimeOfDay(hour: int.parse(partsStart[0]), minute: int.parse(partsStart[1])),
      endTime: TimeOfDay(hour: int.parse(partsEnd[0]), minute: int.parse(partsEnd[1])),
      classroom: classroom,
    );

    // Detección de colisiones
    final existingClassBlocks = state.map((s) {
      final sStart = s.startHour.split(':');
      final sEnd = s.endHour.split(':');
      return ClassTimeBlock(
        id: s.id,
        subjectId: s.subjectId,
        subjectName: '',
        dayOfWeek: s.dayOfWeek,
        startTime: TimeOfDay(hour: int.parse(sStart[0]), minute: int.parse(sStart[1])),
        endTime: TimeOfDay(hour: int.parse(sEnd[0]), minute: int.parse(sEnd[1])),
        classroom: s.classroom,
      );
    }).toList();

    final collision = CollisionDetector.findCollision(
      newBlock: newClassBlock,
      existingBlocks: existingClassBlocks,
    );

    if (collision != null) {
      // Retorna null o lanza aviso para indicar colisión
    }

    final block = ScheduleBlockModel(
      id: id,
      subjectId: subjectId,
      dayOfWeek: dayOfWeek,
      startHour: startHour,
      endHour: endHour,
      classroom: classroom,
    );

    final db = await AppDatabase.instance.database;
    await db.insert('schedule_blocks', block.toMap());
    state = [...state, block]..sort((a, b) {
        final dayComp = a.dayOfWeek.compareTo(b.dayOfWeek);
        if (dayComp != 0) return dayComp;
        return a.startHour.compareTo(b.startHour);
      });
    return block;
  }

  Future<void> deleteBlock(String id) async {
    final db = await AppDatabase.instance.database;
    await db.delete('schedule_blocks', where: 'id = ?', whereArgs: [id]);
    state = state.where((b) => b.id != id).toList();
  }

  List<ScheduleBlockModel> getBlocksForDay(int dayOfWeek) {
    return state.where((b) => b.dayOfWeek == dayOfWeek).toList();
  }
}
