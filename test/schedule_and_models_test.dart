import 'package:flutter_test/flutter_test.dart';
import 'package:parqueo_umsa/core/constants/app_constants.dart';
import 'package:parqueo_umsa/core/utils/schedule_helper.dart';
import 'package:parqueo_umsa/features/denuncias/models/tipo_infraccion.dart';

void main() {
  group('ScheduleHelper (Reglamento UMSA)', () {
    test('Docente Lunes 08:00 está permitido', () {
      final res = ScheduleHelper.evaluate(
        tipoUsuario: AppConstants.tipoDocente,
        at: DateTime(2026, 12, 7, 8, 0), // Lunes
      );
      expect(res.permitido, isTrue);
      expect(res.esNocturnoOFeriado, isFalse);
    });

    test('Administrativo Lunes 21:00 está fuera de horario (límite 20:30)', () {
      final res = ScheduleHelper.evaluate(
        tipoUsuario: AppConstants.tipoAdministrativo,
        at: DateTime(2026, 12, 7, 21, 0), // Lunes
      );
      expect(res.permitido, isFalse);
      expect(res.esNocturnoOFeriado, isTrue);
    });

    test('Estudiante Lunes 21:00 está permitido (límite 22:30)', () {
      final res = ScheduleHelper.evaluate(
        tipoUsuario: AppConstants.tipoEstudiante,
        at: DateTime(2026, 12, 7, 21, 0), // Lunes
      );
      expect(res.permitido, isTrue);
    });

    test('Sábado 18:00 está permitido, 19:00 restringido', () {
      expect(
        ScheduleHelper.evaluate(
          tipoUsuario: AppConstants.tipoDocente,
          at: DateTime(2026, 12, 12, 18, 0), // Sábado
        ).permitido,
        isTrue,
      );
      expect(
        ScheduleHelper.evaluate(
          tipoUsuario: AppConstants.tipoDocente,
          at: DateTime(2026, 12, 12, 19, 0), // Sábado
        ).permitido,
        isFalse,
      );
    });

    test('Autoridad tiene acceso tiempo completo incluso domingo', () {
      final res = ScheduleHelper.evaluate(
        tipoUsuario: AppConstants.tipoAutoridad,
        at: DateTime(2026, 12, 13, 23, 0), // Domingo
      );
      expect(res.permitido, isTrue);
    });

    test('Domingo para docente/estudiante está restringido', () {
      final res = ScheduleHelper.evaluate(
        tipoUsuario: AppConstants.tipoDocente,
        at: DateTime(2026, 12, 13, 10, 0), // Domingo
      );
      expect(res.permitido, isFalse);
      expect(res.esNocturnoOFeriado, isTrue);
    });
  });

  test('Catálogo oficial de infracciones contiene incisos a–i', () {
    final tipos = TipoInfraccion.catalogoOficial;
    expect(tipos.length, 9);
    expect(tipos.map((e) => e.codigo).toList(),
        ['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h', 'i']);
  });
}
