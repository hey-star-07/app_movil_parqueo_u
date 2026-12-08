import 'package:equatable/equatable.dart';

import '../../../core/constants/app_constants.dart';

class Vehicle extends Equatable {
  final int vehiculoId;
  final int usuarioId;
  final int tipoVehiculoId;
  final String? tipoVehiculoNombre;
  final String placa;
  final String? marca;
  final String? modelo;
  final String? color;
  final bool activo;
  final String? propietario;
  final String? fotoUrl;
  final String? areaCodigo;
  final String? rosetaCodigo;
  final String? rosetaEstado;

  const Vehicle({
    required this.vehiculoId,
    required this.usuarioId,
    required this.tipoVehiculoId,
    this.tipoVehiculoNombre,
    required this.placa,
    this.marca,
    this.modelo,
    this.color,
    required this.activo,
    this.propietario,
    this.fotoUrl,
    this.areaCodigo,
    this.rosetaCodigo,
    this.rosetaEstado,
  });

  String get tipoLabel =>
      tipoVehiculoNombre ??
      AppConstants.tiposVehiculo[tipoVehiculoId] ??
      'Vehículo';

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      vehiculoId: json['VehiculoID'] ?? json['vehiculoId'] ?? 0,
      usuarioId: json['UsuarioID'] ?? json['usuarioId'] ?? 0,
      tipoVehiculoId: json['TipoVehiculoID'] ?? json['tipoVehiculoId'] ?? 1,
      tipoVehiculoNombre: json['TipoVehiculo'] ?? json['TipoVehiculoNombre'],
      placa: json['Placa'] ?? json['placa'] ?? '',
      marca: json['Marca'] ?? json['marca'],
      modelo: json['Modelo'] ?? json['modelo'],
      color: json['Color'] ?? json['color'],
      activo: (json['Activo'] ?? 1) == 1 || json['Activo'] == true,
      propietario: json['Propietario'] ?? json['UsuarioNombre'],
      fotoUrl: json['FotoUrl'] ?? json['Foto'] ?? json['fotoUrl'],
      areaCodigo: json['AreaCodigo'],
      rosetaCodigo: json['RosetaCodigo'],
      rosetaEstado: json['RosetaEstado'],
    );
  }

  @override
  List<Object?> get props => [
        vehiculoId,
        usuarioId,
        tipoVehiculoId,
        tipoVehiculoNombre,
        placa,
        marca,
        modelo,
        color,
        activo,
        propietario,
        fotoUrl,
        areaCodigo,
        rosetaCodigo,
        rosetaEstado,
      ];
}
