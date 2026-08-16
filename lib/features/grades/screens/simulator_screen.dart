import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/utils/grade_calculator.dart';
import '../../subjects/providers/subjects_provider.dart';
import '../providers/grades_provider.dart';

class SimulatorScreen extends ConsumerStatefulWidget {
  final String? initialSubjectId;

  const SimulatorScreen({super.key, this.initialSubjectId});

  @override
  ConsumerState<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends ConsumerState<SimulatorScreen> {
  String? _selectedSubjectId;
  double _targetPassingGrade = 6.0; // 6.0 estándar en México
  double _remainingWeight = 30.0; // 30% restante (ej. 3er parcial)

  @override
  void initState() {
    super.initState();
    _selectedSubjectId = widget.initialSubjectId;
  }

  @override
  Widget build(BuildContext context) {
    final subjects = ref.watch(subjectsProvider);
    if (_selectedSubjectId == null && subjects.isNotEmpty) {
      _selectedSubjectId = subjects.first.id;
    }

    final gradesNotifier = ref.watch(gradesProvider.notifier);
    SimulatorResult? result;

    if (_selectedSubjectId != null) {
      result = gradesNotifier.runSimulator(
        subjectId: _selectedSubjectId!,
        targetPassingGrade: _targetPassingGrade,
        remainingWeight: _remainingWeight,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Text('SIMULADOR // ¿QUÉ NECESITO?', style: AppTypography.headlineSm),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PREDICCIÓN MATEMÁTICA DE CALIFICACIONES', style: AppTypography.labelCaps),
              const SizedBox(height: 12),

              // Selector de Materia
              if (subjects.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    border: Border.all(color: AppColors.magentaPink, width: 2.0),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedSubjectId,
                      isExpanded: true,
                      dropdownColor: AppColors.surfaceContainerHigh,
                      style: AppTypography.bodyLg.copyWith(color: Colors.white),
                      items: subjects.map((s) {
                        return DropdownMenuItem(
                          value: s.id,
                          child: Text('${s.name} (${s.code})'),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedSubjectId = val),
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              // Parámetro: Calificación Meta (0.0 a 10.0)
              NeoCard(
                shadowColor: AppColors.electricBlue,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('CALIFICACIÓN META / APROBATORIA:', style: AppTypography.labelCaps),
                        Text(
                          _targetPassingGrade.toStringAsFixed(1),
                          style: AppTypography.headlineSm.copyWith(color: AppColors.electricBlueTint),
                        ),
                      ],
                    ),
                    Slider(
                      value: _targetPassingGrade,
                      min: 6.0,
                      max: 10.0,
                      divisions: 40,
                      activeColor: AppColors.electricBlue,
                      inactiveColor: AppColors.surfaceContainerLowest,
                      onChanged: (val) => setState(() => _targetPassingGrade = val),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('6.0 (Aprobación SEP)', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                        Text('8.0 (Beca/Posgrado)', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                        Text('10.0 (Perfecto)', style: AppTypography.labelCaps.copyWith(fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Parámetro: Peso del Parcial Restante (0 a 100%)
              NeoCard(
                shadowColor: AppColors.magentaPink,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('PESO DE EVALUACIONES PENDIENTES:', style: AppTypography.labelCaps),
                        Text(
                          '${_remainingWeight.toInt()}%',
                          style: AppTypography.headlineSm.copyWith(color: AppColors.magentaPink),
                        ),
                      ],
                    ),
                    Slider(
                      value: _remainingWeight,
                      min: 5.0,
                      max: 80.0,
                      divisions: 15,
                      activeColor: AppColors.magentaPink,
                      inactiveColor: AppColors.surfaceContainerLowest,
                      onChanged: (val) => setState(() => _remainingWeight = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tarjeta de Diagnóstico y Resultado Matemático
              if (result != null) _buildResultDiagnosisCard(result),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultDiagnosisCard(SimulatorResult result) {
    Color cardColor;
    String statusTitle;

    switch (result.status) {
      case AcademicStatus.alreadyPassed:
      case AcademicStatus.approved:
        cardColor = AppColors.gradeSafe;
        statusTitle = '¡MATERIA ASEGURADA!';
        break;
      case AcademicStatus.safe:
        cardColor = AppColors.gradeSafe;
        statusTitle = 'OBJETIVO ALCANZABLE';
        break;
      case AcademicStatus.moderateEffort:
        cardColor = AppColors.gradeWarning;
        statusTitle = 'EXIGENCIA MODERADA';
        break;
      case AcademicStatus.highRisk:
        cardColor = AppColors.magentaPink;
        statusTitle = 'ZONA DE ALTO RIESGO';
        break;
      case AcademicStatus.failedNeedsExtra:
        cardColor = const Color(0xFFFF1744);
        statusTitle = 'REQUIERE EXTRAORDINARIO';
        break;
    }

    return NeoCard(
      shadowColor: cardColor,
      borderColor: cardColor,
      backgroundColor: AppColors.surfaceContainerHigh,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(statusTitle, style: AppTypography.labelCaps.copyWith(color: cardColor, fontSize: 12)),
              Text('PROMEDIO ACUMULADO: ${result.currentAverage}', style: AppTypography.labelCaps.copyWith(fontSize: 10)),
            ],
          ),
          const SizedBox(height: 12),
          Text('CALIFICACIÓN REQUERIDA EN LO RESTANTE:', style: AppTypography.labelCaps),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                result.requiredGrade > 0 ? result.requiredGrade.toStringAsFixed(1) : '0.0',
                style: AppTypography.displayXl.copyWith(color: cardColor, fontSize: 52),
              ),
              const SizedBox(width: 8),
              Text('/ 10.0', style: AppTypography.headlineSm.copyWith(color: AppColors.onSurfaceVariant)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              border: Border.all(color: cardColor.withOpacity(0.5), width: 1.0),
            ),
            child: Text(
              result.message,
              style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
