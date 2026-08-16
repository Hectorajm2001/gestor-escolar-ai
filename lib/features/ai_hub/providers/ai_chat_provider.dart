import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/ai/adapter/ai_provider_adapter.dart';
import '../../../core/ai/ai_agent_service.dart';
import '../../../core/ai/models/chat_message.dart';
import '../../../core/ai/models/diff_action.dart';
import '../../../core/database/secure_storage_service.dart';
import '../../subjects/providers/subjects_provider.dart';
import '../../tasks/providers/tasks_provider.dart';
import '../../tasks/models/task_model.dart';
import '../../grades/providers/grades_provider.dart';
import '../../schedule/providers/schedule_provider.dart';

class AIChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final List<DiffAction>? pendingDiffActions;
  final String activeProvider; // 'openai' o 'ollama'
  final String activeModel;
  final bool isProviderOnline;

  AIChatState({
    required this.messages,
    this.isLoading = false,
    this.pendingDiffActions,
    this.activeProvider = 'ollama',
    this.activeModel = 'llama3.1:8b',
    this.isProviderOnline = false,
  });

  AIChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    List<DiffAction>? pendingDiffActions,
    String? activeProvider,
    String? activeModel,
    bool? isProviderOnline,
    bool clearPendingDiff = false,
  }) {
    return AIChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      pendingDiffActions: clearPendingDiff ? null : (pendingDiffActions ?? this.pendingDiffActions),
      activeProvider: activeProvider ?? this.activeProvider,
      activeModel: activeModel ?? this.activeModel,
      isProviderOnline: isProviderOnline ?? this.isProviderOnline,
    );
  }
}

final aiChatProvider = StateNotifierProvider<AIChatNotifier, AIChatState>((ref) {
  return AIChatNotifier(ref);
});

class AIChatNotifier extends StateNotifier<AIChatState> {
  final Ref _ref;
  final SecureStorageService _secureStorage = SecureStorageService();

  AIChatNotifier(this._ref)
      : super(AIChatState(
          messages: [
            ChatMessage(
              id: 'msg_welcome',
              role: MessageRole.assistant,
              content: '¡Hola! Soy **NEXUS AI**, tu asistente académico agéntico.\n\nPuedo crear tareas, reordenar tu Kanban, calcular notas en el simulador mexicano (0-10) o **importar tu horario completo** si pegas el texto o subes una foto. ¿Qué deseas hacer hoy?',
              timestamp: DateTime.now(),
            ),
          ],
        )) {
    _initSettings();
  }

  Future<void> _initSettings() async {
    final provider = await _secureStorage.getSelectedProvider();
    final model = await _secureStorage.getSelectedModel();
    state = state.copyWith(activeProvider: provider, activeModel: model);
    await testConnection();
  }

  Future<bool> testConnection() async {
    final adapter = await _getAdapter();
    final isOnline = await adapter.testConnection();
    state = state.copyWith(isProviderOnline: isOnline);
    return isOnline;
  }

  Future<AIProviderAdapter> _getAdapter() async {
    final providerType = await _secureStorage.getSelectedProvider();
    if (providerType == 'openai') {
      final apiKey = (await _secureStorage.getOpenAiKey()) ?? '';
      return OpenAIAdapter(apiKey: apiKey);
    } else {
      final endpoint = await _secureStorage.getOllamaEndpoint();
      final model = await _secureStorage.getSelectedModel();
      return OllamaAdapter(endpointUrl: endpoint, defaultModel: model);
    }
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(
      id: 'msg_${const Uuid().v4().substring(0, 8)}',
      role: MessageRole.user,
      content: text,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
    );

    try {
      final subjects = _ref.read(subjectsProvider);
      final tasks = _ref.read(tasksProvider);
      final grades = _ref.read(gradesProvider);
      final schedule = _ref.read(scheduleProvider);
      final gpa = _ref.read(gradesProvider.notifier).calculateOverallGPA();

      final systemPrompt = AIAgentService.buildSystemPrompt(
        subjects: subjects,
        tasks: tasks,
        grades: grades,
        schedule: schedule,
        currentGPA: gpa,
      );

      final adapter = await _getAdapter();
      final response = await adapter.sendMessage(
        history: state.messages,
        systemPrompt: systemPrompt,
        model: state.activeModel,
      );

      if (response.isSuccess) {
        List<DiffAction>? diffs;
        if (response.toolCalls.isNotEmpty) {
          diffs = AIAgentService.convertToolCallsToDiffActions(
            toolCalls: response.toolCalls,
            currentSubjects: subjects,
          );
        }

        final assistantMsg = ChatMessage(
          id: 'msg_${const Uuid().v4().substring(0, 8)}',
          role: MessageRole.assistant,
          content: response.content.isNotEmpty
              ? response.content
              : (diffs != null && diffs.isNotEmpty
                  ? 'He preparado ${diffs.length} acciones sugeridas. Por favor revisa y aprueba los cambios:'
                  : 'Listo.'),
          timestamp: DateTime.now(),
          suggestedActions: diffs,
        );

        state = state.copyWith(
          messages: [...state.messages, assistantMsg],
          isLoading: false,
          pendingDiffActions: (diffs != null && diffs.isNotEmpty) ? diffs : null,
        );
      } else {
        final errorMsg = ChatMessage(
          id: 'msg_${const Uuid().v4().substring(0, 8)}',
          role: MessageRole.assistant,
          content: '⚠️ ${response.errorMessage ?? "Error de comunicación con el motor de IA."}',
          timestamp: DateTime.now(),
          isError: true,
        );
        state = state.copyWith(
          messages: [...state.messages, errorMsg],
          isLoading: false,
        );
      }
    } catch (e) {
      final errorMsg = ChatMessage(
        id: 'msg_${const Uuid().v4().substring(0, 8)}',
        role: MessageRole.assistant,
        content: '⚠️ Ocurrió una excepción al procesar la solicitud: $e',
        timestamp: DateTime.now(),
        isError: true,
      );
      state = state.copyWith(
        messages: [...state.messages, errorMsg],
        isLoading: false,
      );
    }
  }

