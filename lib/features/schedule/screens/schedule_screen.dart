import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../providers/schedule_provider.dart';
import '../models/schedule_model.dart';
import '../../subjects/providers/subjects_provider.dart';
import 'schedule_scanner_screen.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _selectedDay = 1; // 1 = Lunes

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(scheduleProvider);
    final subjects = ref.watch(subjectsProvider);

    final dayBlocks = schedule.where((s) => s.dayOfWeek == _selectedDay).toList()
      ..sort((a, b) => a.startHour.compareTo(b.startHour));

    final days = [
      {'id': 1, 'name': 'LUN'},
      {'id': 2, 'name': 'MAR'},
      {'id': 3, 'name': 'MIÉ'},
      {'id': 4, 'name': 'JUE'},
      {'id': 5, 'name': 'VIE'},
      {'id': 6, 'name': 'SÁB'},
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HORARIO SEMANAL', style: AppTypography.headlineLg),
                      Text('GRID DE CLASES & AULAS', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                    ],
                  ),
                  Row(
                    children: [
                      NeoButton(
                        label: 'ESCANEAR',
                        icon: Icons.camera_alt_outlined,
                        height: 38,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const ScheduleScannerScreen()),
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      NeoButton(
                        label: '+ CLASE',
                        height: 38,
                        isSecondary: true,
                        onPressed: () => _showAddClassDialog(context, subjects),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Selector de Días
              Row(
                children: days.map((d) {
                  final isSelected = _selectedDay == d['id'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedDay = d['id'] as int),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2.0),
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.magentaPink : AppColors.surfaceContainerLowest,
                          border: Border.all(color: Colors.black, width: 1.5),
                        ),
                        child: Center(
                          child: Text(
                            d['name'] as String,
                            style: AppTypography.labelCaps.copyWith(
                              color: isSelected ? Colors.black : AppColors.onSurfaceVariant,
                              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),

              // Lista de Clases del Día
              Expanded(
                child: dayBlocks.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.event_busy_outlined, size: 42, color: AppColors.onSurfaceVariant),
                              const SizedBox(height: 8),
                              Text('SIN CLASES ESTE DÍA', style: AppTypography.headlineSm.copyWith(color: AppColors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: dayBlocks.length,
                        itemBuilder: (context, index) {
                          final block = dayBlocks[index];
                          final subject = subjects.firstWhere(
                            (s) => s.id == block.subjectId,
                            orElse: () => null,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: _buildClassBlockCard(block, subject),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassBlockCard(ScheduleBlockModel block, dynamic subject) {
    final subColor = subject != null ? subject.color : AppColors.electricBlue;

    return NeoCard(
      shadowColor: subColor,
      padding: const EdgeInsets.all(14.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              border: Border.all(color: subColor, width: 2.0),
            ),
            child: Column(
              children: [
                Text(block.startHour, style: AppTypography.headlineSm.copyWith(fontSize: 16, color: subColor)),
                Text(block.endHour, style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject != null ? subject.name : 'Materia #${block.subjectId}',
                  style: AppTypography.bodyLg.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.room_outlined, size: 14, color: AppColors.magentaPink),
                    const SizedBox(width: 4),
                    Text(
                      block.classroom.isNotEmpty ? block.classroom : 'Aula General',
                      style: AppTypography.bodySm,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.onSurfaceVariant, size: 20),
            onPressed: () {
              ref.read(scheduleProvider.notifier).deleteBlock(block.id);
            },
          ),
        ],
      ),
    );
  }

  void _showAddClassDialog(BuildContext context, List subjects) {
    if (subjects.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Primero registra al menos una materia.')),
      );
      return;
    }

    String selectedSubId = subjects.first.id;
    int selectedDay = _selectedDay;
    final startCtrl = TextEditingController(text: '07:00');
    final endCtrl = TextEditingController(text: '08:30');
    final classroomCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceContainerHigh,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: AppColors.magentaPink, width: 2.0),
          ),
          title: Text('AGREGAR BLOQUE DE CLASE', style: AppTypography.headlineSm),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedSubId,
                  dropdownColor: AppColors.surfaceContainerHigh,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'MATERIA',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                  items: subjects.map<DropdownMenuItem<String>>((s) {
                    return DropdownMenuItem(value: s.id, child: Text(s.name));
                  }).toList(),
                  onChanged: (val) => setDialogState(() => selectedSubId = val!),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: selectedDay,
                  dropdownColor: AppColors.surfaceContainerHigh,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'DÍA DE LA SEMANA',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Lunes')),
                    DropdownMenuItem(value: 2, child: Text('Martes')),
                    DropdownMenuItem(value: 3, child: Text('Miércoles')),
                    DropdownMenuItem(value: 4, child: Text('Jueves')),
                    DropdownMenuItem(value: 5, child: Text('Viernes')),
                    DropdownMenuItem(value: 6, child: Text('Sábado')),
                  ],
                  onChanged: (val) => setDialogState(() => selectedDay = val!),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: startCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'HORA INICIO (HH:MM)',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: endCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'HORA FIN (HH:MM)',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: classroomCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'AULA / LABORATORIO',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('CANCELAR', style: AppTypography.labelCaps.copyWith(color: AppColors.onSurfaceVariant)),
            ),
            NeoButton(
              label: 'AGREGAR',
              height: 38,
              onPressed: () {
                final sub = subjects.firstWhere((s) => s.id == selectedSubId);
                ref.read(scheduleProvider.notifier).addBlock(
                      subjectId: sub.id,
                      subjectName: sub.name,
                      dayOfWeek: selectedDay,
                      startHour: startCtrl.text.trim(),
                      endHour: endCtrl.text.trim(),
                      classroom: classroomCtrl.text.trim(),
                    );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
