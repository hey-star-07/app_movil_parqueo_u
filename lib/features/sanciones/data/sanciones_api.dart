import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class SancionesApi {
  final ApiClient client;
  SancionesApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.sanciones);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getMine() async {
    try {
      final res = await client.get(ApiEndpoints.mySanciones);
      final data = res.data as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    } catch (_) {
      return getAll();
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.sanciones, data: body);
    return res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : {'ok': true};
  }

  Future<void> resolve(int id, Map<String, dynamic> body) async {
    await client.put(ApiEndpoints.resolveSancion(id), data: body);
  }
}
