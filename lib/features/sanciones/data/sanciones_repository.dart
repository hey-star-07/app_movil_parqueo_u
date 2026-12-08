import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/sancion.dart';
import 'sanciones_api.dart';

class SancionesRepository {
  final SancionesApi api;
  final ApiClient client;
  SancionesRepository(this.api, this.client);

  Future<List<Sancion>> getAll() async {
    final list = await api.getAll();
    return list.map(Sancion.fromJson).toList();
  }

  Future<List<Sancion>> getMine({
    int? usuarioId,
    List<String> placas = const [],
  }) async {
    final list = await api.getMine();
    final parsed = list.map(Sancion.fromJson).toList();
    if (usuarioId == null && placas.isEmpty) return parsed;
    final cleanPlates = placas.map((p) => p.trim().toUpperCase()).toSet();
    return parsed.where((s) {
      final matchUser = usuarioId != null && s.usuarioId == usuarioId;
      final matchPlate = s.placa != null &&
          cleanPlates.contains(s.placa!.trim().toUpperCase());
      return matchUser || matchPlate;
    }).toList();
  }

  Future<void> create({
    int? denunciaId,
    int? usuarioId,
    String? placa,
    required String tipoSancion,
    required String motivo,
    bool esReincidencia = false,
  }) async {
    final res = await api.create({
      if (denunciaId != null) 'denunciaId': denunciaId,
      if (usuarioId != null) 'usuarioId': usuarioId,
      if (placa != null) 'placa': placa,
      'tipoSancion': tipoSancion,
      'motivo': motivo,
      'esReincidencia': esReincidencia,
    });

    final targetUserId = usuarioId ?? res['UsuarioID'] ?? res['usuarioId'];
    if (targetUserId != null) {
      try {
        await client.post(ApiEndpoints.notifications, data: {
          'usuarioId': targetUserId,
          'titulo': 'Sanción aplicada (${placa ?? ''})',
          'mensaje': '$tipoSancion: $motivo',
        });
      } catch (_) {}
    }
  }

  Future<void> resolve(int sancionId, String resolucion) async {
    await api.resolve(sancionId, {
      'resolucion': resolucion,
      'estado': 'RESUELTA',
    });
  }
}
