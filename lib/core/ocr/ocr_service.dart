import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../utils/schedule_parser.dart';

/// Servicio de Reconocimiento Óptico de Caracteres (OCR) 100% On-Device y Local
class OcrService {
  final ImagePicker _picker = ImagePicker();
  final TextRecognizer _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Captura una foto con la cámara o selecciona de la galería
  Future<File?> pickScheduleImage({required ImageSource source}) async {
    final pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
    );
    if (pickedFile == null) return null;
    return File(pickedFile.path);
  }

  /// Procesa la imagen del horario localmente en el dispositivo
  Future<OcrScheduleResult> scanScheduleFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      final rawText = recognizedText.text;
      if (rawText.trim().isEmpty) {
        return OcrScheduleResult(
          rawText: '',
          parsedSubjects: [],
          success: false,
          errorMessage: 'No se detectó texto legible en la imagen del horario.',
        );
      }

      // Parsea las materias y bloques horarios
      final parsed = ScheduleParser.parseRawText(rawText);

      return OcrScheduleResult(
        rawText: rawText,
        parsedSubjects: parsed,
        success: true,
      );
    } catch (e) {
      return OcrScheduleResult(
        rawText: '',
        parsedSubjects: [],
        success: false,
        errorMessage: 'Error en el escaneo OCR: ${e.toString()}',
      );
    }
  }

  void dispose() {
    _textRecognizer.close();
  }
}

class OcrScheduleResult {
  final String rawText;
  final List<ParsedSubjectSchedule> parsedSubjects;
  final bool success;
  final String? errorMessage;

  OcrScheduleResult({
    required this.rawText,
    required this.parsedSubjects,
    required this.success,
    this.errorMessage,
  });
}
