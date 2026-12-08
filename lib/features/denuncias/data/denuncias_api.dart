import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class DenunciasApi {
  final ApiClient client;
  DenunciasApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.denuncias);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getMine() async {
    try {
      final res = await client.get(ApiEndpoints.myDenuncias);
      final data = res.data as List<dynamic>;
      return data.cast<Map<String, dynamic>>();
    } catch (_) {
      return getAll();
    }
  }

  Future<List<Map<String, dynamic>>> getTipos() async {
    final res = await client.get(ApiEndpoints.tiposInfraccion);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.denuncias, data: body);
    return res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : {'ok': true};
  }

  Future<void> submitDescargo(int denunciaId, String descargo) async {
    await client.post(
      ApiEndpoints.denunciaDescargo(denunciaId),
      data: {'descargo': descargo},
    );
  }
}
