import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class EntryExitApi {
  final ApiClient client;
  EntryExitApi(this.client);

  Future<Map<String, dynamic>> validatePlate(String placa) async {
    final res = await client.post(
      ApiEndpoints.validatePlate,
      data: {'placa': placa},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registerEntry(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.registerEntry, data: body);
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registerExit(
    String placa, {
    String? puerta,
  }) async {
    final res = await client.post(
      ApiEndpoints.registerExit,
      data: {
        'placa': placa,
        if (puerta != null) 'puerta': puerta,
      },
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> registerVisitor(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.registerVisitor, data: body);
    return res.data as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> vehiclesInside() async {
    final res = await client.get(ApiEndpoints.vehiclesInside);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> registerIncident(
      Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.registerIncident, data: body);
    return res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : {'ok': true};
  }
}
