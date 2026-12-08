import 'package:equatable/equatable.dart';

class User extends Equatable {
  final int usuarioId;
  final String nombre;
  final String apellido;
  final String correo;
  final String ci;
  final String rol;
  final String? tipoUsuario;
  final String estado;

  const User({
    required this.usuarioId,
    required this.nombre,
    required this.apellido,
    required this.correo,
    required this.ci,
    required this.rol,
    this.tipoUsuario,
    required this.estado,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      usuarioId: json['UsuarioID'] ?? json['usuarioId'] ?? 0,
      nombre: json['Nombre'] ?? json['nombre'] ?? '',
      apellido: json['Apellido'] ?? json['apellido'] ?? '',
      correo: json['Correo'] ?? json['correo'] ?? '',
      ci: json['CI'] ?? json['ci'] ?? '',
      rol: json['Rol'] ?? json['rol'] ?? '',
      tipoUsuario: json['TipoUsuario'] ?? json['tipoUsuario'],
      estado: json['Estado'] ?? json['estado'] ?? 'ACTIVO',
    );
  }

  Map<String, dynamic> toJson() => {
        'UsuarioID': usuarioId,
        'Nombre': nombre,
        'Apellido': apellido,
        'Correo': correo,
        'CI': ci,
        'Rol': rol,
        'TipoUsuario': tipoUsuario,
        'Estado': estado,
      };

  @override
  List<Object?> get props =>
      [usuarioId, nombre, apellido, correo, ci, rol, tipoUsuario, estado];
}