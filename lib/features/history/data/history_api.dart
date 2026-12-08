import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class HistoryApi {
  final ApiClient client;
  HistoryApi(this.client);

  Future<List<Map<String, dynamic>>> myHistory() async {
    final res = await client.get(ApiEndpoints.myHistory);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> userHistory(int usuarioId) async {
    final res = await client.get('${ApiEndpoints.myHistory}/usuario/$usuarioId');
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }
}