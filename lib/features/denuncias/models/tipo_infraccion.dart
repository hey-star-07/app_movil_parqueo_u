import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';

class TipoInfraccion extends Equatable {
  final int tipoInfraccionId;
  final String codigo; // a - i
  final String nombre;
  final String descripcion;
  final String? sancionSugerida;

  const TipoInfraccion({
    required this.tipoInfraccionId,
    required this.codigo,
    required this.nombre,
    required this.descripcion,
    this.sancionSugerida,
  });

  factory TipoInfraccion.fromJson(Map<String, dynamic> json) {
    return TipoInfraccion(
      tipoInfraccionId:
          json['TipoInfraccionID'] ?? json['tipoInfraccionId'] ?? 0,
      codigo: (json['Codigo'] ?? json['codigo'] ?? 'e').toString(),
      nombre: (json['Nombre'] ?? json['nombre'] ?? '').toString(),
      descripcion:
          (json['Descripcion'] ?? json['descripcion'] ?? '').toString(),
      sancionSugerida: json['SancionSugerida'] ?? json['sancionSugerida'],
    );
  }

  /// Catálogo oficial a–i del Reglamento de Parqueos UMSA (PDF 1 sec. 4).
  static List<TipoInfraccion> get catalogoOficial {
    int i = 1;
    return AppConstants.catalogoInfracciones.map((e) {
      return TipoInfraccion(
        tipoInfraccionId: i++,
        codigo: e['codigo']!,
        nombre: e['titulo']!,
        descripcion: e['detalle']!,
        sancionSugerida: e['sancion'],
      );
    }).toList();
  }

  @override
  List<Object?> get props =>
      [tipoInfraccionId, codigo, nombre, descripcion, sancionSugerida];
}
