import 'package:equatable/equatable.dart';

class Entry extends Equatable {
  final int ingresoId;
  final String? placa;
  final String? area;
  final String conductor;
  final DateTime? horaEntrada;
  final DateTime? horaSalida;
  final int numPersonas;
  final String? oficinaVisita;
  final String? estado;

  const Entry({
    required this.ingresoId,
    this.placa,
    this.area,
    required this.conductor,
    this.horaEntrada,
    this.horaSalida,
    this.numPersonas = 1,
    this.oficinaVisita,
    this.estado,
  });

  bool get dentro => estado == 'DENTRO';

  factory Entry.fromJson(Map<String, dynamic> json) {
    return Entry(
      ingresoId: json['IngresoID'] ?? 0,
      placa: json['Placa'],
      area: json['Area'],
      conductor: json['Conductor'] ?? '',
      horaEntrada: _parseDate(json['HoraEntrada']),
      horaSalida: _parseDate(json['HoraSalida']),
      numPersonas: json['NumPersonas'] ?? 1,
      oficinaVisita: json['OficinaVisita'],
      estado: json['Estado'],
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
        conductor,
        horaEntrada,
        horaSalida,
        numPersonas,
        oficinaVisita,
        estado,
      ];
}