import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../providers/grades_provider.dart';
import '../../subjects/providers/subjects_provider.dart';
import 'simulator_screen.dart';

class GradesScreen extends ConsumerWidget {
  const GradesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider);
    final gradesNotifier = ref.watch(gradesProvider.notifier);
    final gpa = gradesNotifier.calculateOverallGPA();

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
                      Text('CALIFICACIONES', style: AppTypography.headlineLg),
                      Text('ESCALA 0.0 - 10.0 (MÉXICO)', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                    ],
                  ),
                  NeoButton(
                    label: 'SIMULADOR',
                    icon: Icons.calculate_outlined,
                    height: 40,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const SimulatorScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Banner GPA
              NeoCard(
                shadowColor: AppColors.electricBlue,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PROMEDIO GENERAL ACUMULADO', style: AppTypography.labelCaps),
                        const SizedBox(height: 4),
                        Text(
                          gpa > 0 ? '${gpa.toStringAsFixed(1)} / 10.0' : 'SIN REGISTROS',
                          style: AppTypography.headlineMd.copyWith(color: AppColors.electricBlueTint),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      color: gpa >= 8.0
                          ? AppColors.gradeSafe
                          : (gpa >= 6.0 ? AppColors.gradeWarning : AppColors.gradeDanger),
                      child: Text(
                        gpa >= 8.0 ? 'EXCELENCIA' : (gpa >= 6.0 ? 'APROBADO' : 'EN RIESGO'),
                        style: AppTypography.buttonText.copyWith(color: Colors.black, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const NeoXDivider(count: 12),
              const SizedBox(height: 10),

              // Lista de Materias con Parciales
              Expanded(
                child: subjects.isEmpty
                    ? Center(
                        child: Text('No hay materias registradas.', style: AppTypography.bodySm),
                      )
                    : ListView.builder(
                        itemCount: subjects.length,
                        itemBuilder: (context, index) {
                          final subject = subjects[index];
                          final subjectGrades = gradesNotifier.getGradesForSubject(subject.id);
                          final avg = gradesNotifier.calculateSubjectAverage(subject.id);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14.0),
                            child: _buildSubjectGradesCard(context, ref, subject, subjectGrades, avg),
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

  Widget _buildSubjectGradesCard(
    BuildContext context,
    WidgetRef ref,
    dynamic subject,
    List grades,
    double avg,
  ) {
    final statusColor = avg >= 8.0
        ? AppColors.gradeSafe
        : (avg >= 6.0 ? AppColors.gradeWarning : (avg > 0 ? AppColors.gradeDanger : AppColors.onSurfaceVariant));

    return NeoCard(
      shadowColor: subject.color,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject.name, style: AppTypography.headlineSm.copyWith(fontSize: 17)),
                    Text('Clave: ${subject.code} | ${subject.credits} Créditos', style: AppTypography.bodySm),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    avg > 0 ? avg.toStringAsFixed(1) : 'S/C',
                    style: AppTypography.headlineLg.copyWith(color: statusColor, fontSize: 24),
                  ),
                  Text('PROMEDIO', style: AppTypography.labelCaps.copyWith(fontSize: 8)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Chips / Lista de Evaluaciones Parciales
          if (grades.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text('Sin evaluaciones registradas aún.', style: AppTypography.bodySm),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: grades.map((g) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLowest,
                    border: Border.all(color: AppColors.electricBlue, width: 1.0),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${g.periodOrRubro}: ',
                        style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
                      ),
                      Text(
                        '${g.score.toStringAsFixed(1)}',
                        style: AppTypography.labelCaps.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: g.score >= 6.0 ? AppColors.gradeSafe : AppColors.gradeDanger,
                        ),
                      ),
                      if (g.weightPercentage > 0)
                        Text(
                          ' (${g.weightPercentage.toInt()}%)',
                          style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.onSurfaceVariant),
                        ),
                    ],
                  ),
                );
              }).toList(),
            ),

          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => SimulatorScreen(initialSubjectId: subject.id),
                    ),
                  );
                },
                child: Text('SIMULAR NOTAS →', style: AppTypography.labelCaps.copyWith(color: AppColors.magentaPink)),
              ),
              NeoButton(
                label: '+ EVALUACIÓN',
                height: 32,
                isSecondary: true,
                onPressed: () => _showAddGradeDialog(context, ref, subject.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddGradeDialog(BuildContext context, WidgetRef ref, String subjectId) {
    final periodCtrl = TextEditingController(text: '1er Parcial');
    final scoreCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '30');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AppColors.magentaPink, width: 2.0),
        ),
        title: Text('REGISTRAR EVALUACIÓN', style: AppTypography.headlineSm),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: periodCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'PERIODO / RUBRO (ej. 1er Parcial, Tareas)',
                  labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLowest,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: scoreCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'CALIFICACIÓN OBTENIDA (0.0 - 10.0)',
                  labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                  filled: true,
                  fillColor: AppColors.surfaceContainerLowest,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: weightCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'PESO PORCENTUAL % (ej. 30%)',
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
            label: 'REGISTRAR',
            height: 38,
            onPressed: () {
              final score = double.tryParse(scoreCtrl.text);
              if (score != null) {
                ref.read(gradesProvider.notifier).addGrade(
                      subjectId: subjectId,
                      periodOrRubro: periodCtrl.text.trim(),
                      score: score,
                      weightPercentage: double.tryParse(weightCtrl.text) ?? 0.0,
                    );
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
