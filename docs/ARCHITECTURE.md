# Arquitectura Técnica del Gestor Escolar

Este documento describe la arquitectura modular basada en **Feature-Driven Clean Architecture** y **Riverpod 2.x** implementada en el proyecto.

---

## 1. Diagrama de Capas de la Aplicación

```
┌────────────────────────────────────────────────────────┐
│                   Capa de Presentación                  │
│  (Widgets Neo-Brutalistas, CustomPainters, Shaders 3D) │
└───────────────────────────┬────────────────────────────┘
                            │ (Escucha y emite estados)
┌───────────────────────────▼────────────────────────────┐
│               Capa de Lógica y Estado                  │
│       (Riverpod StateNotifiers por Característica)     │
│   • SubjectsNotifier        • TasksNotifier            │
│   • GradesNotifier          • ScheduleNotifier         │
│   • AIChatNotifier (Tool Calling & Diff Dispatcher)    │
└──────────────┬────────────────────────────┬────────────┘
               │                            │
┌──────────────▼────────────┐ ┌─────────────▼────────────┐
│      Motor de IA          │ │   Persistencia On-Device  │
│ • AIProviderAdapter       │ │ • AppDatabase (SQLite)   │
│ • OpenAI & Ollama Clients │ │ • SecureStorageService   │
│ • OCR Service (ML Kit)    │ │ • LocalNotificationSvc   │
└───────────────────────────┘ └──────────────────────────┘
```

---

## 2. Principios de Privacidad y Modelo 100% Offline

1. **Aislamiento Total de Datos Estudiantiles:**
   Todas las materias, tareas, notas y horarios se almacenan exclusivamente en la base de datos local SQLite (`gestor_escolar_v1.db`) dentro del sandbox de la app Android.
2. **Cero Telemetría:**
   Ningún dato escolar es transmitido a servidores remotos a menos que el usuario consulte deliberadamente al asistente de IA en la nube (OpenAI) mediante su propia llave API (BYOK). Si usa **Ollama Local**, todo el ciclo ocurre dentro de la red local del estudiante.
3. **Cifrado de Credenciales:**
   Las API keys y la configuración de seguridad biométrica se protegen mediante `EncryptedSharedPreferences` en Android vía `flutter_secure_storage`.
