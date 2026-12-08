import 'package:equatable/equatable.dart';

class TipoInfraccion extends Equatable {
  final int tipoInfraccionId;
  final String codigo;
  final String descripcion;

  const TipoInfraccion({
    required this.tipoInfraccionId,
    required this.codigo,
    required this.descripcion,
  });

  factory TipoInfraccion.fromJson(Map<String, dynamic> json) {
    return TipoInfraccion(
      tipoInfraccionId: json['TipoInfraccionID'] ?? 0,
      codigo: json['Codigo'] ?? '',
      descripcion: json['Descripcion'] ?? '',
    );
  }

  @override
  List<Object?> get props => [tipoInfraccionId, codigo, descripcion];
}