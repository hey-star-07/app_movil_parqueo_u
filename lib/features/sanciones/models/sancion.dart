import 'package:equatable/equatable.dart';

class Sancion extends Equatable {
  final int sancionId;
  final String tipoSancion;
  final String? tipoSancionDescripcion;
  final DateTime? fechaSancion;
  final DateTime? fechaResolucion;
  final String? observacion;
  final bool activa;
  final String? infraccionCodigo;
  final String? infraccionDescripcion;
  final String? sancionado;

  const Sancion({
    required this.sancionId,
    required this.tipoSancion,
    this.tipoSancionDescripcion,
    this.fechaSancion,
    this.fechaResolucion,
    this.observacion,
    required this.activa,
    this.infraccionCodigo,
    this.infraccionDescripcion,
    this.sancionado,
  });

  factory Sancion.fromJson(Map<String, dynamic> json) {
    return Sancion(
      sancionId: json['SancionID'] ?? 0,
      tipoSancion: json['TipoSancion'] ?? '',
      tipoSancionDescripcion: json['TipoSancionDescripcion'],
      fechaSancion: _parseDate(json['FechaSancion']),
      fechaResolucion: _parseDate(json['FechaResolucion']),
      observacion: json['Observacion'],
      activa: (json['Activa'] == 1) || json['Activa'] == true,
      infraccionCodigo: json['InfraccionCodigo'],
      infraccionDescripcion: json['InfraccionDescripcion'],
      sancionado: json['Sancionado'],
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
        tipoSancion,
        tipoSancionDescripcion,
        fechaSancion,
        fechaResolucion,
        observacion,
        activa,
        infraccionCodigo,
        infraccionDescripcion,
        sancionado,
      ];
}