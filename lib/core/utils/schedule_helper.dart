import '../constants/app_constants.dart';

class ScheduleStatus {
  final bool permitido;
  final String rangoLabel;
  final String mensaje;
  final bool esNocturnoOFeriado;

  const ScheduleStatus({
    required this.permitido,
    required this.rangoLabel,
    required this.mensaje,
    required this.esNocturnoOFeriado,
  });
}

/// Evalúa el horario oficial del Reglamento de Uso de Parqueos UMSA (PDF 1 sec. 5):
/// - Lunes a Viernes:
///   - Docentes y Estudiantes: 06:30 - 22:30
///   - Administrativos: 06:30 - 20:30
///   - Autoridades: Tiempo completo (con autorización)
/// - Sábados: 06:30 - 18:30 (docentes, estudiantes, administrativos)
/// - Domingos / fuera de horario: prohibido salvo autorización escrita de Adm. Central.
class ScheduleHelper {
  ScheduleHelper._();

  static ScheduleStatus evaluate({
    String? tipoUsuario,
    DateTime? at,
  }) {
    final now = at ?? DateTime.now();
    final weekday = now.weekday; // 1=Lun .. 7=Dom
    final mins = now.hour * 60 + now.minute;

    if (tipoUsuario == AppConstants.tipoAutoridad) {
      return const ScheduleStatus(
        permitido: true,
        rangoLabel: 'Tiempo completo (Autoridad)',
        mensaje: 'Horario habilitado para autoridades académicas/administrativas.',
        esNocturnoOFeriado: false,
      );
    }

    if (weekday == DateTime.sunday) {
      return const ScheduleStatus(
        permitido: false,
        rangoLabel: 'Domingo (Cerrado)',
        mensaje:
            'Domingo sin autorización de Administración Central. Ingreso/salida restringidos.',
        esNocturnoOFeriado: true,
      );
    }

    const start = 6 * 60 + 30; // 06:30

    if (weekday == DateTime.saturday) {
      const endSat = 18 * 60 + 30; // 18:30
      final ok = mins >= start && mins <= endSat;
      return ScheduleStatus(
        permitido: ok,
        rangoLabel: 'Sábado 06:30 - 18:30',
        mensaje: ok
            ? 'Dentro del horario de sábado (06:30 a 18:30).'
            : 'Fuera del horario de sábado (06:30 a 18:30). Requiere autorización.',
        esNocturnoOFeriado: !ok,
      );
    }

    // Lunes a Viernes
    final isAdmin = tipoUsuario == AppConstants.tipoAdministrativo;
    final endWeekday = isAdmin ? (20 * 60 + 30) : (22 * 60 + 30);
    final rango = isAdmin ? 'L-V 06:30 - 20:30' : 'L-V 06:30 - 22:30';
    final ok = mins >= start && mins <= endWeekday;

    return ScheduleStatus(
      permitido: ok,
      rangoLabel: rango,
      mensaje: ok
          ? 'Dentro del horario permitido ($rango).'
          : 'Fuera de horario permitido ($rango). Posible permanencia nocturna.',
      esNocturnoOFeriado: !ok,
    );
  }
}
