import 'package:equatable/equatable.dart';

class Denuncia extends Equatable {
  final int denunciaId;
  final String? infraccionCodigo;
  final String tipoInfraccion;
  final String? placa;
  final String descripcion;
  final DateTime? fechaDenuncia;
  final String estado;
  final bool esTransferencia;
  final String? sancionado;

  const Denuncia({
    required this.denunciaId,
    this.infraccionCodigo,
    required this.tipoInfraccion,
    this.placa,
    required this.descripcion,
    this.fechaDenuncia,
    required this.estado,
    this.esTransferencia = false,
    this.sancionado,
  });

  factory Denuncia.fromJson(Map<String, dynamic> json) {
    return Denuncia(
      denunciaId: json['DenunciaID'] ?? 0,
      infraccionCodigo: json['InfraccionCodigo'],
      tipoInfraccion: json['TipoInfraccion'] ?? '',
      placa: json['Placa'],
      descripcion: json['Descripcion'] ?? '',
      fechaDenuncia: _parseDate(json['FechaDenuncia']),
      estado: json['Estado'] ?? '',
      esTransferencia:
          (json['EsTransferencia'] == 1) || json['EsTransferencia'] == true,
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
        denunciaId,
        infraccionCodigo,
        tipoInfraccion,
        placa,
        descripcion,
        fechaDenuncia,
        estado,
        esTransferencia,
        sancionado,
      ];
}