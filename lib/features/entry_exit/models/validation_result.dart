import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_formatter.dart';

class ValidationResult extends Equatable {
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
  final bool denunciaActiva;
  final int denunciasCount;
  final String? nombreUsuario;
  final String? tipoUsuario;
  final String? licenciaUsuario;
  final String? fotoUrl;
  final String? tipoVehiculo;
  final String? marca;
  final String? color;

  const ValidationResult({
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
    this.denunciaActiva = false,
    this.denunciasCount = 0,
    this.nombreUsuario,
    this.tipoUsuario,
    this.licenciaUsuario,
    this.fotoUrl,
    this.tipoVehiculo,
    this.marca,
    this.color,
  });

  bool get autorizado => resultado == 'AUTORIZADO';

  String get diasRestantesTexto =>
      DateFormatter.textoVigenciaRestante(vigenciaFin, estado: estadoRoseta);

  ValidationResult copyWith({
    bool? sancionActiva,
    bool? denunciaActiva,
    int? denunciasCount,
    String? fotoUrl,
    String? tipoVehiculo,
    String? marca,
    String? color,
    String? nombreUsuario,
    String? licenciaUsuario,
  }) {
    return ValidationResult(
      resultado: resultado,
      motivo: motivo,
      placa: placa,
      usuarioId: usuarioId,
      vehiculoId: vehiculoId,
      rosetaId: rosetaId,
      areaId: areaId,
      areaCodigo: areaCodigo,
      estadoRoseta: estadoRoseta,
      vigenciaInicio: vigenciaInicio,
      vigenciaFin: vigenciaFin,
      cupoDisponible: cupoDisponible,
      sancionActiva: sancionActiva ?? this.sancionActiva,
      denunciaActiva: denunciaActiva ?? this.denunciaActiva,
      denunciasCount: denunciasCount ?? this.denunciasCount,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      tipoUsuario: tipoUsuario,
      licenciaUsuario: licenciaUsuario ?? this.licenciaUsuario,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      tipoVehiculo: tipoVehiculo ?? this.tipoVehiculo,
      marca: marca ?? this.marca,
      color: color ?? this.color,
    );
  }

  factory ValidationResult.fromJson(Map<String, dynamic> json) {
    final tipoId = json['TipoVehiculoID'] ?? json['tipoVehiculoId'];
    final tipoNombre = json['TipoVehiculo'] ??
        json['TipoVehiculoNombre'] ??
        (tipoId is int ? AppConstants.tiposVehiculo[tipoId] : null);

    final denunciasPend = json['DenunciasPendientes'] ??
        json['DenunciasCount'] ??
        (json['DenunciaActiva'] == true || json['DenunciaActiva'] == 1 ? 1 : 0);

    return ValidationResult(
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
      sancionActiva:
          json['SancionActiva'] == 1 || json['SancionActiva'] == true,
      denunciaActiva:
          json['DenunciaActiva'] == 1 ||
          json['DenunciaActiva'] == true ||
          (denunciasPend is int && denunciasPend > 0),
      denunciasCount: denunciasPend is int ? denunciasPend : 0,
      nombreUsuario: json['NombreUsuario'] ??
          json['Propietario'] ??
          json['UsuarioNombre'] ??
          json['Conductor'],
      tipoUsuario: json['TipoUsuario'] ?? json['tipoUsuario'],
      licenciaUsuario:
          json['Licencia'] ?? json['NumeroLicencia'] ?? json['licencia'],
      fotoUrl: json['FotoUrl'] ?? json['FotoVehiculo'] ?? json['fotoUrl'],
      tipoVehiculo: tipoNombre?.toString(),
      marca: json['Marca'] ?? json['marca'],
      color: json['Color'] ?? json['color'],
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
        denunciaActiva,
        denunciasCount,
        nombreUsuario,
        tipoUsuario,
        licenciaUsuario,
        fotoUrl,
        tipoVehiculo,
        marca,
        color,
      ];
}
