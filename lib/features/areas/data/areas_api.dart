import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class AreasApi {
  final ApiClient client;
  AreasApi(this.client);

  Future<List<Map<String, dynamic>>> availability() async {
    final res = await client.get(ApiEndpoints.areasAvailability);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> updateAforo(int areaId, int aforoMaximo) async {
    await client.put(
      ApiEndpoints.areaAforo(areaId),
      data: {'aforoMaximo': aforoMaximo},
    );
  }
}
