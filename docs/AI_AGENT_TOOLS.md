# Arquitectura del Motor de IA Agéntica & Tool Calling

**NEXUS AI** utiliza una capa de abstracción agéntica (*AI Provider Adapter*) compatible con el estándar de Function/Tool Calling de **OpenAI** y **Ollama Local** (ej. Llama 3.1 8B, Qwen2.5 7B, LLaVA).

---

## 1. Patrón de Ejecución "Human-In-The-Loop"

Para evitar que la IA modifique datos críticos del estudiante (como calificaciones o fechas de entrega) sin supervisión, todas las llamadas a herramientas (*tool_calls*) son interceptadas por la app y presentadas en un **Modal de Diff Interactivo**:

```
[Prompt del Usuario] 
        ↓
[LLM (OpenAI / Ollama)] ──(tool_calls JSON)──→ [Diff Engine]
                                                     ↓
                                         [Modal Visual con Checkboxes]
                                                     ↓
                                           [Aprobación del Alumno]
                                                     ↓
                                       [(Base de Datos Local SQLite)]
```

---

## 2. Herramientas Registradas (JSON Schema)

### 1. `importar_y_estructurar_horario`
Interpreta texto plano u output OCR de un horario universitario y propone la creación automática de materias, profesores, aulas y bloques semanales.

```json
{
  "name": "importar_y_estructurar_horario",
  "description": "Interpreta texto u output OCR de un horario universitario y propone la creación automática de materias y bloques semanales.",
  "parameters": {
    "type": "object",
    "properties": {
      "texto_horario": {"type": "string", "description": "Texto del horario o salida OCR."},
      "periodo": {"type": "string", "description": "Periodo académico (ej. Ago-Dic 2026)."}
    },
    "required": ["texto_horario"]
  }
}
```

### 2. `crear_tarea`
Crea una nueva tarea vinculada a una materia con fecha límite, prioridad y checklist de subtareas.

```json
{
  "name": "crear_tarea",
  "description": "Crea una nueva tarea académica vinculada a una materia.",
  "parameters": {
    "type": "object",
    "properties": {
      "titulo": {"type": "string"},
      "materia": {"type": "string"},
      "fecha_limite": {"type": "string", "description": "ISO 8601 (YYYY-MM-DDTHH:MM:SS)"},
      "prioridad": {"type": "string", "enum": ["alta", "media", "baja"]},
      "subtareas": {"type": "array", "items": {"type": "string"}}
    },
    "required": ["titulo", "materia", "fecha_limite"]
  }
}
```

### 3. `reorganizar_tareas_por_urgencia`
Reordena las tareas del tablero Kanban según fechas límite o proximidad de exámenes.

### 4. `registrar_calificacion`
Almacena calificaciones parciales en escala 0.0 a 10.0 con rubros y ponderaciones.

### 5. `calcular_simulador_aprobacion`
Calcula la calificación requerida para aprobar una materia a partir de los parciales acumulados.

### 6. `agregar_clase_horario`
Añade un bloque de clase semanal validando previamente que no existan colisiones de horario.

### 7. `generar_resumen_semanal`
Genera un análisis de carga semanal, materias en riesgo y plan de estudio.

---

## 3. Pipeline de Escaneo de Horarios por Imagen (OCR & Visión)

1. **Escaneo On-Device con Google ML Kit:** Extrae el texto de la imagen del horario de forma 100% offline y gratuita.
2. **Estructuración Semántica:** El texto extraído es procesado por la tool `importar_y_estructurar_horario`.
3. **Visión Multimodal (Opcional):** Si el usuario utiliza `gpt-4o` o `llama3.2-vision` en Ollama, la imagen en base64 se envía directamente para interpretación visual de cuadrículas complejas.