  /// Ejecuta las acciones aprobadas por el estudiante en la base de datos y estado local
  Future<void> executeApprovedActions(List<DiffAction> approvedActions) async {
    for (final action in approvedActions) {
      switch (action.type) {
        case DiffActionType.createTask:
          final p = action.payload;
          final subName = p['subjectName'] as String?;
          final sub = subName != null ? _ref.read(subjectsProvider.notifier).findByName(subName) : null;
          await _ref.read(tasksProvider.notifier).addTask(
                subjectId: sub?.id,
                title: p['title'] ?? 'Tarea',
                dueDate: DateTime.parse(p['dueDate']),
                priority: p['priority'] ?? 'media',
                subtasks: (p['subtasks'] as List?)
                        ?.map((s) => SubtaskItem(title: s.toString()))
                        .toList() ??
                    [],
              );
          break;

        case DiffActionType.recordGrade:
          final p = action.payload;
          final subName = p['subjectName'] as String;
          final sub = _ref.read(subjectsProvider.notifier).findByName(subName) ??
              await _ref.read(subjectsProvider.notifier).addSubject(name: subName);

          await _ref.read(gradesProvider.notifier).addGrade(
                subjectId: sub.id,
                periodOrRubro: p['periodOrRubro'] ?? 'Parcial',
                score: (p['score'] as num).toDouble(),
                weightPercentage: (p['weightPercentage'] as num?)?.toDouble() ?? 0.0,
              );
          break;

        case DiffActionType.reorderTasks:
          final criterion = action.payload['criterio'] ?? 'fecha_limite';
          _ref.read(tasksProvider.notifier).reorderTasksByCriteria(criterion);
          break;

        case DiffActionType.bulkImportSchedule:
          final p = action.payload;
          final subName = p['subjectName'] as String;
          final classroom = p['classroom'] as String? ?? '';
          final blocks = (p['blocks'] as List?) ?? [];

          final sub = await _ref.read(subjectsProvider.notifier).addSubject(
                name: subName,
                classroom: classroom,
              );

          for (final b in blocks) {
            await _ref.read(scheduleProvider.notifier).addBlock(
                  subjectId: sub.id,
                  subjectName: sub.name,
                  dayOfWeek: b['dayOfWeek'],
                  startHour: b['startHour'],
                  endHour: b['endHour'],
                  classroom: b['classroom'] ?? classroom,
                );
          }
          break;

        case DiffActionType.addScheduleBlock:
          final p = action.payload;
          final subName = p['subjectName'] as String;
          final sub = _ref.read(subjectsProvider.notifier).findByName(subName) ??
              await _ref.read(subjectsProvider.notifier).addSubject(name: subName);

          await _ref.read(scheduleProvider.notifier).addBlock(
                subjectId: sub.id,
                subjectName: sub.name,
                dayOfWeek: p['dayOfWeek'],
                startHour: p['startHour'],
                endHour: p['endHour'],
                classroom: p['classroom'] ?? '',
              );
          break;

        default:
          break;
      }
    }

    // Mensaje de confirmación
    final confirmMsg = ChatMessage(
      id: 'msg_${const Uuid().v4().substring(0, 8)}',
      role: MessageRole.assistant,
      content: '✅ Se han ejecutado exitosamente **${approvedActions.length} modificaciones** en tus materias y tareas locales.',
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      messages: [...state.messages, confirmMsg],
      clearPendingDiff: true,
    );
  }

  void dismissPendingDiff() {
    state = state.copyWith(clearPendingDiff: true);
  }
}
