import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/app_components.dart';
import '../../../core/ocr/ocr_service.dart';
import '../../../core/utils/schedule_parser.dart';
import '../../subjects/providers/subjects_provider.dart';
import '../providers/schedule_provider.dart';

class ScheduleScannerScreen extends ConsumerStatefulWidget {
  const ScheduleScannerScreen({super.key});

  @override
  ConsumerState<ScheduleScannerScreen> createState() => _ScheduleScannerScreenState();
}

class _ScheduleScannerScreenState extends ConsumerState<ScheduleScannerScreen> {
  final OcrService _ocrService = OcrService();
  File? _selectedImage;
  bool _isProcessing = false;
  List<ParsedSubjectSchedule> _detectedSubjects = [];
  String _ocrRawText = '';
  String? _errorMessage;

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }

  Future<void> _pickAndScan(ImageSource source) async {
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {
      final image = await _ocrService.pickScheduleImage(source: source);
      if (image == null) {
        setState(() => _isProcessing = false);
        return;
      }

      setState(() => _selectedImage = image);

      // Procesamiento OCR 100% On-Device
      final result = await _ocrService.scanScheduleFromImage(image);

      setState(() {
        _isProcessing = false;
        _ocrRawText = result.rawText;
        _detectedSubjects = result.parsedSubjects;
        if (!result.success) {
          _errorMessage = result.errorMessage;
        }
      });
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _errorMessage = 'Error: $e';
      });
    }
  }

  Future<void> _importAllDetectedSubjects() async {
    for (final parsed in _detectedSubjects) {
      final sub = await ref.read(subjectsProvider.notifier).addSubject(
            name: parsed.subjectName,
            code: parsed.code ?? '',
            teacher: parsed.teacher ?? '',
            classroom: parsed.classroom ?? '',
            credits: parsed.credits,
          );

      for (final block in parsed.blocks) {
        await ref.read(scheduleProvider.notifier).addBlock(
              subjectId: sub.id,
              subjectName: sub.name,
              dayOfWeek: block.dayOfWeek,
              startHour: block.startHour,
              endHour: block.endHour,
              classroom: block.classroom.isNotEmpty ? block.classroom : (parsed.classroom ?? ''),
            );
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Se importaron ${_detectedSubjects.length} materias con sus horarios!'),
          backgroundColor: AppColors.gradeSafe,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Text('ESCANEAR HORARIO (FOTO / OCR)', style: AppTypography.headlineSm),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.onSurface),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('RECONOCIMIENTO DE HORARIO POR IMAGEN // OCR ON-DEVICE', style: AppTypography.labelCaps),
              const SizedBox(height: 12),

              // Botones de selección Cámara / Galería
              Row(
                children: [
                  Expanded(
                    child: NeoButton(
                      label: 'TOMAR FOTO',
                      icon: Icons.camera_alt_outlined,
                      onPressed: () => _pickAndScan(ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeoButton(
                      label: 'DE GALERÍA',
                      icon: Icons.photo_library_outlined,
                      isSecondary: true,
                      onPressed: () => _pickAndScan(ImageSource.gallery),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_isProcessing)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(color: AppColors.magentaPink),
                        const SizedBox(height: 14),
                        Text('ESCANEANDO IMAGEN CON ML KIT (OFFLINE)...', style: AppTypography.labelCaps),
                      ],
                    ),
                  ),
                ),

              if (_errorMessage != null)
                NeoCard(
                  shadowColor: AppColors.magentaPink,
                  borderColor: AppColors.magentaPink,
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber, color: AppColors.magentaPink),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_errorMessage!, style: AppTypography.bodySm.copyWith(color: AppColors.magentaPink)),
                      ),
                    ],
                  ),
                ),

              if (_selectedImage != null && !_isProcessing) ...[
                const SizedBox(height: 12),
                Container(
                  height: 160,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.electricBlue, width: 2.0),
                  ),
                  child: Image.file(_selectedImage!, fit: BoxFit.cover),
                ),
                const SizedBox(height: 16),
              ],

              if (_detectedSubjects.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('MATERIAS DETECTADAS (${_detectedSubjects.length})', style: AppTypography.headlineSm),
                    NeoButton(
                      label: 'IMPORTAR TODO',
                      height: 36,
                      onPressed: _importAllDetectedSubjects,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ..._detectedSubjects.map((sub) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: NeoCard(
                      shadowColor: AppColors.electricBlue,
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sub.subjectName, style: AppTypography.headlineSm.copyWith(fontSize: 16)),
                          if (sub.classroom != null) Text('Aula: ${sub.classroom}', style: AppTypography.bodySm),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: sub.blocks.map((b) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                color: AppColors.surfaceContainerLowest,
                                child: Text(
                                  'Día ${b.dayOfWeek} (${b.startHour} - ${b.endHour})',
                                  style: AppTypography.labelCaps.copyWith(fontSize: 9, color: AppColors.magentaPink),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],

              if (_ocrRawText.isNotEmpty && _detectedSubjects.isEmpty && !_isProcessing) ...[
                Text('TEXTO OCR BRUTO DETECTADO:', style: AppTypography.labelCaps),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  color: AppColors.surfaceContainerLowest,
                  child: Text(_ocrRawText, style: AppTypography.codeMono.copyWith(fontSize: 11)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
