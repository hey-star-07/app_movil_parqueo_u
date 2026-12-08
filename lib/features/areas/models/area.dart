import 'package:equatable/equatable.dart';

enum AreaSemaforo { disponible, porLlenarse, sinCupo }

class Area extends Equatable {
  final int areaId;
  final String codigo;
  final String nombre;
  final int aforoMaximo;
  final int ocupacionActual;
  final int espaciosDisponibles;
  final String semaforoRaw;
  final String? descripcion;

  const Area({
    required this.areaId,
    required this.codigo,
    required this.nombre,
    required this.aforoMaximo,
    required this.ocupacionActual,
    required this.espaciosDisponibles,
    required this.semaforoRaw,
    this.descripcion,
  });

  AreaSemaforo get semaforo {
    switch (semaforoRaw.toUpperCase()) {
      case 'SIN_CUPO':
        return AreaSemaforo.sinCupo;
      case 'POR_LLENARSE':
        return AreaSemaforo.porLlenarse;
      default:
        return AreaSemaforo.disponible;
    }
  }

  double get porcentajeOcupacion {
    if (aforoMaximo == 0) return 0;
    return (ocupacionActual / aforoMaximo).clamp(0.0, 1.0);
  }

  String get reglaOficial {
    if (descripcion != null && descripcion!.isNotEmpty) return descripcion!;
    switch (codigo.toUpperCase()) {
      case 'A':
        return 'Autoridades administrativas y vehículos oficiales (exentos de pago).';
      case 'B':
        return 'Autoridades académicas e institucionales; particulares solo si hay cupo.';
      case 'C':
        return 'Vehículos particulares autorizados (docentes, directores y jefaturas).';
      case 'D':
        return 'Parqueo temporal, visitantes autorizados y delegaciones.';
      case 'SP':
        return 'Segundo Patio: motocicletas, cuadratrax (áreas A/B) y Transportes.';
      default:
        return 'Área de parqueo habilitada del Predio Central UMSA.';
    }
  }

  factory Area.fromJson(Map<String, dynamic> json) {
    final aforo = json['AforoMaximo'] ?? 0;
    final ocup = json['OcupacionActual'] ?? 0;
    final disp = json['EspaciosDisponibles'] ?? (aforo - ocup).clamp(0, aforo);
    return Area(
      areaId: json['AreaID'] ?? 0,
      codigo: json['Codigo'] ?? '',
      nombre: json['Nombre'] ?? '',
      aforoMaximo: aforo,
      ocupacionActual: ocup,
      espaciosDisponibles: disp,
      semaforoRaw: json['Semaforo'] ??
          (disp <= 0
              ? 'SIN_CUPO'
              : (aforo > 0 && disp / aforo <= 0.25)
                  ? 'POR_LLENARSE'
                  : 'DISPONIBLE'),
      descripcion: json['Descripcion'] ?? json['descripcion'],
    );
  }

  @override
  List<Object?> get props => [
        areaId,
        codigo,
        nombre,
        aforoMaximo,
        ocupacionActual,
        espaciosDisponibles,
        semaforoRaw,
        descripcion,
      ];
}
