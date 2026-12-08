import 'package:equatable/equatable.dart';

import '../../../core/utils/date_formatter.dart';

class Roseta extends Equatable {
  final int rosetaId;
  final String codigo;
  final DateTime? vigenciaInicio;
  final DateTime? vigenciaFin;
  final String areaCodigo;
  final String areaNombre;
  final String estado;
  final String placa;

  const Roseta({
    required this.rosetaId,
    required this.codigo,
    this.vigenciaInicio,
    this.vigenciaFin,
    required this.areaCodigo,
    required this.areaNombre,
    required this.estado,
    required this.placa,
  });

  int get diasRestantes => DateFormatter.diasRestantesReales(vigenciaFin);

  bool get vigente {
    if (estado.toUpperCase() != 'VIGENTE') return false;
    if (vigenciaFin == null) return false;
    return diasRestantes >= 0;
  }

  String get diasRestantesTexto =>
      DateFormatter.textoVigenciaRestante(vigenciaFin, estado: estado);

  factory Roseta.fromJson(Map<String, dynamic> json) {
    return Roseta(
      rosetaId: json['RosetaID'] ?? 0,
      codigo: json['Codigo'] ?? '',
      vigenciaInicio: _parseDate(json['VigenciaInicio']),
      vigenciaFin: _parseDate(json['VigenciaFin']),
      areaCodigo: json['AreaCodigo'] ?? '',
      areaNombre: json['AreaNombre'] ?? '',
      estado: json['Estado'] ?? '',
      placa: json['Placa'] ?? '',
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  @override
  List<Object?> get props =>
      [rosetaId, codigo, vigenciaInicio, vigenciaFin, areaCodigo, estado, placa];
}
