import 'package:equatable/equatable.dart';

class Sancion extends Equatable {
  final int sancionId;
  final int? denunciaId;
  final int? usuarioId;
  final String? usuarioNombre;
  final String? placa;
  final String tipoSancion; // AMONESTACION_ESCRITA, SUSPENSION_TEMPORAL, RETIRO_ROSETA, etc.
  final String motivo;
  final bool esReincidencia;
  final String estado; // ACTIVA, RESUELTA
  final String? resolucion;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const Sancion({
    required this.sancionId,
    this.denunciaId,
    this.usuarioId,
    this.usuarioNombre,
    this.placa,
    required this.tipoSancion,
    required this.motivo,
    this.esReincidencia = false,
    required this.estado,
    this.resolucion,
    this.fechaInicio,
    this.fechaFin,
  });

  bool get activa => estado.toUpperCase() == 'ACTIVA';

  factory Sancion.fromJson(Map<String, dynamic> json) {
    return Sancion(
      sancionId: json['SancionID'] ?? json['sancionId'] ?? 0,
      denunciaId: json['DenunciaID'] ?? json['denunciaId'],
      usuarioId: json['UsuarioID'] ?? json['usuarioId'],
      usuarioNombre: json['UsuarioNombre'] ?? json['Propietario'],
      placa: json['Placa'] ?? json['placa'],
      tipoSancion:
          (json['TipoSancion'] ?? json['tipoSancion'] ?? 'AMONESTACION_ESCRITA')
              .toString(),
      motivo: (json['Motivo'] ?? json['motivo'] ?? '').toString(),
      esReincidencia:
          json['EsReincidencia'] == true || json['EsReincidencia'] == 1,
      estado: (json['Estado'] ?? 'ACTIVA').toString(),
      resolucion: json['Resolucion'] ?? json['resolucion'],
      fechaInicio: _parseDate(json['FechaInicio'] ?? json['FechaCreacion']),
      fechaFin: _parseDate(json['FechaFin']),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  @override
  List<Object?> get props => [
        sancionId,
        denunciaId,
        usuarioId,
        placa,
        tipoSancion,
        motivo,
        esReincidencia,
        estado,
        resolucion,
        fechaInicio,
        fechaFin,
      ];
}
