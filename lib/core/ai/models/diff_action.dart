/// Tipo de mutación propuesta por el agente de IA
enum DiffActionType {
  createSubject,
  updateSubject,
  deleteSubject,
  createTask,
  updateTask,
  deleteTask,
  reorderTasks,
  recordGrade,
  addScheduleBlock,
  bulkImportSchedule,
}

/// Representa una acción unitaria propuesta por el LLM antes de ser aprobada por el estudiante
class DiffAction {
  final String id;
  final DiffActionType type;
  final String title;
  final String description;
  final Map<String, dynamic> payload;
  final Map<String, dynamic>? previousState; // Para mostrar diff antes/después
  bool isSelected;

  DiffAction({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.payload,
    this.previousState,
    this.isSelected = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'description': description,
        'payload': payload,
        'previousState': previousState,
        'isSelected': isSelected,
      };

  factory DiffAction.fromJson(Map<String, dynamic> json) {
    return DiffAction(
      id: json['id'],
      type: DiffActionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DiffActionType.createTask,
      ),
      title: json['title'],
      description: json['description'],
      payload: json['payload'] ?? {},
      previousState: json['previousState'],
      isSelected: json['isSelected'] ?? true,
    );
  }
}
