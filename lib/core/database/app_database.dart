import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gestor_escolar_v1.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Materias (Subjects)
    await db.execute('''
      CREATE TABLE subjects (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        code TEXT,
        teacher TEXT,
        classroom TEXT,
        credits INTEGER NOT NULL DEFAULT 6,
        colorHex TEXT NOT NULL DEFAULT '#1E3FE8',
        semester TEXT NOT NULL DEFAULT 'Semestre Actual'
      )
    ''');

    // 2. Tareas (Tasks)
    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        subjectId TEXT,
        title TEXT NOT NULL,
        description TEXT,
        dueDate TEXT NOT NULL,
        priority TEXT NOT NULL DEFAULT 'media',
        status TEXT NOT NULL DEFAULT 'todo',
        subtasksJson TEXT,
        FOREIGN KEY (subjectId) REFERENCES subjects (id) ON DELETE SET NULL
      )
    ''');

    // 3. Calificaciones (Grades - Sistema Mexicano 0-10)
    await db.execute('''
      CREATE TABLE grades (
        id TEXT PRIMARY KEY,
        subjectId TEXT NOT NULL,
        periodOrRubro TEXT NOT NULL,
        score REAL NOT NULL,
        weightPercentage REAL NOT NULL DEFAULT 0.0,
        date TEXT NOT NULL,
        FOREIGN KEY (subjectId) REFERENCES subjects (id) ON DELETE CASCADE
      )
    ''');

    // 4. Bloques de Horario Semanal (Schedule)
    await db.execute('''
      CREATE TABLE schedule_blocks (
        id TEXT PRIMARY KEY,
        subjectId TEXT NOT NULL,
        dayOfWeek INTEGER NOT NULL,
        startHour TEXT NOT NULL,
        endHour TEXT NOT NULL,
        classroom TEXT,
        FOREIGN KEY (subjectId) REFERENCES subjects (id) ON DELETE CASCADE
      )
    ''');

    // 5. Historial del AI Hub (Chat Messages)
    await db.execute('''
      CREATE TABLE ai_messages (
        id TEXT PRIMARY KEY,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        toolName TEXT,
        suggestedActionsJson TEXT
      )
    ''');

    // Insertar datos demo iniciales del sistema universitario mexicano
    await _insertInitialSeed(db);
  }

  Future<void> _insertInitialSeed(Database db) async {
    // Materias demo
    await db.insert('subjects', {
      'id': 'sub_calculo',
      'name': 'Cálculo Diferencial e Integral',
      'code': 'MAT-101',
      'teacher': 'Dr. Roberto Mendoza',
      'classroom': 'Edif. B - Aula 204',
      'credits': 8,
      'colorHex': '#1E3FE8', // Electric Blue
      'semester': 'Ago-Dic 2026',
    });

    await db.insert('subjects', {
      'id': 'sub_prog',
      'name': 'Estructuras de Datos y Algoritmos',
      'code': 'INF-204',
      'teacher': 'M.C. Elena Garza',
      'classroom': 'Lab Computación 3',
      'credits': 10,
      'colorHex': '#FF2E9A', // Magenta Pink
      'semester': 'Ago-Dic 2026',
    });

    await db.insert('subjects', {
      'id': 'sub_fisica',
      'name': 'Física Universitaria',
      'code': 'FIS-102',
      'teacher': 'Ing. Carlos Castillo',
      'classroom': 'Edif. C - Aula 101',
      'credits': 8,
      'colorHex': '#7B1FA2', // Cyber Purple
      'semester': 'Ago-Dic 2026',
    });

    // Calificaciones demo (Escala Mexicana 0-10)
    await db.insert('grades', {
      'id': 'grd_1',
      'subjectId': 'sub_calculo',
      'periodOrRubro': '1er Parcial',
      'score': 8.5,
      'weightPercentage': 30.0,
      'date': DateTime.now().subtract(const Duration(days: 15)).toIso8601String(),
    });

    await db.insert('grades', {
      'id': 'grd_2',
      'subjectId': 'sub_calculo',
      'periodOrRubro': '2do Parcial',
      'score': 7.0,
      'weightPercentage': 30.0,
      'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
    });

    await db.insert('grades', {
      'id': 'grd_3',
      'subjectId': 'sub_prog',
      'periodOrRubro': '1er Parcial',
      'score': 9.8,
      'weightPercentage': 35.0,
      'date': DateTime.now().subtract(const Duration(days: 10)).toIso8601String(),
    });

    // Tareas demo Kanban
    await db.insert('tasks', {
      'id': 'tsk_1',
      'subjectId': 'sub_prog',
      'title': 'Implementar Árboles AVL en C++/Dart',
      'description': 'Entregar código fuente y reporte de análisis de complejidad O(log n).',
      'dueDate': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
      'priority': 'alta',
      'status': 'in_progress',
      'subtasksJson': jsonEncode([
        {'title': 'Rotaciones izquierda y derecha', 'done': true},
        {'title': 'Balanceo dinámico', 'done': false},
        {'title': 'Reporte PDF', 'done': false},
      ]),
    });

    await db.insert('tasks', {
      'id': 'tsk_2',
      'subjectId': 'sub_calculo',
      'title': 'Problemario: Integrales Trigonométricas',
      'description': 'Ejercicios 1 a 25 del Capítulo 7 de Stewart.',
      'dueDate': DateTime.now().add(const Duration(days: 4)).toIso8601String(),
      'priority': 'media',
      'status': 'todo',
      'subtasksJson': jsonEncode([
        {'title': 'Sustitución trigonométrica', 'done': false},
        {'title': 'Fracciones parciales', 'done': false},
      ]),
    });

    // Horario semanal demo
    await db.insert('schedule_blocks', {
      'id': 'sch_1',
      'subjectId': 'sub_calculo',
      'dayOfWeek': 1, // Lunes
      'startHour': '07:00',
      'endHour': '08:30',
      'classroom': 'Edif. B - 204',
    });
    await db.insert('schedule_blocks', {
      'id': 'sch_2',
      'subjectId': 'sub_calculo',
      'dayOfWeek': 3, // Miercoles
      'startHour': '07:00',
      'endHour': '08:30',
      'classroom': 'Edif. B - 204',
    });
    await db.insert('schedule_blocks', {
      'id': 'sch_3',
      'subjectId': 'sub_prog',
      'dayOfWeek': 2, // Martes
      'startHour': '09:00',
      'endHour': '11:00',
      'classroom': 'Lab Computación 3',
    });
    await db.insert('schedule_blocks', {
      'id': 'sch_4',
      'subjectId': 'sub_prog',
      'dayOfWeek': 4, // Jueves
      'startHour': '09:00',
      'endHour': '11:00',
      'classroom': 'Lab Computación 3',
    });
  }
}
