import 'package:flutter_test/flutter_test.dart';
import 'package:gestor_escolar/core/utils/schedule_parser.dart';

void main() {
  group('ScheduleParser Tests', () {
    test('Extrae correctamente materias y horarios desde texto estándar de universidad mexicana', () {
      const sampleText = '''
HORARIO DE CLASES SEMESTRE AGO-DIC 2026

Calculo Diferencial e Integral
Lunes Miercoles Viernes 07:00 - 08:30 Aula B204

Estructuras de Datos
Martes Jueves 09:00 - 11:00 Lab 3
''';

      final parsed = ScheduleParser.parseRawText(sampleText);

      expect(parsed.length, equals(2));

      // Primera materia
      expect(parsed[0].blocks.length, equals(3)); // Lun, Mie, Vie
      expect(parsed[0].blocks[0].startHour, equals('07:00'));
      expect(parsed[0].blocks[0].endHour, equals('08:30'));

      // Segunda materia
      expect(parsed[1].blocks.length, equals(2)); // Mar, Jue
      expect(parsed[1].blocks[0].startHour, equals('09:00'));
      expect(parsed[1].blocks[0].endHour, equals('11:00'));
    });
  });
}
