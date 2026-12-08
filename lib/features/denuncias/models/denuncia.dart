import 'package:equatable/equatable.dart';

class Denuncia extends Equatable {
  final int denunciaId;
  final String placa;
  final int? usuarioId;
  final String? usuarioNombre;
  final int? reportadoPor;
  final String? reportadoPorNombre;
  final int? tipoInfraccionId;
  final String codigoInfraccion;
  final String tipoInfraccionNombre;
  final String descripcion;
  final String? fotoUrl;
  final String? areaCodigo;
  final String? ubicacion;
  final double? latitud;
  final double? longitud;
  final String estado; // PENDIENTE, CON_DESCARGO, RESUELTA
  final String? descargo;
  final DateTime? fechaCreacion;
  final bool esReincidente;

  const Denuncia({
    required this.denunciaId,
    required this.placa,
    this.usuarioId,
    this.usuarioNombre,
    this.reportadoPor,
    this.reportadoPorNombre,
    this.tipoInfraccionId,
    required this.codigoInfraccion,
    required this.tipoInfraccionNombre,
    required this.descripcion,
    this.fotoUrl,
    this.areaCodigo,
    this.ubicacion,
    this.latitud,
    this.longitud,
    required this.estado,
    this.descargo,
    this.fechaCreacion,
    this.esReincidente = false,
  });

  bool get pendiente => estado.toUpperCase() == 'PENDIENTE';
  bool get conDescargo => estado.toUpperCase() == 'CON_DESCARGO';
  bool get resuelta => estado.toUpperCase() == 'RESUELTA';

  factory Denuncia.fromJson(Map<String, dynamic> json) {
    return Denuncia(
      denunciaId: json['DenunciaID'] ?? json['denunciaId'] ?? 0,
      placa: (json['Placa'] ?? json['placa'] ?? '').toString(),
      usuarioId: json['UsuarioID'] ?? json['usuarioId'],
      usuarioNombre: json['UsuarioNombre'] ?? json['Propietario'],
      reportadoPor: json['ReportadoPor'] ?? json['SeguridadID'],
      reportadoPorNombre: json['ReportadoPorNombre'] ?? json['SeguridadNombre'],
      tipoInfraccionId: json['TipoInfraccionID'] ?? json['tipoInfraccionId'],
      codigoInfraccion: (json['CodigoInfraccion'] ??
              json['Codigo'] ??
              json['codigoInfraccion'] ??
              'e')
          .toString(),
      tipoInfraccionNombre: (json['TipoInfraccion'] ??
              json['InfraccionNombre'] ??
              json['tipoInfraccionNombre'] ??
              'Infracción al reglamento')
          .toString(),
      descripcion:
          (json['Descripcion'] ?? json['descripcion'] ?? '').toString(),
      fotoUrl: json['FotoUrl'] ?? json['Foto'] ?? json['fotoUrl'],
      areaCodigo: json['AreaCodigo'] ?? json['Area'],
      ubicacion: json['Ubicacion'] ?? json['ubicacion'],
      latitud: (json['Latitud'] as num?)?.toDouble(),
      longitud: (json['Longitud'] as num?)?.toDouble(),
      estado: (json['Estado'] ?? 'PENDIENTE').toString(),
      descargo: json['Descargo'] ?? json['descargo'],
      fechaCreacion:
          _parseDate(json['FechaCreacion'] ?? json['FechaDenuncia']),
      esReincidente:
          json['EsReincidente'] == true || json['EsReincidente'] == 1,
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  @override
  List<Object?> get props => [
        denunciaId,
        placa,
        usuarioId,
        codigoInfraccion,
        tipoInfraccionNombre,
        descripcion,
        fotoUrl,
        areaCodigo,
        ubicacion,
        latitud,
        longitud,
        estado,
        descargo,
        fechaCreacion,
        esReincidente,
      ];
}
