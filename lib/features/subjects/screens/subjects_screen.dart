import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../providers/subjects_provider.dart';
import '../../grades/providers/grades_provider.dart';
import '../models/subject_model.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider);
    final gradesNotifier = ref.watch(gradesProvider.notifier);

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
                      Text('MATERIAS INSCRITAS', style: AppTypography.headlineLg),
                      Text('PLAN DE ESTUDIOS & CRÉDITOS SATCA', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                    ],
                  ),
                  NeoButton(
                    label: '+ MATERIA',
                    height: 40,
                    onPressed: () => _showAddSubjectDialog(context, ref),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const NeoXDivider(count: 12),
              const SizedBox(height: 12),

              // Lista de Materias
              Expanded(
                child: subjects.isEmpty
                    ? Center(
                        child: NeoCard(
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.school_outlined, size: 48, color: AppColors.electricBlue),
                                const SizedBox(height: 12),
                                Text('NO HAY MATERIAS REGISTRADAS', style: AppTypography.headlineSm),
                                const SizedBox(height: 6),
                                Text(
                                  'Agrega tus materias manualmente o dile a NEXUS AI que importe tu horario.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodySm,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: subjects.length,
                        itemBuilder: (context, index) {
                          final subject = subjects[index];
                          final avg = gradesNotifier.calculateSubjectAverage(subject.id);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: _buildSubjectCard(context, ref, subject, avg),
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

  Widget _buildSubjectCard(BuildContext context, WidgetRef ref, SubjectModel subject, double avg) {
    final isPassing = avg >= 6.0;
    final statusColor = avg == 0.0
        ? AppColors.electricBlue
        : (avg >= 8.0 ? AppColors.gradeSafe : (isPassing ? AppColors.gradeWarning : AppColors.gradeDanger));

    return NeoCard(
      shadowColor: subject.color,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: subject.color,
                  border: Border.all(color: Colors.black, width: 1.5),
                ),
                child: Text(
                  subject.code.isNotEmpty ? subject.code : 'ASIGNATURA',
                  style: AppTypography.labelCaps.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w900,
                    fontSize: 10,
                  ),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: AppColors.surfaceContainerLowest,
                    child: Text(
                      '${subject.credits} CRÉDITOS',
                      style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(width: 6),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 18, color: AppColors.onSurfaceVariant),
                    color: AppColors.surfaceContainerLowest,
                    onSelected: (val) {
                      if (val == 'delete') {
                        ref.read(subjectsProvider.notifier).deleteSubject(subject.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar Materia', style: TextStyle(color: AppColors.magentaPink)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(subject.name, style: AppTypography.headlineSm.copyWith(fontSize: 19)),
          const SizedBox(height: 4),
          if (subject.teacher.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.person_outline, size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(subject.teacher, style: AppTypography.bodySm),
              ],
            ),
          if (subject.classroom.isNotEmpty)
            Row(
              children: [
                const Icon(Icons.room_outlined, size: 14, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(subject.classroom, style: AppTypography.bodySm),
              ],
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('PROMEDIO ACTUAL:', style: AppTypography.labelCaps.copyWith(fontSize: 10)),
              Text(
                avg > 0 ? '${avg.toStringAsFixed(1)} / 10.0' : 'SIN EVALUACIONES',
                style: AppTypography.buttonText.copyWith(color: statusColor, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 6),
          NeoLiquidProgressBar(
            value: avg > 0 ? (avg / 10.0) : 0.05,
            color: statusColor,
          ),
        ],
      ),
    );
  }

  void _showAddSubjectDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    final teacherCtrl = TextEditingController();
    final classroomCtrl = TextEditingController();
    final creditsCtrl = TextEditingController(text: '8');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.magentaPink, width: 2.0),
        ),
        title: Text('REGISTRAR MATERIA', style: AppTypography.headlineSm),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogInput(nameCtrl, 'Nombre de la Asignatura', Icons.book),
              const SizedBox(height: 10),
              _buildDialogInput(codeCtrl, 'Clave (ej. MAT-101)', Icons.code),
              const SizedBox(height: 10),
              _buildDialogInput(teacherCtrl, 'Profesor / Catedrático', Icons.person),
              const SizedBox(height: 10),
              _buildDialogInput(classroomCtrl, 'Aula / Laboratorio', Icons.room),
              const SizedBox(height: 10),
              _buildDialogInput(creditsCtrl, 'Créditos SATCA', Icons.numbers, isNumber: true),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('CANCELAR', style: AppTypography.labelCaps.copyWith(color: AppColors.onSurfaceVariant)),
          ),
          NeoButton(
            label: 'GUARDAR',
            height: 38,
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                ref.read(subjectsProvider.notifier).addSubject(
                      name: nameCtrl.text.trim(),
                      code: codeCtrl.text.trim(),
                      teacher: teacherCtrl.text.trim(),
                      classroom: classroomCtrl.text.trim(),
                      credits: int.tryParse(creditsCtrl.text) ?? 6,
                    );
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDialogInput(TextEditingController ctrl, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label.toUpperCase(),
        labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
        prefixIcon: Icon(icon, size: 18, color: AppColors.magentaPink),
        filled: true,
        fillColor: AppColors.surfaceContainerLowest,
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Colors.black, width: 1.5),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.electricBlue, width: 2.0),
        ),
      ),
    );
  }
}
