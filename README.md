# ⚡ NEXUS Academic // Gestor Escolar Universitario con IA Agéntica

> **Aplicación Android de alto rendimiento adaptada específicamente al Sistema Universitario Mexicano (0.0 - 10.0), con Asistente de IA Agéntica (Ollama / OpenAI), Escaneo de Horarios por Imagen/OCR y Arquitectura 100% Offline-First.**

[![Flutter](https://img.shields.io/badge/Flutter-3.19%2B-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Android](https://img.shields.io/badge/Android-SDK%2034%2B-3DDC84?style=for-the-badge&logo=android&logoColor=white)](https://developer.android.com)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%202.x-black?style=for-the-badge)](https://riverpod.dev)
[![Ollama](https://img.shields.io/badge/AI-Ollama%20Local-white?style=for-the-badge&logo=ollama&logoColor=black)](https://ollama.com)
[![OpenAI](https://img.shields.io/badge/AI-OpenAI%20Tools-412991?style=for-the-badge&logo=openai&logoColor=white)](https://platform.openai.com)
[![Design](https://img.shields.io/badge/Design-Stitch%20Neo--Academic-FF2E9A?style=for-the-badge)](https://stitch.design)

---

## 🌟 Características Principales

### 1. 🇲🇽 Motor de Calificaciones Universitario Mexicano (0.0 – 10.0)
* **Ponderaciones Dinámicas:** Registro de 1er Parcial, 2do Parcial, 3er Parcial, Tareas, Exámenes y Proyectos con peso porcentual.
* **Simulador Matemático "¿Qué necesito para aprobar?":** Calcula exactamente la nota mínima requerida en parciales restantes para asegurar la materia y prevenir exámenes extraordinarios.
* **Diagnósticos Visuales:** Alertas cromáticas de estatus (*Asegurado, Regular, Alto Riesgo, Extraordinario*).

### 2. 🤖 Asistente de IA Agéntica con Tool Calling & Diff Interactivo
* **Soporte Dual de Proveedores (BYOK):** Funciona con **Ollama Local** (Llama 3.1 8B, Qwen2.5 7B en tu propia PC/LAN sin conexión a internet) o **OpenAI** (GPT-4o-mini).
* **Patrón Human-In-The-Loop:** La IA nunca muta datos a ciegas; genera un **Diff visual con checkboxes** para que el alumno apruebe o descarte los cambios propuestos.
* **Importación Inteligente de Horarios:** Pega el texto de tu horario o lista de materias y el agente estructurará automáticamente todas tus materias, profesores, aulas y bloques semanales.

### 3. 📸 Escáner de Horarios por Imagen (OCR On-Device)
* **Google ML Kit Text Recognition:** Toma una foto a tu horario impreso o sube una captura de pantalla de tu portal universitario (SICE, SIAE, Banner) para extraer automáticamente las asignaturas y horas de forma 100% local y offline.

### 4. 🗂️ Suite Académica Completa
* **Dashboard Hero:** KPIs de promedio general, créditos SATCA, agenda del día y pendientes urgentes.
* **Tablero Kanban:** Gestión ágil de tareas con columnas (*Por Hacer / En Proceso / Listo*), prioridades por color y checklists interactivos.
* **Horario Semanal con Detector de Colisiones:** Cuadrícula de clases de lunes a sábado con validación de cruces.
* **Seguridad Biométrica:** Desbloqueo local por huella dactilar / sensor biométrico.

### 5. 🎨 Diseño Neo-Academic Maximalism (Stitch)
* Paleta: `Deep Void (#0A0A0F)`, `Electric Blue (#1E3FE8)`, `Magenta Pink (#FF2E9A)` y `Cyber Purple (#7B1FA2)`.
* Tipografía: `Anton` (titulares condensados bold), `Hanken Grotesk` (cuerpo) y `JetBrains Mono` (utilidad y logs).
* Brutalismo con bordes rígidos de 2px, sombras duras offset 4x4 y blobs metálicos 3D con shaders procedimentales.

---

## 🏗️ Arquitectura del Proyecto

```
lib/
├── core/
│   ├── ai/                      # Motor agéntico, adaptadores OpenAI/Ollama y tools
│   ├── database/                # SQLite local (AppDatabase) y Secure Storage
│   ├── ocr/                     # Escáner OCR de horarios con ML Kit
│   ├── theme/                   # Tokens de Stitch, componentes y blob painters
│   └── utils/                   # Calculador mexicano (0-10) y detector de colisiones
├── features/
│   ├── navigation/              # Bottom Nav Bar maximalista + FAB esférico 3D
│   ├── auth/                    # Desbloqueo biométrico local
│   ├── dashboard/               # Hero de promedio y resumen ejecutivo
│   ├── subjects/                # CRUD de materias y avance curricular
│   ├── tasks/                   # Tablero Kanban interactivo y subtareas
│   ├── grades/                  # Parciales y Simulador "¿Qué necesito?"
│   ├── schedule/                # Horario semanal y escáner de fotos/OCR
│   ├── ai_hub/                  # Chat conversacional y modal de Diff
│   └── settings/                # Ajustes de IA (Ollama LAN / OpenAI)
└── main.dart
```

---

## 🚀 Inicio Rápido (Setup)

Consulta la documentación completa en la carpeta [`/docs`](docs/):

1. **[Guía de Instalación y Ejecución en Android](docs/SETUP.md)**
2. **[Arquitectura Técnica y Principios de Privacidad](docs/ARCHITECTURE.md)**
3. **[Especificación de Herramientas Agénticas (Tool Calling & OCR)](docs/AI_AGENT_TOOLS.md)**
4. **[Sistema de Evaluación Universitario Mexicano](docs/MEXICAN_GRADING_SYSTEM.md)**
5. **[Guía del Sistema de Diseño (Neo-Academic Maximalism)](docs/DESIGN_SYSTEM.md)**

```bash
# 1. Clonar el repositorio
git clone https://github.com/Hectorajm2001/gestor-escolar-ai.git

# 2. Instalar dependencias
flutter pub get

# 3. Ejecutar en Android
flutter run
```

---

## 🔒 Privacidad y Datos 100% On-Device

Este proyecto garantiza que ningún dato académico (calificaciones, notas, materias, horarios) salga del dispositivo del estudiante a bases de datos de terceros. Todo se almacena localmente en SQLite cifrado y aislado.

---

Desarrollado con ❤️ para la comunidad universitaria de México.
