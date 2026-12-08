import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _iso = DateFormat('yyyy-MM-dd');

  static String date(DateTime? d) => d == null ? '-' : _date.format(d);
  static String dateTime(DateTime? d) => d == null ? '-' : _dateTime.format(d);
  static String time(DateTime? d) => d == null ? '-' : _time.format(d);
  static String iso(DateTime d) => _iso.format(d);

  static DateTime? parse(String? s) {
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  /// Días calendario restantes entre hoy y [vigenciaFin] en tiempo real.
  static int diasRestantesReales(DateTime? vigenciaFin) {
    if (vigenciaFin == null) return 0;
    final now = DateTime.now();
    final hoy = DateTime(now.year, now.month, now.day);
    final fin = DateTime(vigenciaFin.year, vigenciaFin.month, vigenciaFin.day);
    return fin.difference(hoy).inDays;
  }

  static String textoVigenciaRestante(DateTime? vigenciaFin, {String? estado}) {
    if (vigenciaFin == null) return 'Sin vigencia registrada';
    final dias = diasRestantesReales(vigenciaFin);
    if (estado != null && estado.toUpperCase() != 'VIGENTE') {
      return '$estado (${dias >= 0 ? '$dias días al vencimiento' : 'vencida hace ${-dias} días'})';
    }
    if (dias < 0) return 'Vencida hace ${-dias} día${dias == -1 ? '' : 's'}';
    if (dias == 0) return 'Vence hoy (0 días restantes)';
    return '$dias día${dias == 1 ? '' : 's'} restantes';
  }
}
