import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../models/denuncia.dart';
import '../models/tipo_infraccion.dart';
import 'denuncias_api.dart';

class DenunciasRepository {
  final DenunciasApi api;
  final ApiClient client;
  DenunciasRepository(this.api, this.client);

  Future<List<Denuncia>> getAll() async {
    final list = await api.getAll();
    return list.map(Denuncia.fromJson).toList();
  }

  Future<List<Denuncia>> getMine({
    int? usuarioId,
    List<String> placas = const [],
  }) async {
    final list = await api.getMine();
    final parsed = list.map(Denuncia.fromJson).toList();
    if (usuarioId == null && placas.isEmpty) return parsed;
    final cleanPlates = placas.map((p) => p.trim().toUpperCase()).toSet();
    return parsed.where((d) {
      final matchUser = usuarioId != null && d.usuarioId == usuarioId;
      final matchPlate = cleanPlates.contains(d.placa.trim().toUpperCase());
      return matchUser || matchPlate;
    }).toList();
  }

  Future<List<TipoInfraccion>> getTipos() async {
    try {
      final list = await api.getTipos();
      if (list.isNotEmpty) {
        return list.map(TipoInfraccion.fromJson).toList();
      }
    } catch (_) {
      // Fallback al catálogo oficial a–i del reglamento
    }
    return TipoInfraccion.catalogoOficial;
  }

  Future<int> create({
    required String placa,
    required int tipoInfraccionId,
    required String codigoInfraccion,
    required String descripcion,
    required int reportadoPor,
    String? fotoUrl,
    String? ubicacion,
  }) async {
    final cleanPlaca = placa.trim().toUpperCase();
    final res = await api.create({
      'placa': cleanPlaca,
      'tipoInfraccionId': tipoInfraccionId,
      'codigoInfraccion': codigoInfraccion,
      'descripcion': descripcion.trim(),
      'reportadoPor': reportadoPor,
      if (fotoUrl != null) 'fotoUrl': fotoUrl,
      if (ubicacion != null) 'ubicacion': ubicacion.trim(),
    });

    // Intentar notificar al propietario si el backend expone POST /notifications
    final targetUserId = res['UsuarioID'] ?? res['usuarioId'];
    if (targetUserId != null) {
      try {
        await client.post(ApiEndpoints.notifications, data: {
          'usuarioId': targetUserId,
          'titulo': 'Nueva denuncia registrada ($cleanPlaca)',
          'mensaje':
              'Se registró una denuncia (Inciso $codigoInfraccion): ${descripcion.trim()}',
        });
      } catch (_) {}
    }

    return res['DenunciaID'] ?? 0;
  }

  Future<void> submitDescargo(int denunciaId, String descargo) =>
      api.submitDescargo(denunciaId, descargo.trim());
}
