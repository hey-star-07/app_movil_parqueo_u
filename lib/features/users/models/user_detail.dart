import 'package:equatable/equatable.dart';

import '../../../core/utils/date_formatter.dart';

class UserDetail extends Equatable {
  final int usuarioId;
  final String nombre;
  final String apellido;
  final String correo;
  final String ci;
  final String rol;
  final String estado;
  final String? tipoUsuario;
  final String? licencia;
  final String? areaCodigo;
  final String? estadoRoseta;
  final DateTime? vigenciaInicio;
  final DateTime? vigenciaFin;
  final String? placa;

  const UserDetail({
    required this.usuarioId,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.ci,
    required this.rol,
    required this.estado,
    this.tipoUsuario,
    this.licencia,
    this.areaCodigo,
    this.estadoRoseta,
    this.vigenciaInicio,
    this.vigenciaFin,
    this.placa,
  });

  String get nombreCompleto => '$nombre $apellido';
  bool get activo => estado.toUpperCase() == 'ACTIVO';

  String get diasRestantesTexto => vigenciaFin == null
      ? 'No registrada'
      : DateFormatter.textoVigenciaRestante(vigenciaFin, estado: estadoRoseta);

  factory UserDetail.fromJson(Map<String, dynamic> json) {
    return UserDetail(
      usuarioId: json['UsuarioID'] ?? 0,
      nombre: json['Nombre'] ?? '',
      apellido: json['Apellido'] ?? '',
      correo: json['Correo'] ?? '',
      ci: json['CI'] ?? '',
      rol: json['Rol'] ?? '',
      estado: json['Estado'] ?? 'ACTIVO',
      tipoUsuario: json['TipoUsuario'] ?? json['Cargo'],
      licencia: json['Licencia'] ?? json['NumeroLicencia'],
      areaCodigo: json['AreaCodigo'] ?? json['Area'],
      estadoRoseta: json['EstadoRoseta'],
      vigenciaInicio: _parseDate(json['VigenciaInicio']),
      vigenciaFin: _parseDate(json['VigenciaFin']),
      placa: json['Placa'],
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  @override
  List<Object?> get props => [
        usuarioId,
        nombre,
        apellido,
        correo,
        ci,
        rol,
        estado,
        tipoUsuario,
        licencia,
        areaCodigo,
        estadoRoseta,
        vigenciaInicio,
        vigenciaFin,
        placa,
      ];
}
