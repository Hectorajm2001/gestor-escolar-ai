import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../providers/tasks_provider.dart';
import '../models/task_model.dart';
import '../../subjects/providers/subjects_provider.dart';

class KanbanScreen extends ConsumerStatefulWidget {
  const KanbanScreen({super.key});

  @override
  ConsumerState<KanbanScreen> createState() => _KanbanScreenState();
}

class _KanbanScreenState extends ConsumerState<KanbanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final subjects = ref.watch(subjectsProvider);

    final todoTasks = tasks.where((t) => t.status == 'todo').toList();
    final inProgressTasks = tasks.where((t) => t.status == 'in_progress').toList();
    final doneTasks = tasks.where((t) => t.status == 'done').toList();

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
                      Text('TABLERO KANBAN', style: AppTypography.headlineLg),
                      Text('FLUJO DE ENTREGAS & CHECKLISTS', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                    ],
                  ),
                  NeoButton(
                    label: '+ TAREA',
                    height: 40,
                    onPressed: () => _showAddTaskDialog(context, subjects),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // TabBar de Columnas
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  border: Border.all(color: Colors.black, width: 2.0),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: AppColors.magentaPink,
                  indicatorWeight: 4,
                  labelColor: AppColors.magentaPink,
                  unselectedLabelColor: AppColors.onSurfaceVariant,
                  labelStyle: AppTypography.labelCaps.copyWith(fontSize: 11, fontWeight: FontWeight.w900),
                  tabs: [
                    Tab(text: 'POR HACER (${todoTasks.length})'),
                    Tab(text: 'EN PROCESO (${inProgressTasks.length})'),
                    Tab(text: 'LISTO (${doneTasks.length})'),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Contenido de las Columnas
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildColumnList(todoTasks, subjects, 'todo'),
                    _buildColumnList(inProgressTasks, subjects, 'in_progress'),
                    _buildColumnList(doneTasks, subjects, 'done'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColumnList(List<TaskModel> columnTasks, List subjects, String currentColumnStatus) {
    if (columnTasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.inbox_outlined, size: 42, color: AppColors.onSurfaceVariant),
              const SizedBox(height: 8),
              Text('COLUMNA VACÍA', style: AppTypography.headlineSm.copyWith(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: columnTasks.length,
      itemBuilder: (context, index) {
        final task = columnTasks[index];
        final subject = subjects.firstWhere(
          (s) => s.id == task.subjectId,
          orElse: () => null,
        );

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: _buildTaskCard(task, subject, currentColumnStatus),
        );
      },
    );
  }

  Widget _buildTaskCard(TaskModel task, dynamic subject, String currentColumnStatus) {
    final isHigh = task.priority == 'alta';
    final df = DateFormat('dd/MM HH:mm');

    return NeoCard(
      shadowColor: isHigh ? AppColors.magentaPink : AppColors.electricBlue,
      padding: const EdgeInsets.all(14.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (subject != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: subject.color.withOpacity(0.25),
                    border: Border.all(color: subject.color, width: 1.0),
                  ),
                  child: Text(
                    subject.name.toUpperCase(),
                    style: AppTypography.labelCaps.copyWith(color: subject.color, fontSize: 9),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  color: AppColors.surfaceContainerLowest,
                  child: Text('GENERAL', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                ),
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
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 16, color: AppColors.onSurfaceVariant),
                    color: AppColors.surfaceContainerLowest,
                    onSelected: (val) {
                      if (val == 'delete') {
                        ref.read(tasksProvider.notifier).deleteTask(task.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Eliminar Tarea', style: TextStyle(color: AppColors.magentaPink)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(task.title, style: AppTypography.bodyLg.copyWith(fontSize: 16, fontWeight: FontWeight.bold)),
          if (task.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(task.description, style: AppTypography.bodySm),
          ],
          const SizedBox(height: 10),

          // Subtareas Checklist
          if (task.subtasks.isNotEmpty) ...[
            Column(
              children: task.subtasks.map((st) {
                return Row(
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: st.done,
                        activeColor: AppColors.magentaPink,
                        onChanged: (val) {
                          setState(() {
                            st.done = val ?? false;
                          });
                          ref.read(tasksProvider.notifier).updateTask(task);
                        },
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        st.title,
                        style: AppTypography.bodySm.copyWith(
                          decoration: st.done ? TextDecoration.lineThrough : null,
                          color: st.done ? AppColors.onSurfaceVariant : AppColors.onSurface,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Límite: ${df.format(task.dueDate)}',
                style: AppTypography.labelCaps.copyWith(fontSize: 10, color: AppColors.onSurfaceVariant),
              ),
              Row(
                children: [
                  if (currentColumnStatus != 'todo')
                    IconButton(
                      icon: const Icon(Icons.arrow_back, size: 18, color: AppColors.electricBlueTint),
                      onPressed: () {
                        final prev = currentColumnStatus == 'done' ? 'in_progress' : 'todo';
                        ref.read(tasksProvider.notifier).updateTaskStatus(task.id, prev);
                      },
                    ),
                  if (currentColumnStatus != 'done')
                    IconButton(
                      icon: const Icon(Icons.arrow_forward, size: 18, color: AppColors.magentaPink),
                      onPressed: () {
                        final next = currentColumnStatus == 'todo' ? 'in_progress' : 'done';
                        ref.read(tasksProvider.notifier).updateTaskStatus(task.id, next);
                      },
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(BuildContext context, List subjects) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? selectedSubId = subjects.isNotEmpty ? subjects.first.id : null;
    String selectedPriority = 'alta';
    DateTime selectedDate = DateTime.now().add(const Duration(days: 3));

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceContainerHigh,
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: AppColors.magentaPink, width: 2.0),
          ),
          title: Text('NUEVA TAREA', style: AppTypography.headlineSm),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'TÍTULO DE LA TAREA',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'DESCRIPCIÓN / INSTRUCCIONES',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                ),
                const SizedBox(height: 10),
                if (subjects.isNotEmpty)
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
                    onChanged: (val) => setDialogState(() => selectedSubId = val),
                  ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: selectedPriority,
                  dropdownColor: AppColors.surfaceContainerHigh,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'PRIORIDAD',
                    labelStyle: AppTypography.labelCaps.copyWith(fontSize: 10),
                    filled: true,
                    fillColor: AppColors.surfaceContainerLowest,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'alta', child: Text('ALTA (Magenta)')),
                    DropdownMenuItem(value: 'media', child: Text('MEDIA (Azul)')),
                    DropdownMenuItem(value: 'baja', child: Text('BAJA (Gris)')),
                  ],
                  onChanged: (val) => setDialogState(() => selectedPriority = val!),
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
              label: 'CREAR',
              height: 38,
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  ref.read(tasksProvider.notifier).addTask(
                        subjectId: selectedSubId,
                        title: titleCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        dueDate: selectedDate,
                        priority: selectedPriority,
                      );
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
