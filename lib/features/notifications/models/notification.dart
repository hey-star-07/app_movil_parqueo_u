import 'package:equatable/equatable.dart';

class Notification extends Equatable {
  final int notificacionId;
  final String titulo;
  final String mensaje;
  final bool leida;
  final DateTime? fechaCreacion;
  final DateTime? fechaLectura;

  const Notification({
    required this.notificacionId,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    this.fechaCreacion,
    this.fechaLectura,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      notificacionId: json['NotificacionID'] ?? 0,
      titulo: json['Titulo'] ?? '',
      mensaje: json['Mensaje'] ?? '',
      leida: (json['Leida'] ?? 0) == 1 || json['Leida'] == true,
      fechaCreacion: _parseDate(json['FechaCreacion']),
      fechaLectura: _parseDate(json['FechaLectura']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  @override
  List<Object?> get props =>
      [notificacionId, titulo, mensaje, leida, fechaCreacion, fechaLectura];
}