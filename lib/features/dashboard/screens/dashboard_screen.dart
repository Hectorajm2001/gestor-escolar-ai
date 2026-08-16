import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/theme/blob_painter.dart';
import '../../subjects/providers/subjects_provider.dart';
import '../../tasks/providers/tasks_provider.dart';
import '../../grades/providers/grades_provider.dart';
import '../../schedule/providers/schedule_provider.dart';
import '../../navigation/main_scaffold.dart';
import '../../settings/screens/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider);
    final tasks = ref.watch(tasksProvider);
    final schedule = ref.watch(scheduleProvider);
    final gpa = ref.watch(gradesProvider.notifier).calculateOverallGPA();

    final pendingTasks = tasks.where((t) => t.status != 'done').toList();
    final totalCredits = subjects.fold<int>(0, (sum, s) => sum + s.credits);

    // Clase de hoy más próxima
    final todayDayOfWeek = DateTime.now().weekday; // 1 = Lunes
    final todayClasses = schedule.where((s) => s.dayOfWeek == todayDayOfWeek).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar de Marca Stitch
              _buildTopBrandHeader(context),
              const SizedBox(height: 16),

              // Hero Banner Maximalista con Blobs 3D y GPA Mexicano
              _buildHeroSummaryCard(gpa, subjects.length, totalCredits),
              const SizedBox(height: 20),

              // Separador "X"
              const NeoXDivider(count: 14),
              const SizedBox(height: 12),

              // KPIs Rápidos (Grid de 2 columnas)
              Row(
                children: [
                  Expanded(
                    child: _buildKPICard(
                      title: 'PROMEDIO (0-10)',
                      value: gpa > 0 ? gpa.toStringAsFixed(1) : 'S/C',
                      badge: gpa >= 8.0 ? 'EXCELENCIA' : (gpa >= 6.0 ? 'REGULAR' : 'RIESGO'),
                      badgeColor: gpa >= 8.0
                          ? AppColors.gradeSafe
                          : (gpa >= 6.0 ? AppColors.gradeWarning : AppColors.gradeDanger),
                      shadowColor: AppColors.electricBlue,
                      icon: Icons.trending_up,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildKPICard(
                      title: 'PENDIENTES',
                      value: '${pendingTasks.length}',
                      badge: '${pendingTasks.where((t) => t.priority == "alta").length} URGENTES',
                      badgeColor: AppColors.magentaPink,
                      shadowColor: AppColors.magentaPink,
                      icon: Icons.assignment_late_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Widget de Siguiente Clase de Hoy
              _buildNextClassSection(todayClasses, ref),
              const SizedBox(height: 20),

              // Sección: Tareas Urgentes del Kanban
              _buildUrgentTasksSection(context, ref, pendingTasks),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBrandHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            const NeoStar8(size: 26, color: AppColors.magentaPink),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NEXUS // ACADEMIC', style: AppTypography.headlineSm.copyWith(letterSpacing: 1.2)),
                Text('SISTEMA UNIVERSITARIO MEXICANO', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                border: Border.all(color: AppColors.electricBlue, width: 1.5),
              ),
              child: Text(
                'AGO-DIC 2026',
                style: AppTypography.labelCaps.copyWith(color: AppColors.electricBlueTint, fontSize: 10),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: AppColors.onSurface),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SettingsScreen()),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeroSummaryCard(double gpa, int subjectCount, int totalCredits) {
    return NeoCard(
      shadowColor: AppColors.magentaPink,
      backgroundColor: AppColors.surfaceContainerLow,
      padding: const EdgeInsets.all(20.0),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            bottom: -30,
            child: Opacity(
              opacity: 0.85,
              child: const MetallicBlobWidget(size: 140, animate: true),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    color: AppColors.magentaPink,
                  ),
                  const SizedBox(width: 6),
                  Text('PANEL DE CONTROL ACADÉMICO', style: AppTypography.labelCaps.copyWith(color: AppColors.magentaPink)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'RENDIMIENTO GLOBAL',
                style: AppTypography.headlineLg.copyWith(height: 1.1),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    gpa > 0 ? gpa.toStringAsFixed(1) : '---',
                    style: AppTypography.displayXl.copyWith(
                      color: AppColors.electricBlueTint,
                      fontSize: 48,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('/ 10.0', style: AppTypography.labelCaps.copyWith(color: AppColors.onSurfaceVariant, fontSize: 14)),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('$subjectCount MATERIAS', style: AppTypography.labelCaps.copyWith(fontWeight: FontWeight.w900)),
                      Text('$totalCredits CRÉDITOS SATCA', style: AppTypography.labelCaps.copyWith(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              NeoLiquidProgressBar(
                value: gpa > 0 ? (gpa / 10.0) : 0.1,
                color: gpa >= 8.0 ? AppColors.electricBlue : AppColors.magentaPink,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKPICard({
    required String title,
    required String value,
    required String badge,
    required Color badgeColor,
    required Color shadowColor,
    required IconData icon,
  }) {
    return NeoCard(
      shadowColor: shadowColor,
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: AppTypography.labelCaps.copyWith(fontSize: 10)),
              Icon(icon, size: 16, color: AppColors.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTypography.headlineLg.copyWith(fontSize: 28)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: badgeColor.withOpacity(0.2),
              border: Border.all(color: badgeColor, width: 1.0),
            ),
            child: Text(
              badge,
              style: AppTypography.labelCaps.copyWith(color: badgeColor, fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextClassSection(List todayClasses, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('AGENDA DE CLASES // HOY', style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => ref.read(selectedTabProvider.notifier).state = 4, // Ir a Horario
              child: Text('VER HORARIO →', style: AppTypography.labelCaps.copyWith(color: AppColors.electricBlueTint)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (todayClasses.isEmpty)
          NeoCard(
            shadowColor: AppColors.borderBlack,
            child: Row(
              children: [
                const Icon(Icons.event_available, color: AppColors.gradeSafe, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SIN CLASES PROGRAMADAS HOY', style: AppTypography.labelCaps.copyWith(color: AppColors.onSurface)),
                      Text('Aprovecha para avanzar en tus entregas del Kanban.', style: AppTypography.bodySm),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ...todayClasses.map((cls) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: NeoCard(
                shadowColor: AppColors.electricBlue,
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.electricBlue,
                        border: Border.all(color: Colors.black, width: 1.5),
                      ),
                      child: Text(
                        cls.startHour,
                        style: AppTypography.buttonText.copyWith(color: Colors.white, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('CLASE EN CURSO / PRÓXIMA', style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.magentaPink)),
                          Text('ID Materia: ${cls.subjectId}', style: AppTypography.bodyLg.copyWith(fontSize: 15, fontWeight: FontWeight.bold)),
                          Text(cls.classroom.isNotEmpty ? 'Aula: ${cls.classroom}' : 'Aula por asignar', style: AppTypography.bodySm),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildUrgentTasksSection(BuildContext context, WidgetRef ref, List pendingTasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('PENDIENTES CRÍTICOS', style: AppTypography.headlineSm),
            GestureDetector(
              onTap: () => ref.read(selectedTabProvider.notifier).state = 2, // Ir a Kanban
              child: Text('VER TABLERO KANBAN →', style: AppTypography.labelCaps.copyWith(color: AppColors.magentaPink)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (pendingTasks.isEmpty)
          NeoCard(
            shadowColor: AppColors.gradeSafe,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline, color: AppColors.gradeSafe, size: 36),
                    const SizedBox(height: 8),
                    Text('¡TODO AL DÍA!', style: AppTypography.buttonText.copyWith(color: AppColors.gradeSafe)),
                    Text('No tienes tareas pendientes urgentes registradas.', style: AppTypography.bodySm),
                  ],
                ),
              ),
            ),
          )
        else
          ...pendingTasks.take(3).map((task) {
            final isHigh = task.priority == 'alta';
            final df = DateFormat('dd/MM HH:mm');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: NeoCard(
                shadowColor: isHigh ? AppColors.magentaPink : AppColors.electricBlue,
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Checkbox(
                      value: task.status == 'done',
                      activeColor: AppColors.magentaPink,
                      onChanged: (val) {
                        ref.read(tasksProvider.notifier).updateTaskStatus(
                              task.id,
                              val == true ? 'done' : 'todo',
                            );
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                color: isHigh ? AppColors.magentaPink : AppColors.electricBlue,
                                child: Text(
                                  task.priority.toUpperCase(),
                                  style: AppTypography.labelCaps.copyWith(
                                    color: isHigh ? Colors.black : Colors.white,
                                    fontSize: 9,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Entrega: ${df.format(task.dueDate)}',
                                style: AppTypography.labelCaps.copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            task.title,
                            style: AppTypography.bodyLg.copyWith(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          if (task.description.isNotEmpty)
                            Text(
                              task.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySm,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
