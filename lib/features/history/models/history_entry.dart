import 'package:equatable/equatable.dart';

class HistoryEntry extends Equatable {
  final int ingresoId;
  final String? placa;
  final String? area;
  final DateTime? horaEntrada;
  final DateTime? horaSalida;
  final String? estado;
  final String? conductor;
  final int numPersonas;

  const HistoryEntry({
    required this.ingresoId,
    this.placa,
    this.area,
    this.horaEntrada,
    this.horaSalida,
    this.estado,
    this.conductor,
    this.numPersonas = 1,
  });

  bool get dentro => estado == 'DENTRO';

  Duration? get duracion {
    if (horaEntrada == null || horaSalida == null) return null;
    return horaSalida!.difference(horaEntrada!);
  }

  String get duracionTexto {
    final d = duracion;
    if (d == null) return '—';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      ingresoId: json['IngresoID'] ?? 0,
      placa: json['Placa'],
      area: json['Area'],
      horaEntrada: _parseDate(json['HoraEntrada']),
      horaSalida: _parseDate(json['HoraSalida']),
      estado: json['Estado'],
      conductor: json['Conductor'],
      numPersonas: json['NumPersonas'] ?? 1,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
        ingresoId,
        placa,
        area,
        horaEntrada,
        horaSalida,
        estado,
        conductor,
        numPersonas,
      ];
}