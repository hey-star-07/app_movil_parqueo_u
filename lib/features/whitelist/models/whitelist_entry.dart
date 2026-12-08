import 'package:equatable/equatable.dart';

class WhitelistEntry extends Equatable {
  final int listaBlancaId;
  final String correo;
  final String? rol;
  final String? tipoUsuario;
  final bool activo;
  final DateTime? fechaRegistro;
  final bool tieneCuenta;

  const WhitelistEntry({
    required this.listaBlancaId,
    required this.correo,
    this.rol,
    this.tipoUsuario,
    this.activo = true,
    this.fechaRegistro,
    this.tieneCuenta = false,
  });

  factory WhitelistEntry.fromJson(Map<String, dynamic> json) {
    final activoRaw = json['Activo'] ?? json['activo'];
    final estadoRaw = json['Estado']?.toString().toUpperCase();
    final isActivo = activoRaw != null
        ? (activoRaw == true || activoRaw == 1)
        : (estadoRaw == null || estadoRaw == 'ACTIVO');

    return WhitelistEntry(
      listaBlancaId: json['ListaBlancaID'] ??
          json['listaBlancaId'] ??
          json['id'] ??
          0,
      correo: json['Correo'] ?? json['correo'] ?? '',
      rol: json['Rol'] ?? json['rol'],
      tipoUsuario: json['TipoUsuario'] ?? json['tipoUsuario'],
      activo: isActivo,
      fechaRegistro: _parseDate(json['FechaRegistro'] ?? json['FechaCreacion']),
      tieneCuenta: (json['TieneCuenta'] ?? json['UsuarioID']) != null &&
          (json['TieneCuenta'] != 0 && json['TieneCuenta'] != false),
    );
  }

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    return DateTime.tryParse(v.toString());
  }

  @override
  List<Object?> get props => [
        listaBlancaId,
        correo,
        rol,
        tipoUsuario,
        activo,
        fechaRegistro,
        tieneCuenta,
      ];
}
