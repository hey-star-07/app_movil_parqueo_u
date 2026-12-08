import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class SancionesApi {
  final ApiClient client;
  SancionesApi(this.client);

  Future<List<Map<String, dynamic>>> getMine() async {
    final res = await client.get(ApiEndpoints.mySanciones);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.sanciones);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> resolve(int id, {String? observacion}) async {
    await client.put(
      ApiEndpoints.resolveSancion(id),
      data: {'observacion': observacion},
    );
  }
}