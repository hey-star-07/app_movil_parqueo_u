import 'package:equatable/equatable.dart';

class RosetaValidation extends Equatable {
  final String resultado; // AUTORIZADO / NO_AUTORIZADO
  final String motivo;
  final String placa;
  final int? usuarioId;
  final int? vehiculoId;
  final int? rosetaId;
  final int? areaId;
  final String? areaCodigo;
  final String? estadoRoseta;
  final DateTime? vigenciaInicio;
  final DateTime? vigenciaFin;
  final int cupoDisponible;
  final bool sancionActiva;

  const RosetaValidation({
    required this.resultado,
    required this.motivo,
    required this.placa,
    this.usuarioId,
    this.vehiculoId,
    this.rosetaId,
    this.areaId,
    this.areaCodigo,
    this.estadoRoseta,
    this.vigenciaInicio,
    this.vigenciaFin,
    this.cupoDisponible = 0,
    this.sancionActiva = false,
  });

  bool get autorizado => resultado == 'AUTORIZADO';

  factory RosetaValidation.fromJson(Map<String, dynamic> json) {
    return RosetaValidation(
      resultado: json['Resultado'] ?? 'NO_AUTORIZADO',
      motivo: json['Motivo'] ?? '',
      placa: json['Placa'] ?? '',
      usuarioId: json['UsuarioID'],
      vehiculoId: json['VehiculoID'],
      rosetaId: json['RosetaID'],
      areaId: json['AreaID'],
      areaCodigo: json['AreaCodigo'],
      estadoRoseta: json['EstadoRoseta'],
      vigenciaInicio: _parseDate(json['VigenciaInicio']),
      vigenciaFin: _parseDate(json['VigenciaFin']),
      cupoDisponible: json['CupoDisponible'] ?? 0,
      sancionActiva: json['SancionActiva'] == 1,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  @override
  List<Object?> get props => [
        resultado,
        motivo,
        placa,
        usuarioId,
        vehiculoId,
        rosetaId,
        areaId,
        areaCodigo,
        estadoRoseta,
        cupoDisponible,
        sancionActiva,
      ];
}