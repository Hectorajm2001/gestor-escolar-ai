import 'dart:convert';
import 'package:uuid/uuid.dart';
import 'adapter/ai_provider_adapter.dart';
import 'models/chat_message.dart';
import 'models/diff_action.dart';
import '../utils/schedule_parser.dart';
import '../../features/subjects/models/subject_model.dart';
import '../../features/tasks/models/task_model.dart';
import '../../features/grades/models/grade_model.dart';
import '../../features/schedule/models/schedule_model.dart';

/// Servicio Orquestador de IA Agéntica con Patrón Human-In-The-Loop
class AIAgentService {
  /// Genera el System Prompt contextualizado con el estado académico actual del estudiante
  static String buildSystemPrompt({
    required List<SubjectModel> subjects,
    required List<TaskModel> tasks,
    required List<GradeModel> grades,
    required List<ScheduleBlockModel> schedule,
    required double currentGPA,
  }) {
    final pendingTasks = tasks.where((t) => t.status != 'done').toList();
    final buffer = StringBuffer();

    buffer.writeln('Eres "NEXUS AGENT", un asistente académico universitario inteligente con capacidad agéntica.');
    buffer.writeln('Estás operando en el sistema universitario de México (calificaciones de 0.0 a 10.0, mínimo aprobatorio 6.0/7.0).');
    buffer.writeln('Tu objetivo es ayudar al estudiante a organizar tareas, optimizar tiempos de estudio, predecir calificaciones y gestionar su horario.');
    buffer.writeln('\n--- CONTEXTO ACTUAL DEL ESTUDIANTE ---');
    buffer.writeln('• Promedio General Actual: $currentGPA / 10.0');
    buffer.writeln('• Materias Inscritas (${subjects.length}): ${subjects.map((s) => "${s.name} (${s.code})").join(", ")}');
    buffer.writeln('• Tareas Pendientes (${pendingTasks.length}):');
    for (final t in pendingTasks.take(5)) {
      buffer.writeln('  - [${t.priority.toUpperCase()}] ${t.title} (Entrega: ${t.dueDate.toIso8601String().split("T")[0]})');
    }

    buffer.writeln('\n--- INSTRUCCIONES DE OPERACIÓN ---');
    buffer.writeln('1. Cuando el usuario te pida crear tareas, registrar calificaciones, mover horarios o importar un horario, DEBES invocar la herramienta correspondiente (Tool Calling).');
    buffer.writeln('2. Si el usuario te pasa un texto de horario o menciona varias materias, usa "importar_y_estructurar_horario".');
    buffer.writeln('3. Responde siempre de forma motivadora, concisa, técnica y directa en español.');
    buffer.writeln('4. Tus modificaciones pasarán por una ventana de aprobación visual (Human-In-The-Loop) antes de guardarse.');

    return buffer.toString();
  }

  /// Convierte los `tool_calls` del modelo en acciones concretas [DiffAction] para revisión visual
  static List<DiffAction> convertToolCallsToDiffActions({
    required List<Map<String, dynamic>> toolCalls,
    required List<SubjectModel> currentSubjects,
  }) {
    final List<DiffAction> actions = [];

    for (final tc in toolCalls) {
      final name = tc['name'] as String;
      final args = tc['arguments'] as Map<String, dynamic>;
      final callId = tc['id'] as String;

      switch (name) {
        case 'importar_y_estructurar_horario':
          final rawText = args['texto_horario'] ?? '';
          final parsed = ScheduleParser.parseRawText(rawText);
          for (final p in parsed) {
            actions.add(DiffAction(
              id: 'diff_${const Uuid().v4().substring(0, 8)}',
              type: DiffActionType.bulkImportSchedule,
              title: 'Crear Materia y Horario: ${p.subjectName}',
              description: 'Aula: ${p.classroom} | ${p.blocks.length} sesiones semanales',
              payload: p.toJson(),
            ));
          }
          break;

        case 'crear_tarea':
          final title = args['titulo'] ?? 'Nueva Tarea';
          final subName = args['materia'] ?? '';
          final dueDateStr = args['fecha_limite'] ?? DateTime.now().add(const Duration(days: 3)).toIso8601String();
          final priority = args['prioridad'] ?? 'media';
          final subtags = args['subtareas'] ?? [];

          actions.add(DiffAction(
            id: 'diff_${const Uuid().v4().substring(0, 8)}',
            type: DiffActionType.createTask,
            title: 'Crear Tarea: $title',
            description: 'Materia: $subName | Prioridad: ${priority.toUpperCase()} | Entrega: $dueDateStr',
            payload: {
              'title': title,
              'subjectName': subName,
              'dueDate': dueDateStr,
              'priority': priority,
              'subtasks': subtags,
            },
          ));
          break;

        case 'registrar_calificacion':
          final subName = args['materia'] ?? '';
          final rubro = args['periodo_o_rubro'] ?? 'Parcial';
          final score = (args['calificacion'] as num?)?.toDouble() ?? 0.0;
          final weight = (args['peso_porcentaje'] as num?)?.toDouble() ?? 0.0;

          actions.add(DiffAction(
            id: 'diff_${const Uuid().v4().substring(0, 8)}',
            type: DiffActionType.recordGrade,
            title: 'Registrar Calificación: $score en $subName',
            description: 'Rubro: $rubro | Peso: ${weight > 0 ? "$weight%" : "Automático"}',
            payload: {
              'subjectName': subName,
              'periodOrRubro': rubro,
              'score': score,
              'weightPercentage': weight,
            },
          ));
          break;

        case 'reorganizar_tareas_por_urgencia':
          final criterion = args['criterio'] ?? 'fecha_limite';
          actions.add(DiffAction(
            id: 'diff_${const Uuid().v4().substring(0, 8)}',
            type: DiffActionType.reorderTasks,
            title: 'Reorganizar Tablero Kanban',
            description: 'Criterio de orden: $criterion',
            payload: {'criterio': criterion},
          ));
          break;

        case 'agregar_clase_horario':
          final subName = args['materia'] ?? '';
          final dia = args['dia'] ?? 1;
          final hInicio = args['hora_inicio'] ?? '07:00';
          final hFin = args['hora_fin'] ?? '08:30';
          final aula = args['aula'] ?? '';

          actions.add(DiffAction(
            id: 'diff_${const Uuid().v4().substring(0, 8)}',
            type: DiffActionType.addScheduleBlock,
            title: 'Añadir Clase al Horario: $subName',
            description: 'Día: $dia ($hInicio - $hFin) | Aula: $aula',
            payload: {
              'subjectName': subName,
              'dayOfWeek': dia,
              'startHour': hInicio,
              'endHour': hFin,
              'classroom': aula,
            },
          ));
          break;
      }
    }

    return actions;
  }
}
