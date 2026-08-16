/// Definición de herramientas (Tools) agénticas en formato JSON Schema compatible con OpenAI y Ollama
class AcademicTools {
  static List<Map<String, dynamic>> getAllTools() {
    return [
      {
        'type': 'function',
        'function': {
          'name': 'importar_y_estructurar_horario',
          'description': 'Interpreta texto u output OCR de un horario universitario y propone la creación automática de materias, profesores, aulas y bloques semanales.',
          'parameters': {
            'type': 'object',
            'properties': {
              'texto_horario': {
                'type': 'string',
                'description': 'El texto plano o extraído por OCR del horario universitario.',
              },
              'periodo': {
                'type': 'string',
                'description': 'El periodo académico (ej. "Ago-Dic 2026" o "Ene-Jun 2026").',
              }
            },
            'required': ['texto_horario'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'crear_tarea',
          'description': 'Crea una nueva tarea o entrega académica vinculada a una materia.',
          'parameters': {
            'type': 'object',
            'properties': {
              'titulo': {
                'type': 'string',
                'description': 'Título o descripción breve de la tarea.',
              },
              'materia': {
                'type': 'string',
                'description': 'Nombre o código de la materia correspondiente.',
              },
              'fecha_limite': {
                'type': 'string',
                'description': 'Fecha y hora límite en formato ISO 8601 (YYYY-MM-DDTHH:MM:SS).',
              },
              'prioridad': {
                'type': 'string',
                'enum': ['alta', 'media', 'baja'],
                'description': 'Nivel de prioridad de la tarea.',
              },
              'subtareas': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': 'Lista opcional de subtareas o checklist.',
              }
            },
            'required': ['titulo', 'materia', 'fecha_limite'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'reorganizar_tareas_por_urgencia',
          'description': 'Reordena y prioriza las tareas en el tablero Kanban según la proximidad de entrega o dificultad.',
          'parameters': {
            'type': 'object',
            'properties': {
              'criterio': {
                'type': 'string',
                'enum': ['fecha_limite', 'prioridad_y_peso', 'materia_critica'],
                'description': 'El criterio de reorganización sugerido.',
              }
            },
            'required': ['criterio'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'registrar_calificacion',
          'description': 'Registra una calificación (0.0 a 10.0) para un parcial o rubro de evaluación en una materia.',
          'parameters': {
            'type': 'object',
            'properties': {
              'materia': {
                'type': 'string',
                'description': 'Nombre o código de la materia.',
              },
              'periodo_o_rubro': {
                'type': 'string',
                'description': 'Ej. "1er Parcial", "2do Parcial", "Tareas", "Examen Ordinario".',
              },
              'calificacion': {
                'type': 'number',
                'description': 'Calificación obtenida en escala 0.0 a 10.0.',
              },
              'peso_porcentaje': {
                'type': 'number',
                'description': 'Porcentaje de peso en la calificación final (ej. 30 para 30%).',
              }
            },
            'required': ['materia', 'periodo_o_rubro', 'calificacion'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'calcular_simulador_aprobacion',
          'description': 'Calcula matemáticamente cuánto necesita obtener el estudiante en las evaluaciones restantes para aprobar la materia o alcanzar un promedio meta.',
          'parameters': {
            'type': 'object',
            'properties': {
              'materia': {
                'type': 'string',
                'description': 'Nombre de la materia a simular.',
              },
              'meta_promedio': {
                'type': 'number',
                'description': 'Promedio deseado (ej. 6.0 para aprobación mínima, o 8.5 para beca).',
              }
            },
            'required': ['materia'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'agregar_clase_horario',
          'description': 'Añade un bloque de clase semanal para una materia en un día y horario específico.',
          'parameters': {
            'type': 'object',
            'properties': {
              'materia': {'type': 'string'},
              'dia': {
                'type': 'integer',
                'description': '1 = Lunes, 2 = Martes, 3 = Miércoles, 4 = Jueves, 5 = Viernes, 6 = Sábado',
              },
              'hora_inicio': {'type': 'string', 'description': 'Formato HH:MM (ej. 07:00)'},
              'hora_fin': {'type': 'string', 'description': 'Formato HH:MM (ej. 08:30)'},
              'aula': {'type': 'string', 'description': 'Aula o laboratorio asignado'},
            },
            'required': ['materia', 'dia', 'hora_inicio', 'hora_fin'],
          },
        },
      },
      {
        'type': 'function',
        'function': {
          'name': 'generar_resumen_semanal',
          'description': 'Genera un resumen analítico con la carga de tareas de la semana, materias con promedios en riesgo y recomendaciones de estudio.',
          'parameters': {
            'type': 'object',
            'properties': {
              'enfoque': {
                'type': 'string',
                'enum': ['general', 'tareas_urgentes', 'alertas_calificaciones'],
              }
            },
          },
        },
      }
    ];
  }
}
