import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class VehiclesApi {
  final ApiClient client;
  VehiclesApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.vehicles);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> byUser(int usuarioId) async {
    final res = await client.get('${ApiEndpoints.vehicles}/usuario/$usuarioId');
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> byPlate(String placa) async {
    final res = await client.get(ApiEndpoints.vehicleByPlate(placa));
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.vehicles, data: body);
    return res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : {'ok': true};
  }

  Future<void> updatePhoto(int vehiculoId, String fotoUrl) async {
    try {
      await client.put(
        ApiEndpoints.vehiclePhoto(vehiculoId),
        data: {'fotoUrl': fotoUrl},
      );
      return;
    } catch (_) {
      try {
        await client.put(
          ApiEndpoints.vehicleById(vehiculoId),
          data: {'fotoUrl': fotoUrl},
        );
        return;
      } catch (_) {
        await client.patch(
          ApiEndpoints.vehicleById(vehiculoId),
          data: {'fotoUrl': fotoUrl},
        );
      }
    }
  }

  Future<void> toggleStatus(int vehiculoId, bool activo) async {
    await client.put(
      '${ApiEndpoints.vehicleById(vehiculoId)}/estado',
      data: {'activo': activo ? 1 : 0},
    );
  }
}
